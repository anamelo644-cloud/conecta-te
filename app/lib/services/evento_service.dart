// Serviço responsável por listar eventos e registar participações.
// Comunica com get_eventos.php e add_participacao.php.

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_response.dart';
import 'api_config.dart';

class EventoService {
  // Singleton
  static final EventoService _instance = EventoService._internal();
  factory EventoService() => _instance;
  EventoService._internal();

  /// Listar eventos disponíveis
  Future<ApiResponse<Map<String, dynamic>>> getEventos({
    String? tipo,
    int? idCategoria,
    String? localizacao,
    String? dataInicio,
    String? dataFim,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
        if (tipo != null) 'tipo': tipo,
        if (idCategoria != null) 'id_categoria': idCategoria.toString(),
        if (localizacao != null) 'localizacao': localizacao,
        if (dataInicio != null) 'data_inicio': dataInicio,
        if (dataFim != null) 'data_fim': dataFim,
        if (search != null) 'search': search,
      };

      final uri = Uri.parse(ApiConfig.getEventos).replace(
        queryParameters: queryParams,
      );

      final response = await http
          .get(uri, headers: ApiConfig.headers)
          .timeout(ApiConfig.connectionTimeout);

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        return ApiResponse.success(
          message: jsonResponse['message'],
          data: jsonResponse['data'],
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Erro ao buscar eventos',
        );
      }
    } catch (e) {
      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Adicionar participação em evento
  Future<ApiResponse<Map<String, dynamic>>> addParticipacao({
    required int idEvento,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.addParticipacao),
            headers: ApiConfig.authHeaders,
            body: jsonEncode({
              'id_evento': idEvento,
            }),
          )
          .timeout(ApiConfig.connectionTimeout);

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 201 && jsonResponse['success'] == true) {
        return ApiResponse.success(
          message: jsonResponse['message'],
          data: jsonResponse['data'],
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Erro ao adicionar participação',
        );
      }
    } catch (e) {
      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Obter participações do utilizador
  Future<ApiResponse<Map<String, dynamic>>> getUserParticipacoes({
    required int idUtilizador,
    String status = 'todos',
  }) async {
    try {
      final queryParams = <String, String>{
        'id_utilizador': idUtilizador.toString(),
        'status': status,
      };

      final uri = Uri.parse(ApiConfig.getUserParticipacoes).replace(
        queryParameters: queryParams,
      );

      final response = await http
          .get(uri, headers: ApiConfig.headers)
          .timeout(ApiConfig.connectionTimeout);

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        return ApiResponse.success(
          message: jsonResponse['message'],
          data: jsonResponse['data'],
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Erro ao buscar participações',
        );
      }
    } catch (e) {
      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Buscar tipos de eventos disponíveis (DINÂMICO)
  Future<ApiResponse<List<String>>> getTipos() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/get_tipos_eventos.php'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.connectionTimeout);

      final data = json.decode(utf8.decode(response.bodyBytes));

      if (data['success'] == true) {
        final List<String> tipos =
            (data['data']['tipos'] as List).map((e) => e.toString()).toList();

        return ApiResponse.success(
          message: 'Tipos de eventos carregados com sucesso',
          data: tipos,
        );
      } else {
        return ApiResponse.error(
          message: data['message'] ?? 'Erro ao buscar tipos de eventos',
        );
      }
    } catch (e) {
      print('Erro ao buscar tipos de eventos: $e');
      return ApiResponse.error(
        message: 'Erro ao buscar tipos de eventos: ${e.toString()}',
      );
    }
  }

  /// Buscar categorias de eventos disponíveis (DINÂMICO)
  Future<ApiResponse<List<String>>> getCategorias() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/get_categorias_eventos.php'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.connectionTimeout);

      final data = json.decode(utf8.decode(response.bodyBytes));

      if (data['success'] == true) {
        final List<String> categorias =
            (data['data']['categorias'] as List).map((e) => e.toString()).toList();

        return ApiResponse.success(
          message: 'Categorias de eventos carregadas com sucesso',
          data: categorias,
        );
      } else {
        return ApiResponse.error(
          message: data['message'] ?? 'Erro ao buscar categorias de eventos',
        );
      }
    } catch (e) {
      return ApiResponse.error(
        message: 'Erro ao buscar categorias de eventos: ${e.toString()}',
      );
    }
  }
}
