// Provider principal da aplicação. Gere o estado do utilizador autenticado,
// carrega dados (eventos, voluntariados, projectos, donativos) e coordena os serviços.

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/recompensas.dart';
import '../models/voluntariado.dart';
import '../models/projeto.dart';
import '../models/evento.dart';
import '../models/utilizadores.dart';
import '../models/donativo.dart';
import '../services/auth_service.dart';
import '../services/api_config.dart';
import '../services/voluntariado_service.dart';
import '../services/projeto_service.dart';
import '../services/evento_service.dart';
import '../services/recompensas_service.dart';
import '../services/donativo_service.dart';
import '../services/notification_service.dart'; 


class AppProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final VoluntariadoService _voluntariadoService = VoluntariadoService();
  final ProjetoService _projetoService = ProjetoService();
  final EventoService _eventoService = EventoService();
  final RecompensaService _recompensaService = RecompensaService();
  final DonativoService _donativoService = DonativoService(); 

  // Estado de autenticação
  Utilizador? _currentUser;
  Utilizador? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  // Listas de dados
  List<Voluntariado> _voluntariados = [];
  List<Projeto> _projetos = [];
  List<Evento> _eventos = [];
  List<Recompensa> _recompensas = [];
  List<Donativo> _donativos = []; // ✅ ADICIONAR

  List<Voluntariado> get voluntariados => _voluntariados;
  List<Projeto> get projetos => _projetos;
  List<Evento> get eventos => _eventos;
  List<Recompensa> get recompensas => _recompensas;
  List<Donativo> get donativos => _donativos; // ✅ ADICIONAR

  // Estados de loading
  bool _isLoadingVoluntariados = false;
  bool _isLoadingProjetos = false;
  bool _isLoadingEventos = false;
  bool _isLoadingRecompensas = false;
  bool _isLoadingDonativos = false; // ✅ ADICIONAR

  bool get isLoadingVoluntariados => _isLoadingVoluntariados;
  bool get isLoadingProjetos => _isLoadingProjetos;
  bool get isLoadingEventos => _isLoadingEventos;
  bool get isLoadingRecompensas => _isLoadingRecompensas;
  bool get isLoadingDonativos => _isLoadingDonativos; 

  // Mensagens de erro
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  get utilizador => null;

  // Inicializar app (verificar sessão guardada)
  Future<bool> initialize() async {
    final hasSession = await _authService.checkSession();
    if (hasSession) {
      _currentUser = _authService.currentUser;
      notifyListeners();
    }
    return hasSession;
  }

  // Login
  Future<bool> login(String email, String password) async {
    _errorMessage = null;

    final response = await _authService.login(email, password);

    if (response.success && response.data != null) {
      _currentUser = response.data;
      print('Login bem-sucedido!');
      print('Foto URL recebida: ${_currentUser?.fotoPerfil}');
      print('User completo: ${_currentUser?.toJson()}');
      notifyListeners();

      // Guardar FCM token e subscrever a tópicos de notificações
      _setupNotifications();

      // Carregar em background sem bloquear o login
      _loadDataInBackground();

      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  // Carregar dados em background sem bloquear
  void _loadDataInBackground() {
    print('Carregando dados em background...');

    // Carregar cada serviço individualmente sem bloquear
    loadVoluntariados().catchError((e) {
      print('Erro ao carregar voluntariados: $e');
    });

    loadProjetos().catchError((e) {
      print('Erro ao carregar projetos: $e');
    });

    loadEventos().catchError((e) {
      print('Erro ao carregar eventos: $e');
    });

    loadRecompensas().catchError((e) {
      print('Erro ao carregar recompensas: $e');
    });

    loadDonativos().catchError((e) {
      print('Erro ao carregar donativos: $e');
    });
  }

  // Configurar notificações push após login
  void _setupNotifications() {
    if (_currentUser == null) return;

    print('🔔 Configurando notificações para user ${_currentUser!.id}...');

    // Guardar FCM token no servidor (com retry caso Firebase ainda não esteja pronto)
    final userId = _currentUser!.id;
    NotificationService().saveTokenToServer(userId).then((success) {
      if (success) {
        print('✅ FCM token guardado no servidor');
      } else {
        print('⚠️ FCM token falhou na 1ª tentativa — retry em 5s');
        Future.delayed(const Duration(seconds: 5), () {
          NotificationService().saveTokenToServer(userId).then((s) {
            print(s ? '✅ FCM token guardado (retry)' : '❌ FCM token falhou definitivamente');
          });
        });
      }
    });

    // Subscrever a tópicos baseados no tipo de utilizador
    NotificationService().subscribeToUserTopics(_currentUser!.tipo);

    // Registar callback para refrescar pontos quando recebe notificação
    // Retry com delays crescentes para garantir que o servidor já fez commit
    NotificationService.onPointsChanged = () {
      print('🔔 [AppProvider] onPointsChanged chamado! A refrescar perfil...');
      final pontosAntes = _currentUser?.pontos ?? 0;
      // 1º tentativa: 1s depois
      Future.delayed(const Duration(seconds: 1), () async {
        await refreshProfile();
        // Se pontos não mudaram, tentar novamente após 3s
        if (_currentUser?.pontos == pontosAntes) {
          print('🔔 [AppProvider] Pontos não mudaram, retry em 3s...');
          await Future.delayed(const Duration(seconds: 3));
          await refreshProfile();
        }
      });
    };
  }

  // Registo
  Future<bool> register({
    required String nome,
    required int idade,
    required String genero,
    required String email,
    required String password,
    required String tipo,
    String? fotoPerfil,
    String? dataNascimento,
  }) async {
    _errorMessage = null;

    final response = await _authService.register(
      nome: nome,
      idade: idade,
      genero: genero,
      email: email,
      password: password,
      tipo: tipo,
      fotoPerfil: fotoPerfil,
      dataNascimento: dataNascimento,
    );

    if (response.success && response.data != null) {
      _currentUser = response.data;
      print('✅ Registo bem-sucedido!');
      print('📷 Foto no currentUser após registo: ${_currentUser?.fotoPerfil}');
      notifyListeners();

      // Guardar FCM token e subscrever a tópicos de notificações
      _setupNotifications();

      // 🔥 Carregar dados em background sem bloquear
      _loadDataInBackground();

      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  // Definir utilizador (para Google Sign-In)
  Future<void> setUser(Utilizador user) async {
    _currentUser = user;
    notifyListeners();

    // Guardar FCM token e subscrever a tópicos de notificações
    _setupNotifications();

    // 🔥 NÃO bloquear - carregar em background
    _loadDataInBackground();
  }

  // Logout
  Future<void> logout() async {
    // Limpar FCM token em background (não bloquear o logout)
    NotificationService().clearToken().catchError((e) {
      print('⚠️ Erro ao limpar token de notificações: $e');
    });

    await _authService.logout();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('is_google_account');
    _currentUser = null;
    _voluntariados = [];
    _projetos = [];
    _eventos = [];
    _recompensas = [];
    _donativos = [];
    notifyListeners();
  }

  // Carregar voluntariados
  Future<void> loadVoluntariados({String? search}) async {
    print('🔄 Iniciando loadVoluntariados...');
    _isLoadingVoluntariados = true;
    notifyListeners();

    try {
      final response = await _voluntariadoService.getVoluntariados(
        search: search,
        tipoUtilizador: _currentUser?.tipo,
      );
      print('Response success: ${response.success}');
      print('Response data: ${response.data}');

      if (response.success && response.data != null) {
        _voluntariados = response.data!.items;
        print('Voluntariados carregados: ${_voluntariados.length}');
        _errorMessage = null;
      } else {
        print('Erro: ${response.message}');
        _errorMessage = response.message;
        _voluntariados = [];
      }
    } catch (e) {
      print('Exceção ao carregar voluntariados: $e');
      _voluntariados = [];
    } finally {
      _isLoadingVoluntariados = false;
      notifyListeners();
    }
  }

  // Carregar projetos
  Future<void> loadProjetos({String? search}) async {
    print('Iniciando loadProjetos...');
    _isLoadingProjetos = true;
    notifyListeners();

    try {
      final response = await _projetoService.getProjetos(
        search: search,
        tipoUtilizador: _currentUser?.tipo,
      );
      print('Response success: ${response.success}');

      if (response.success && response.data != null) {
        _projetos = response.data!.items;
        print('Projetos carregados: ${_projetos.length}');
        _errorMessage = null;
      } else {
        print('Erro: ${response.message}');
        _errorMessage = response.message;
        _projetos = [];
      }
    } catch (e) {
      print('Exceção ao carregar projetos: $e');
      _projetos = [];
    } finally {
      _isLoadingProjetos = false;
      notifyListeners();
    }
  }

  // Carregar Donativos
  Future<void> loadDonativos({String? search}) async {
    print('Iniciando loadDonativos...');
    _isLoadingDonativos = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _donativoService.getDonativos(
        search: search,
        tipoUtilizador: _currentUser?.tipo,
      );
      print('Response success: ${response.success}');

      if (response.success && response.data != null) {
        _donativos = response.data!;
        print('Donativos carregados: ${_donativos.length}');
        _errorMessage = null;
      } else {
        print('Erro: ${response.message}');
        _errorMessage = response.message;
        _donativos = [];
      }
    } catch (e) {
      print('Exceção ao carregar donativos: $e');
      _errorMessage = 'Erro ao carregar donativos: $e';
      _donativos = [];
    }

    _isLoadingDonativos = false;
    notifyListeners();
  }

// Carregar eventos
  Future<void> loadEventos({
    String? search,
    String? tipo,
    String? localizacao,
    String? dataInicio,
    String? dataFim,
  }) async {
    _isLoadingEventos = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _eventoService.getEventos(
        search: search,
        tipo: tipo,
        localizacao: localizacao,
      );

      if (response.success && response.data != null) {
        final Map<String, dynamic> data = response.data!;

        if (data.containsKey('eventos')) {
          final List<dynamic> eventosList = data['eventos'] as List<dynamic>;
          _eventos = eventosList
              .map((json) => Evento.fromJson(json as Map<String, dynamic>))
              .toList();
        } else {
          _errorMessage = 'Formato de resposta inválido';
          _eventos = [];
        }
      } else {
        _errorMessage = response.message;
        _eventos = [];
      }
    } catch (e) {
      _errorMessage = 'Erro ao carregar eventos: $e';
      _eventos = [];
    } finally {
      _isLoadingEventos = false;
      notifyListeners();
    }
  }

  // Carregar recompensas
  Future<void> loadRecompensas() async {
    if (_currentUser == null) return;

    _isLoadingRecompensas = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _recompensaService.getRecompensas(
        idUtilizador: _currentUser!.id,
      );

      if (response.success && response.data != null) {
        _recompensas = response.data!;
        print('Recompensas carregadas: ${_recompensas.length}');
      } else {
        _errorMessage = response.message;
        _recompensas = [];
        print('Erro ao carregar recompensas: ${response.message}');
      }
    } catch (e) {
      print('Exceção ao carregar recompensas: $e');
      _recompensas = [];
    } finally {
      _isLoadingRecompensas = false;
      notifyListeners();
    }
  }

  // Participar em evento
  Future<bool> participarEvento(int idEvento) async {
    if (_currentUser == null) return false;

    final response = await _eventoService.addParticipacao(
      idEvento: idEvento,
    );

    if (response.success) {
      await loadEventos();
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  // Resgatar recompensa
  Future<bool> resgatarRecompensa(int idRecompensa, {String? moradaEnvio}) async {
    if (_currentUser == null) return false;

    final response = await _recompensaService.resgatarRecompensa(
      idUtilizador: _currentUser!.id,
      idRecompensa: idRecompensa,
      moradaEnvio: moradaEnvio,
    );

    if (response.success) {
      final novosPontos = response.data?['pontos']?['atuais'] as int?;
      if (novosPontos != null) {
        _currentUser = _currentUser!.copyWith(pontos: novosPontos);
      }

      await loadRecompensas();
      notifyListeners();
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  // Limpar mensagem de erro
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Refrescar perfil do servidor (para atualizar pontos, etc.)
  Future<void> refreshProfile() async {
    if (_currentUser == null) return;
    try {
      print('[refreshProfile] A buscar perfil atualizado...');
      final response = await http.get(
        Uri.parse(ApiConfig.getPerfil),
        headers: ApiConfig.authHeaders,
      ).timeout(ApiConfig.connectionTimeout);

      print('[refreshProfile] Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['success'] == true && json['data'] != null) {
          final data = json['data'];
          final dados = data['dados_pessoais'];
          // Pontos estão em data.pontos.total, não em dados_pessoais
          final pontosData = data['pontos'];
          final novosPontos = pontosData != null && pontosData['total'] != null
              ? (pontosData['total'] is int
                  ? pontosData['total']
                  : int.tryParse(pontosData['total'].toString()) ?? _currentUser!.pontos)
              : _currentUser!.pontos;

          print('[refreshProfile] Pontos antigos: ${_currentUser!.pontos}, Pontos novos: $novosPontos');

          if (dados != null) {
            _currentUser = _currentUser!.copyWith(
              pontos: novosPontos,
              nome: dados['nome'] ?? _currentUser!.nome,
              telefone: dados['telefone'],
              morada: dados['morada'],
              dataNascimento: dados['data_nascimento'],
            );
          } else {
            _currentUser = _currentUser!.copyWith(pontos: novosPontos);
          }
          _authService.updateCurrentUser(_currentUser!);
          notifyListeners();
        } else {
          print('[refreshProfile] Resposta não success: ${response.body}');
        }
      } else {
        print('[refreshProfile] Erro HTTP: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('[refreshProfile] Exceção: $e');
    }
  }

  // Atualizar utilizador atual (para atualizar foto após registo)
  void updateCurrentUser(Utilizador user) {
    _currentUser = user;
    _authService.updateCurrentUser(user);
    notifyListeners();
  }
}