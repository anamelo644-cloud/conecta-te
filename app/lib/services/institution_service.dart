// Serviço responsável pela gestão de instituições (login, CRUD de conteúdos, perfil).
// Singleton que mantém a sessão da instituição e comunica com os endpoints instituicoes_*.php.

import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/instituicao.dart';
import '../models/conteudo_instituicao.dart';
import '../models/api_response.dart';
import 'api_config.dart';
import 'notification_service.dart';

class InstitutionService {
  static final InstitutionService _instance = InstitutionService._internal();
  factory InstitutionService() => _instance;
  InstitutionService._internal();

  Instituicao? _currentInstitution;
  Instituicao? get currentInstitution => _currentInstitution;

  String? _authToken;
  String? get authToken => _authToken;

  Map<String, String> get _authHeaders => {
    'Content-Type': 'application/json; charset=UTF-8',
    'Accept': 'application/json',
    if (_authToken != null) 'Authorization': 'Bearer $_authToken',
  };

  /// Login da instituição
  Future<ApiResponse<Instituicao>> login(String email, String password) async {
    print('🏢 [INSTITUTION] Iniciando login...');
    print('📧 Email: $email');
    print('🌐 URL: ${ApiConfig.institutionLogin}');

    try {
      final body = jsonEncode({
        'email': email,
        'password': password,
      });


      final response = await http
          .post(
            Uri.parse(ApiConfig.institutionLogin),
            headers: ApiConfig.headers,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      final Map<String, dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        print('✅ Login instituição bem-sucedido!');

        final institutionData = Map<String, dynamic>.from(
          jsonResponse['data']['instituicao'] ?? jsonResponse['data'],
        );

        final institution = Instituicao.fromJson(institutionData);
        _currentInstitution = institution;
        _authToken = jsonResponse['data']['token']?.toString() ?? institutionData['token']?.toString();

        await _saveInstitutionSession(institution);
        await _saveToken(_authToken);

        // Guardar FCM token no servidor para receber notificações
        try {
          await NotificationService().saveInstitutionTokenToServer(institution.id);
        } catch (e) {
          print('[INSTITUTION] Erro ao guardar FCM token: $e');
        }

        return ApiResponse.success(
          message: jsonResponse['message']?.toString() ?? 'Login efetuado com sucesso',
          data: institution,
        );
      } else {
        print('Login instituição falhou: ${jsonResponse['message']}');

        return ApiResponse.error(
          message: jsonResponse['message']?.toString() ?? 'Erro ao fazer login',
          details: jsonResponse['details'],
        );
      }
    } catch (e, stackTrace) {
      print('💥 ERRO CRÍTICO: $e');
      print('📚 Stack trace: $stackTrace');

      if (e is TimeoutException) {
        return ApiResponse.error(
          message: 'O servidor não respondeu. Verifique a ligação à rede e tente novamente.',
        );
      }

      return ApiResponse.error(
        message: 'Erro de conexão. Verifique se o servidor está acessível.',
      );
    }
  }

  /// Registo da instituição
  Future<ApiResponse<void>> register({
    required String nome,
    required String email,
    required String password,
    required String telefone,
    required String descricao,
    required String tipoInstituicao,
    required List<String> areasAtuacao,
    required String nomeResponsavel,
    String? emailResponsavel,
    String? telefoneResponsavel,
    String? nif,
    String? morada,
    String? website,
    String? logo,
  }) async {
    print('🏢 [INSTITUTION] Iniciando registo...');
    print('📝 Nome: $nome, Email: $email, Tipo: $tipoInstituicao');

    try {
      // Obter FCM token para receber notificação de aprovação/rejeição
      String? fcmToken;
      String? fcmPlatform;
      try {
        fcmToken = await FirebaseMessaging.instance.getToken();
        fcmPlatform = Platform.isAndroid ? 'android' : 'ios';
      } catch (e) {
        print('[INSTITUTION] Erro ao obter FCM token para registo: $e');
      }

      final body = jsonEncode({
        'nome': nome,
        'email': email,
        'password': password,
        'telefone': telefone,
        'descricao': descricao,
        'tipo_instituicao': tipoInstituicao,
        'areas_atuacao': areasAtuacao,
        'nome_responsavel': nomeResponsavel,
        if (emailResponsavel != null) 'email_responsavel': emailResponsavel,
        if (telefoneResponsavel != null) 'telefone_responsavel': telefoneResponsavel,
        if (nif != null && nif.isNotEmpty) 'nif': nif,
        if (morada != null && morada.isNotEmpty) 'morada': morada,
        if (website != null && website.isNotEmpty) 'website': website,
        if (logo != null && logo.isNotEmpty) 'logo': logo,
        if (fcmToken != null) 'fcm_token': fcmToken,
        if (fcmPlatform != null) 'fcm_platform': fcmPlatform,
      });


      final response = await http
          .post(
            Uri.parse(ApiConfig.institutionRegister),
            headers: ApiConfig.headers,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.body.isEmpty) {
        return ApiResponse.error(
          message: 'Servidor retornou resposta vazia. Tente novamente.',
        );
      }

      final Map<String, dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

      if (jsonResponse['success'] == true) {
        print('Registo instituição submetido!');

        final msg = jsonResponse['data']?['mensagem']?.toString()
            ?? 'Registo submetido! Aguarde aprovação do administrador.';

        return ApiResponse.success(message: msg);
      } else {
        print('Registo falhou: ${jsonResponse['message']}');

        return ApiResponse.error(
          message: jsonResponse['message']?.toString() ?? 'Erro ao criar conta',
        );
      }
    } catch (e, stackTrace) {
      print('💥 Erro no registo: $e');
      print('📚 Stack trace: $stackTrace');

      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Obter conteúdos da instituição
  Future<ApiResponse<Map<String, dynamic>>> getMyContent({
    String? tipoConteudo,
    String? status,
  }) async {
    if (_currentInstitution == null) {
      return ApiResponse.error(message: 'Instituição não autenticada');
    }

    print('🏢 [INSTITUTION] Obtendo conteúdos...');

    try {
      var url = ApiConfig.institutionGetConteudos;
      final queryParams = <String>[];
      if (tipoConteudo != null && tipoConteudo.isNotEmpty) {
        queryParams.add('tipo=$tipoConteudo');
      }
      if (status != null && status.isNotEmpty) {
        queryParams.add('status=$status');
      }
      if (queryParams.isNotEmpty) {
        url += '?${queryParams.join('&')}';
      }

      print('🌐 URL: $url');

      final response = await http
          .get(
            Uri.parse(url),
            headers: _authHeaders,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.body.isEmpty) {
        return ApiResponse.error(
          message: 'Servidor retornou resposta vazia.',
        );
      }

      final Map<String, dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        final data = jsonResponse['data'];

        // Parse estatísticas
        final estatisticas = data['estatisticas'] != null
            ? EstatisticasInstituicao.fromJson(
                Map<String, dynamic>.from(data['estatisticas']))
            : EstatisticasInstituicao.empty();

        // Parse conteúdos com proteção de tipo
        final List<ConteudoInstituicao> conteudos = [];
        if (data['conteudos'] != null) {
          for (var item in data['conteudos']) {
            try {
              conteudos.add(ConteudoInstituicao.fromJson(
                  Map<String, dynamic>.from(item)));
            } catch (e) {
              print('⚠️ Erro ao parsear conteúdo: $e');
              print('⚠️ Item problemático: $item');
            }
          }
        }

        return ApiResponse.success(
          message: jsonResponse['message']?.toString() ?? 'Sucesso',
          data: {
            'estatisticas': estatisticas,
            'conteudos': conteudos,
          },
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message']?.toString() ?? 'Erro ao obter conteúdos',
        );
      }
    } catch (e, stackTrace) {
      print('💥 Erro ao obter conteúdos: $e');
      print('📚 Stack trace: $stackTrace');

      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Criar voluntariado
  Future<ApiResponse<int>> createVoluntariado({
    required String nome,
    required String descricao,
    required String localizacao,
    required String tipo,
    required String categoria,
    required String dataInicio,
    required String horario,
    required String duracaoEstimada,
    required int vagasDisponiveis,
    required int vagasTotais,
    required String responsavel,
    required String organizacao,
    required String contactoEmail,
    required String contactoTelefone,
    String? descricaoCurta,
    String? dataFim,
    String? requisitos,
    String? beneficios,
    String? tarefas,
    String? imagemUrl,
    int? idadeMinima,
    String? experienciaNecessaria,
    String? website,
    int? pontosVoluntariado,
    String? publicoAlvo,
  }) async {
    if (_currentInstitution == null) {
      return ApiResponse.error(message: 'Instituição não autenticada');
    }

    print('🏢 [INSTITUTION] Criando voluntariado...');

    try {
      final body = jsonEncode({
        'nome': nome,
        'descricao': descricao,
        'localizacao': localizacao,
        'tipo': tipo,
        'categoria': categoria,
        'data_inicio': dataInicio,
        'horario': horario,
        'duracao_estimada': duracaoEstimada,
        'vagas_disponiveis': vagasDisponiveis,
        'vagas_totais': vagasTotais,
        'responsavel': responsavel,
        'organizacao': organizacao,
        'contacto_email': contactoEmail,
        'contacto_telefone': contactoTelefone,
        if (descricaoCurta != null) 'descricao_curta': descricaoCurta,
        if (dataFim != null) 'data_fim': dataFim,
        if (requisitos != null) 'requisitos': requisitos,
        if (beneficios != null) 'beneficios': beneficios,
        if (tarefas != null) 'tarefas': tarefas,
        if (imagemUrl != null) 'imagem_url': imagemUrl,
        if (idadeMinima != null) 'idade_minima': idadeMinima,
        if (experienciaNecessaria != null) 'experiencia_necessaria': experienciaNecessaria,
        if (website != null) 'website': website,
        'pontos_voluntariado': pontosVoluntariado ?? 20,
        'publico_alvo': publicoAlvo ?? 'ajudantes',
      });


      final response = await http
          .post(
            Uri.parse(ApiConfig.institutionCreateVoluntariado),
            headers: _authHeaders,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.body.isEmpty) {
        return ApiResponse.error(
          message: 'Erro no servidor (resposta vazia). Verifique se a base de dados está atualizada.',
        );
      }

      final Map<String, dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 201 && jsonResponse['success'] == true) {
        print('✅ Voluntariado criado!');
        final id = jsonResponse['data']['id'] as int?;
        return ApiResponse.success(
          message: jsonResponse['message']?.toString() ?? 'Criado com sucesso',
          data: id ?? 0,
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message']?.toString() ?? 'Erro ao criar voluntariado',
        );
      }
    } catch (e, stackTrace) {
      print('💥 Erro ao criar voluntariado: $e');
      print('📚 Stack trace: $stackTrace');

      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Criar evento
  Future<ApiResponse<int>> createEvento({
    required String nome,
    required String descricao,
    required String data,
    required String hora,
    required String localizacao,
    required String tipo,
    String? siteInscricao,
    bool eventoPago = false,
    double? preco,
    int? idCategoria,
    String? imagemUrl,
    String? responsavel,
    String? organizacao,
    String? contactoEmail,
    String? contactoTelefone,
  }) async {
    if (_currentInstitution == null) {
      return ApiResponse.error(message: 'Instituição não autenticada');
    }

    print('🏢 [INSTITUTION] Criando evento...');

    try {
      final body = jsonEncode({
        'nome': nome,
        'descricao': descricao,
        'data': data,
        'hora': hora,
        'localizacao': localizacao,
        'tipo': tipo,
        if (siteInscricao != null) 'site_inscricao': siteInscricao,
        'evento_pago': eventoPago ? 1 : 0,
        if (preco != null) 'preco': preco,
        if (idCategoria != null) 'id_categoria': idCategoria,
        if (imagemUrl != null) 'imagem_url': imagemUrl,
        if (responsavel != null) 'responsavel': responsavel,
        if (organizacao != null) 'organizacao': organizacao,
        if (contactoEmail != null) 'contacto_email': contactoEmail,
        if (contactoTelefone != null) 'contacto_telefone': contactoTelefone,
      });


      final response = await http
          .post(
            Uri.parse(ApiConfig.institutionCreateEvento),
            headers: _authHeaders,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.body.isEmpty) {
        return ApiResponse.error(
          message: 'Erro no servidor (resposta vazia). Verifique se a base de dados está atualizada.',
        );
      }

      final Map<String, dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 201 && jsonResponse['success'] == true) {
        print('✅ Evento criado!');
        final id = jsonResponse['data']['id'] as int?;
        return ApiResponse.success(
          message: jsonResponse['message']?.toString() ?? 'Criado com sucesso',
          data: id ?? 0,
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message']?.toString() ?? 'Erro ao criar evento',
        );
      }
    } catch (e, stackTrace) {
      print('💥 Erro ao criar evento: $e');
      print('📚 Stack trace: $stackTrace');

      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Criar projeto
  Future<ApiResponse<int>> createProjeto({
    required String nome,
    required String descricao,
    required String responsavel,
    required String organizacao,
    required String contactoEmail,
    required String contactoTelefone,
    String? descricaoCurta,
    String? localizacao,
    String? tipo,
    String? dataInicio,
    String? dataFim,
    String? website,
    String? imagemUrl,
    String? publicoAlvo,
    String? objetivos,
    String? tarefas,
    String? requisitos,
  }) async {
    if (_currentInstitution == null) {
      return ApiResponse.error(message: 'Instituição não autenticada');
    }

    print('🏢 [INSTITUTION] Criando projeto...');

    try {
      final body = jsonEncode({
        'nome': nome,
        'descricao': descricao,
        'responsavel': responsavel,
        'organizacao': organizacao,
        'contacto_email': contactoEmail,
        'contacto_telefone': contactoTelefone,
        if (descricaoCurta != null) 'descricao_curta': descricaoCurta,
        if (localizacao != null) 'localizacao': localizacao,
        if (tipo != null) 'tipo': tipo,
        if (dataInicio != null) 'data_inicio': dataInicio,
        if (dataFim != null) 'data_fim': dataFim,
        if (website != null) 'website': website,
        if (imagemUrl != null) 'imagem_url': imagemUrl,
        if (publicoAlvo != null) 'publico_alvo': publicoAlvo,
        if (objetivos != null) 'objetivos': objetivos,
        if (tarefas != null) 'tarefas': tarefas,
        if (requisitos != null) 'requisitos': requisitos,
      });


      final response = await http
          .post(
            Uri.parse(ApiConfig.institutionCreateProjeto),
            headers: _authHeaders,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.body.isEmpty) {
        return ApiResponse.error(
          message: 'Erro no servidor (resposta vazia). Verifique se a base de dados está atualizada.',
        );
      }

      final Map<String, dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 201 && jsonResponse['success'] == true) {
        print('✅ Projeto criado!');
        final id = jsonResponse['data']['id'] as int?;
        return ApiResponse.success(
          message: jsonResponse['message']?.toString() ?? 'Criado com sucesso',
          data: id ?? 0,
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message']?.toString() ?? 'Erro ao criar projeto',
        );
      }
    } catch (e, stackTrace) {
      print('💥 Erro ao criar projeto: $e');
      print('📚 Stack trace: $stackTrace');

      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Criar donativo
  Future<ApiResponse<int>> createDonativo({
    required String nome,
    required String descricao,
    required String localizacao,
    String? tipo,
    String? categoria,
    String? itensPrecisos,
    String? comoDoar,
    String? horarioRecepcao,
    String? contactoEmail,
    String? contactoTelefone,
    String? imagemUrl,
    String? website,
  }) async {
    if (_currentInstitution == null) {
      return ApiResponse.error(message: 'Instituição não autenticada');
    }

    print('🏢 [INSTITUTION] Criando donativo...');

    try {
      final body = jsonEncode({
        'nome': nome,
        'descricao': descricao,
        'localizacao': localizacao,
        'organizacao': _currentInstitution!.nome,
        if (tipo != null) 'tipo': tipo,
        if (categoria != null) 'categoria': categoria,
        if (itensPrecisos != null) 'itens_precisos': itensPrecisos,
        if (comoDoar != null) 'como_doar': comoDoar,
        if (horarioRecepcao != null) 'horario_recepcao': horarioRecepcao,
        if (contactoEmail != null) 'contacto_email': contactoEmail,
        if (contactoTelefone != null) 'contacto_telefone': contactoTelefone,
        if (imagemUrl != null) 'imagem_url': imagemUrl,
        if (website != null) 'website': website,
      });


      final response = await http
          .post(
            Uri.parse(ApiConfig.institutionCreateDonativo),
            headers: _authHeaders,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.body.isEmpty) {
        return ApiResponse.error(
          message: 'Erro no servidor (resposta vazia). Verifique se a base de dados está atualizada.',
        );
      }

      final Map<String, dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 201 && jsonResponse['success'] == true) {
        print('✅ Donativo criado!');
        final id = jsonResponse['data']['id'] as int?;
        return ApiResponse.success(
          message: jsonResponse['message']?.toString() ?? 'Criado com sucesso',
          data: id ?? 0,
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message']?.toString() ?? 'Erro ao criar donativo',
        );
      }
    } catch (e, stackTrace) {
      print('💥 Erro ao criar donativo: $e');
      print('📚 Stack trace: $stackTrace');

      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Atualizar conteúdo
  Future<ApiResponse<void>> updateContent({
    required String tipoConteudo,
    required int conteudoId,
    required Map<String, dynamic> dados,
  }) async {
    if (_currentInstitution == null) {
      return ApiResponse.error(message: 'Instituição não autenticada');
    }

    print('🏢 [INSTITUTION] Atualizando conteúdo...');

    try {
      final body = jsonEncode({
        'tipo_conteudo': tipoConteudo,
        'conteudo_id': conteudoId,
        ...dados,
      });


      final response = await http
          .put(
            Uri.parse(ApiConfig.institutionUpdateConteudo),
            headers: _authHeaders,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      final Map<String, dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        print('✅ Conteúdo atualizado!');
        return ApiResponse.success(
          message: jsonResponse['message']?.toString() ?? 'Atualizado com sucesso',
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message']?.toString() ?? 'Erro ao atualizar conteúdo',
        );
      }
    } catch (e, stackTrace) {
      print('💥 Erro ao atualizar conteúdo: $e');
      print('📚 Stack trace: $stackTrace');

      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Eliminar conteúdo (soft delete)
  Future<ApiResponse<void>> deleteContent({
    required String tipoConteudo,
    required int conteudoId,
    String? motivo,
  }) async {
    if (_currentInstitution == null) {
      return ApiResponse.error(message: 'Instituição não autenticada');
    }

    print('🏢 [INSTITUTION] Eliminando conteúdo...');

    try {
      final bodyMap = {
        'tipo_conteudo': tipoConteudo,
        'conteudo_id': conteudoId,
      };
      if (motivo != null && motivo.isNotEmpty) {
        bodyMap['motivo'] = motivo;
      }
      final body = jsonEncode(bodyMap);


      final response = await http
          .delete(
            Uri.parse(ApiConfig.institutionDeleteConteudo),
            headers: _authHeaders,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      final Map<String, dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        print('✅ Conteúdo eliminado!');
        return ApiResponse.success(
          message: jsonResponse['message']?.toString() ?? 'Eliminado com sucesso',
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message']?.toString() ?? 'Erro ao eliminar conteúdo',
        );
      }
    } catch (e, stackTrace) {
      print('💥 Erro ao eliminar conteúdo: $e');
      print('📚 Stack trace: $stackTrace');

      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Atualizar perfil da instituição
  Future<ApiResponse<Instituicao>> updateProfile({
    required Map<String, dynamic> dados,
  }) async {
    if (_currentInstitution == null) {
      return ApiResponse.error(message: 'Instituição não autenticada');
    }

    print('🏢 [INSTITUTION] Atualizando perfil...');

    try {
      final body = jsonEncode({
        ...dados,
      });


      final response = await http
          .post(
            Uri.parse(ApiConfig.institutionUpdatePerfil),
            headers: _authHeaders,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      final Map<String, dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        print('✅ Perfil atualizado!');
        final updatedInstitution = Instituicao.fromJson(jsonResponse['data']);
        _currentInstitution = updatedInstitution;
        await _saveInstitutionSession(updatedInstitution);

        return ApiResponse.success(
          message: jsonResponse['message']?.toString() ?? 'Perfil atualizado',
          data: updatedInstitution,
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message']?.toString() ?? 'Erro ao atualizar perfil',
        );
      }
    } catch (e, stackTrace) {
      print('💥 Erro ao atualizar perfil: $e');
      print('📚 Stack trace: $stackTrace');

      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Alterar password da instituição
  Future<ApiResponse<void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (_currentInstitution == null) {
      return ApiResponse.error(message: 'Instituição não autenticada');
    }

    print('🏢 [INSTITUTION] Alterando palavra-passe...');

    try {
      final body = jsonEncode({
        'instituicao_id': _currentInstitution!.id,
        'current_password': currentPassword,
        'new_password': newPassword,
      });

      final response = await http
          .post(
            Uri.parse(ApiConfig.institutionChangePassword),
            headers: _authHeaders,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      final Map<String, dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        print('✅ Palavra-passe alterada!');
        return ApiResponse.success(message: jsonResponse['message']?.toString() ?? 'Palavra-passe alterada');
      } else {
        return ApiResponse.error(
          message: jsonResponse['message']?.toString() ?? 'Erro ao alterar palavra-passe',
        );
      }
    } catch (e, stackTrace) {
      print('💥 Erro ao alterar palavra-passe: $e');
      print('📚 Stack trace: $stackTrace');

      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Eliminar conta da instituição
  Future<ApiResponse<void>> deleteAccount() async {
    if (_currentInstitution == null) {
      return ApiResponse.error(message: 'Instituição não autenticada');
    }

    print('[INSTITUTION] Eliminando conta...');

    try {
      final body = jsonEncode({
        'instituicao_id': _currentInstitution!.id,
      });

      final response = await http
          .post(
            Uri.parse(ApiConfig.institutionDeleteAccount),
            headers: _authHeaders,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('Status Code: ${response.statusCode}');
      print('Response body: ${response.body}');

      final Map<String, dynamic> jsonResponse = jsonDecode(utf8.decode(response.bodyBytes));

      if (jsonResponse['success'] == true) {
        await logout();
        return ApiResponse.success(
          message: jsonResponse['message']?.toString() ?? 'Conta eliminada com sucesso',
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message']?.toString() ?? 'Erro ao eliminar conta',
        );
      }
    } catch (e) {
      return ApiResponse.error(message: 'Erro de conexão: $e');
    }
  }

  /// Verificar sessão guardada
  Future<bool> checkSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final institutionJson = prefs.getString('institution');

      if (institutionJson != null) {
        print('✅ Sessão instituição encontrada');
        final institutionData = jsonDecode(institutionJson);
        _currentInstitution = Instituicao.fromJson(institutionData);
        _authToken = prefs.getString('institution_auth_token');

        // Atualizar FCM token no servidor (para receber notificações)
        try {
          await NotificationService().saveInstitutionTokenToServer(_currentInstitution!.id);
        } catch (e) {
          print('[INSTITUTION] Erro ao atualizar FCM token na sessão: $e');
        }

        return true;
      }

      print('⚠️ Nenhuma sessão de instituição guardada');
      return false;
    } catch (e) {
      print('❌ Erro ao verificar sessão instituição: $e');
      return false;
    }
  }

  /// Guardar sessão localmente
  Future<void> _saveInstitutionSession(Instituicao institution) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('institution', jsonEncode(institution.toJson()));
      print('💾 Sessão instituição guardada com sucesso');
    } catch (e) {
      print('❌ Erro ao guardar sessão instituição: $e');
    }
  }

  /// Guardar token de autenticação
  Future<void> _saveToken(String? token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (token != null) {
        await prefs.setString('institution_auth_token', token);
      } else {
        await prefs.remove('institution_auth_token');
      }
    } catch (e) {
      print('❌ Erro ao guardar token instituição: $e');
    }
  }

  /// Logout
  Future<void> logout() async {
    _currentInstitution = null;
    _authToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('institution');
    await prefs.remove('institution_auth_token');
    print('👋 Logout instituição realizado');
  }

  /// Atualizar instituição atual
  void updateCurrentInstitution(Instituicao institution) {
    _currentInstitution = institution;
    _saveInstitutionSession(institution);
  }

  /// Verificar se está autenticado
  bool get isAuthenticated => _currentInstitution != null;
}
