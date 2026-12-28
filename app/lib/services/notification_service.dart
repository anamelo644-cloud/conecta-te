// lib/services/notification_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';
import 'institution_service.dart';
import '../main.dart' show navigatorKey;
import '../pages/notifications_page.dart';

/// Handler para notificações em background (data-only messages)
/// Dispara quando a app está em background OU terminada.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ler título/corpo do campo data (usamos data-only messages)
  final title = message.data['title'] ?? message.notification?.title ?? '';
  final body  = message.data['body']  ?? message.notification?.body  ?? '';

  print('[Background] Notificação recebida: $title');

  if (title.isEmpty) return;

  // 1. Guardar no histórico (SharedPreferences funciona em background isolate)
  try {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getString('notification_history') ?? '[]';
    final List<dynamic> history = jsonDecode(historyJson);

    history.insert(0, {
      'title': title,
      'body': body,
      'data': message.data,
      'timestamp': DateTime.now().toIso8601String(),
      'read': false,
    });

    if (history.length > 50) history.removeRange(50, history.length);

    await prefs.setString('notification_history', jsonEncode(history));
    final unread = history.where((n) => n['read'] == false).length;
    await prefs.setInt('notification_unread_count', unread);
  } catch (e) {
    print('[Background] Erro ao guardar histórico: $e');
  }

  // 2. Mostrar notificação local (para que o tap passe pelo _onNotificationTap)
  try {
    final localNotifications = FlutterLocalNotificationsPlugin();
    await localNotifications.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await localNotifications.show(
      message.hashCode,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'conectate_notifications',
          'Notificações Conecta-te',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  } catch (e) {
    print('[Background] Erro ao mostrar notificação local: $e');
  }
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  /// Callback chamado quando as notificações são visualizadas (página fechada)
  /// As páginas registam aqui para actualizar o badge ao voltar.
  static VoidCallback? onNotificationsViewed;

  /// Callback para refrescar perfil quando recebe notificação de pontos
  static VoidCallback? onPointsChanged;

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  // Canal de notificações Android
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'conectate_notifications',
    'Notificações Conecta-te',
    description: 'Notificações da aplicação Conecta-te',
    importance: Importance.high,
    playSound: true,
    enableVibration: true,
  );

  /// Inicializar o serviço de notificações
  Future<void> initialize({bool requestPermission = true}) async {
    print('[NotificationService] Inicializando...');

    // Configurar handler de background
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    if (!requestPermission) {
      // Primeira instalação / onboarding não concluído:
      // Desativar auto-init do Firebase para impedir que o SDK peça
      // o token FCM automaticamente (o que dispara o diálogo no Android 13+).
      await _messaging.setAutoInitEnabled(false);
    }

    // Inicializar notificações locais (sem pedir permissão)
    await _initLocalNotifications();

    // Configurar listeners
    _setupMessageListeners();

    if (requestPermission) {
      // Onboarding já concluído: reativar auto-init, pedir permissão e obter token
      await _messaging.setAutoInitEnabled(true);
      await requestPermissions();
    } else {
      // Verificar se a permissão já foi concedida (p.ex. após reinstalação)
      final settings = await _messaging.getNotificationSettings();
      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        await _messaging.setAutoInitEnabled(true);
        await _getAndSaveToken();
      }
    }

    print('[NotificationService] Inicializado com sucesso');
  }

  /// Pedir permissões de notificação (chamado pelo onboarding ou após onboarding)
  Future<bool> requestPermissions() async {
    print('[NotificationService] Pedindo permissões...');

    final settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    final granted = settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;

    print('[NotificationService] Permissão: ${settings.authorizationStatus} (granted: $granted)');

    // Se a permissão foi concedida, reativar auto-init e obter token FCM
    if (granted) {
      await _messaging.setAutoInitEnabled(true);
      await _getAndSaveToken();
    }

    return granted;
  }

  /// Inicializar notificações locais
  Future<void> _initLocalNotifications() async {
    // Configuração Android
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // Configuração iOS — NÃO pede permissão aqui, é pedida pelo onboarding
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Criar canal de notificações Android
    if (Platform.isAndroid) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);
    }

    print('✅ [NotificationService] Notificações locais configuradas');
  }

  /// Handler quando utilizador toca na notificação
  void _onNotificationTap(NotificationResponse response) {
    print('👆 [NotificationService] Notificação tocada: ${response.payload}');

    if (response.payload != null) {
      try {
        final data = jsonDecode(response.payload!);
        _handleNotificationNavigation(data);
      } catch (e) {
        print('⚠️ Erro ao processar payload: $e');
      }
    }
  }

  /// Obter e guardar token FCM
  Future<void> _getAndSaveToken() async {
    try {
      _fcmToken = await _messaging.getToken();
      print('🔑 [NotificationService] FCM Token: ${_fcmToken?.substring(0, 20)}...');

      if (_fcmToken != null) {
        // Guardar localmente
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', _fcmToken!);
      }

      // Listener para quando o token muda
      _messaging.onTokenRefresh.listen((newToken) {
        print('🔄 [NotificationService] Token atualizado');
        _fcmToken = newToken;
        _saveTokenToServer(newToken);
      });
    } catch (e) {
      print('❌ [NotificationService] Erro ao obter token: $e');
    }
  }

  /// Guardar token FCM no servidor (chamar após login)
  Future<bool> saveTokenToServer(int userId) async {
    // Se token ainda não foi obtido (race condition com Firebase init), tentar buscá-lo agora
    if (_fcmToken == null) {
      print('⚠️ [NotificationService] Token FCM null — a tentar obter...');
      await _getAndSaveToken();
    }
    if (_fcmToken == null) {
      print('⚠️ [NotificationService] Token FCM não disponível após tentativa');
      return false;
    }

    return await _saveTokenToServer(_fcmToken!, userId: userId);
  }

  Future<bool> _saveTokenToServer(String token, {int? userId}) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/save_fcm_token.php');

      final body = {
        'fcm_token': token,
        'platform': Platform.isAndroid ? 'android' : 'ios',
      };

      if (userId != null) {
        body['id_utilizador'] = userId.toString();
      }

      final response = await http.post(
        uri,
        headers: ApiConfig.authHeaders,
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['success'] == true) {
          print('✅ [NotificationService] Token guardado no servidor');
          return true;
        }
      }

      print('⚠️ [NotificationService] Erro ao guardar token: ${response.body}');
      return false;
    } catch (e) {
      print('❌ [NotificationService] Erro ao guardar token: $e');
      return false;
    }
  }

  /// Configurar listeners para mensagens
  void _setupMessageListeners() {
    // Mensagens quando app está em foreground
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('[Foreground] Notificação: ${message.data['title'] ?? message.notification?.title}');
      _showLocalNotification(message);
      // Se a notificação é sobre participação/pontos, refrescar perfil
      final type = message.data['type'] ?? '';
      final title = message.data['title'] ?? message.notification?.title ?? '';
      if (type.contains('participacao') || title.contains('pontos') || title.contains('aprovada')) {
        onPointsChanged?.call();
      }
    });

    // Quando o utilizador toca numa notificação recebida em background
    // O background handler já guardou a notificação no histórico — aqui só navegamos
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      final title = message.data['title'] ?? message.notification?.title ?? '';
      print('[Background Tap] Notificação: $title');
      _handleNotificationNavigation(message.data);
    });
  }

  /// Mostrar notificação local (quando app está em foreground)
  Future<void> _showLocalNotification(RemoteMessage message) async {
    // Ler título/corpo do data (data-only messages) ou do notification field (fallback)
    final title = message.data['title'] ?? message.notification?.title ?? '';
    final body  = message.data['body']  ?? message.notification?.body  ?? '';

    if (title.isEmpty) return;

    // Guardar no histórico local
    await saveNotificationToHistory(
      title: title,
      body: body,
      data: message.data,
    );

    final androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFF6CB245), // Palette.green7
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      message.hashCode,
      title,
      body,
      details,
      payload: jsonEncode(message.data),
    );
  }

  /// Guardar notificação no histórico local
  Future<void> saveNotificationToHistory({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getString('notification_history') ?? '[]';
      final List<dynamic> history = jsonDecode(historyJson);

      // Deduplicar: ignorar se já existe notificação igual nos últimos 10 segundos
      final now = DateTime.now();
      final isDuplicate = history.isNotEmpty &&
          history.first['title'] == title &&
          history.first['body'] == body &&
          (() {
            try {
              final last = DateTime.parse(history.first['timestamp'] as String);
              return now.difference(last).inSeconds < 10;
            } catch (_) {
              return false;
            }
          })();

      if (isDuplicate) return;

      history.insert(0, {
        'title': title,
        'body': body,
        'data': data ?? {},
        'timestamp': now.toIso8601String(),
        'read': false,
      });

      // Manter apenas as últimas 50 notificações
      if (history.length > 50) {
        history.removeRange(50, history.length);
      }

      await prefs.setString('notification_history', jsonEncode(history));

      // Atualizar contagem de não lidas
      final unread = history.where((n) => n['read'] == false).length;
      await prefs.setInt('notification_unread_count', unread);
    } catch (e) {
      print('Erro ao guardar notificação no histórico: $e');
    }
  }

  /// Obter histórico de notificações
  Future<List<Map<String, dynamic>>> getNotificationHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getString('notification_history') ?? '[]';
      final List<dynamic> history = jsonDecode(historyJson);
      return history.cast<Map<String, dynamic>>();
    } catch (e) {
      print('Erro ao ler histórico de notificações: $e');
      return [];
    }
  }

  /// Marcar todas as notificações como lidas
  Future<void> markAllAsRead() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final historyJson = prefs.getString('notification_history') ?? '[]';
      final List<dynamic> history = jsonDecode(historyJson);

      for (var notif in history) {
        notif['read'] = true;
      }

      await prefs.setString('notification_history', jsonEncode(history));
      await prefs.setInt('notification_unread_count', 0);
    } catch (e) {
      print('Erro ao marcar notificações como lidas: $e');
    }
  }

  /// Obter contagem de notificações não lidas
  Future<int> getUnreadCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getInt('notification_unread_count') ?? 0;
    } catch (e) {
      return 0;
    }
  }

  /// Limpar histórico de notificações
  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('notification_history');
    await prefs.setInt('notification_unread_count', 0);
  }

  /// Flag para indicar que deve navegar para notificações quando possível
  bool _pendingNavigation = false;
  bool get hasPendingNavigation => _pendingNavigation;

  /// Limpar flag de navegação pendente
  void clearPendingNavigation() {
    _pendingNavigation = false;
  }

  /// Navegar baseado nos dados da notificação
  void _handleNotificationNavigation(Map<String, dynamic> data) {
    print('[NotificationService] Navegando com dados: $data');

    final type = data['type']?.toString() ?? '';

    // Notificações de aprovação/rejeição de conta não abrem página extra
    // O utilizador já está na app e a notificação é apenas informativa
    if (type == 'instituicao_aprovada' || type == 'instituicao_rejeitada') {
      onNotificationsViewed?.call();
      return;
    }

    final navigator = navigatorKey.currentState;
    if (navigator != null) {
      // Navigator disponível, navegar imediatamente
      navigator.push(
        MaterialPageRoute(builder: (_) => const NotificationsPage()),
      ).then((_) {
        // Ao voltar da página de notificações, notificar para actualizar o badge
        onNotificationsViewed?.call();
      });
    } else {
      // Navigator não está pronto (app a iniciar), marcar como pendente
      _pendingNavigation = true;
      // Tentar novamente após delay maior
      Future.delayed(const Duration(seconds: 2), () {
        if (_pendingNavigation) {
          final nav = navigatorKey.currentState;
          if (nav != null) {
            _pendingNavigation = false;
            nav.push(
              MaterialPageRoute(builder: (_) => const NotificationsPage()),
            ).then((_) {
              onNotificationsViewed?.call();
            });
          }
        }
      });
    }
  }

  /// Subscrever a um tópico (para notificações em massa)
  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
    print('✅ [NotificationService] Subscrito ao tópico: $topic');
  }

  /// Cancelar subscrição de um tópico
  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
    print('✅ [NotificationService] Cancelada subscrição: $topic');
  }

  /// Subscrever a tópicos específicos de uma instituição
  /// Deve ser chamado após o login da instituição.
  Future<void> subscribeToInstitutionTopics(int institutionId) async {
    await subscribeToTopic('inst_$institutionId');
    print('✅ [NotificationService] Instituição $institutionId subscrita ao seu tópico');
  }

  /// Cancelar subscrições de instituição ao fazer logout
  Future<void> unsubscribeFromInstitutionTopics(int institutionId) async {
    await unsubscribeFromTopic('inst_$institutionId');
  }

  /// Notificar a instituição que uma participação foi aprovada.
  /// Chama o endpoint PHP que envia FCM ao tópico da instituição.
  Future<void> notifyInstitutionParticipation({
    required int institutionId,
    required String tipoConteudo,   // 'voluntariado' | 'projeto' | 'evento' | 'donativo'
    required String nomeConteudo,
    required String nomeUtilizador,
  }) async {
    try {
      final uri = Uri.parse(ApiConfig.notifyInstitutionParticipation);
      final response = await http.post(
        uri,
        headers: ApiConfig.authHeaders,
        body: jsonEncode({
          'id_instituicao': institutionId,
          'tipo_conteudo': tipoConteudo,
          'nome_conteudo': nomeConteudo,
          'nome_utilizador': nomeUtilizador,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          print('[NotificationService] Notificação enviada à instituição $institutionId');
        } else {
          print('[NotificationService] Falha ao notificar instituição: ${data['message']}');
        }
      }
    } catch (e) {
      print('[NotificationService] Erro ao notificar instituição: $e');
    }
  }

  /// Subscrever a tópicos baseados no tipo de utilizador
  Future<void> subscribeToUserTopics(String tipoUtilizador) async {
    // Todos os utilizadores recebem notificações gerais
    await subscribeToTopic('all_users');

    // Subscrever baseado no tipo
    switch (tipoUtilizador) {
      case 'ajudante':
        await subscribeToTopic('ajudantes');
        await subscribeToTopic('voluntariados');
        break;
      case 'beneficiario':
        await subscribeToTopic('beneficiarios');
        await subscribeToTopic('donativos');
        break;
      case 'hibrido':
        await subscribeToTopic('ajudantes');
        await subscribeToTopic('beneficiarios');
        await subscribeToTopic('voluntariados');
        await subscribeToTopic('donativos');
        break;
    }

    print('✅ [NotificationService] Subscrito a tópicos para: $tipoUtilizador');
  }

  /// Guardar token FCM no servidor para instituicao (chamar apos login)
  Future<bool> saveInstitutionTokenToServer(int instituicaoId) async {
    if (_fcmToken == null) {
      print('[NotificationService] Token FCM não disponível para instituição');
      return false;
    }

    try {
      final uri = Uri.parse(ApiConfig.institutionSaveFcmToken);
      final institutionToken = InstitutionService().authToken;

      final body = {
        'fcm_token': _fcmToken!,
        'platform': Platform.isAndroid ? 'android' : 'ios',
        'id_instituicao': instituicaoId,
      };

      final response = await http.post(
        uri,
        headers: {
          ...ApiConfig.headers,
          if (institutionToken != null)
            'Authorization': 'Bearer $institutionToken',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['success'] == true) {
          print('[NotificationService] Token FCM instituição guardado');
          return true;
        }
      }

      print('[NotificationService] Erro ao guardar token instituição: ${response.body}');
      return false;
    } catch (e) {
      print('[NotificationService] Erro: $e');
      return false;
    }
  }

  /// Remover token ao fazer logout
  Future<void> clearToken() async {
    try {
      // Cancelar subscrições em paralelo para ser mais rápido
      await Future.wait([
        unsubscribeFromTopic('all_users'),
        unsubscribeFromTopic('ajudantes'),
        unsubscribeFromTopic('beneficiarios'),
        unsubscribeFromTopic('voluntariados'),
        unsubscribeFromTopic('donativos'),
      ], eagerError: false);

      // Limpar token local
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('fcm_token');
    } catch (e) {
      print('[NotificationService] Erro ao limpar token: $e');
    }
  }
}
