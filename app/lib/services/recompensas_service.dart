// lib/services/recompensa_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recompensas.dart';
import '../models/api_response.dart';
import 'api_config.dart';

class RecompensaService {
  // Singleton
  static final RecompensaService _instance = RecompensaService._internal();
  factory RecompensaService() => _instance;
  RecompensaService._internal();

  /// Listar recompensas disponíveis
  Future<ApiResponse<List<Recompensa>>> getRecompensas({
    int? idUtilizador,
    bool apenasDisponiveis = false,
  }) async {
    try {
      // Construir query params
      final queryParams = <String, String>{
        if (idUtilizador != null) 'id_utilizador': idUtilizador.toString(),
        if (apenasDisponiveis) 'apenas_disponiveis': 'true',
      };

      final uri = Uri.parse(ApiConfig.getRecompensas).replace(
        queryParameters: queryParams,
      );

      final response = await http
          .get(uri, headers: ApiConfig.authHeaders)
          .timeout(ApiConfig.connectionTimeout);

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        final List<dynamic> recompensasList = jsonResponse['data']['recompensas'];
        final recompensas = recompensasList
            .map((json) => Recompensa.fromJson(json))
            .toList();

        return ApiResponse.success(
          message: jsonResponse['message'],
          data: recompensas,
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Erro ao buscar recompensas',
        );
      }
    } catch (e) {
      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Resgatar recompensa (trocar pontos)
  Future<ApiResponse<Map<String, dynamic>>> resgatarRecompensa({
    required int idUtilizador,
    required int idRecompensa,
    String? moradaEnvio,
  }) async {
    try {
      final Map<String, dynamic> body = {
        'id_utilizador': idUtilizador,
        'id_recompensa': idRecompensa,
        if (moradaEnvio != null) 'morada_envio': moradaEnvio,
      };

      final response = await http
          .post(
            Uri.parse(ApiConfig.resgatarRecompensa),
            headers: ApiConfig.authHeaders,
            body: jsonEncode(body),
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
          message: jsonResponse['message'] ?? 'Erro ao resgatar recompensa',
          details: jsonResponse['details'],
        );
      }
    } catch (e) {
      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Obter histórico de resgates do utilizador
  Future<ApiResponse<List<Map<String, dynamic>>>> getResgates({
    required int idUtilizador,
  }) async {
    try {
      final uri = Uri.parse(ApiConfig.getResgates).replace(
        queryParameters: {'id_utilizador': idUtilizador.toString()},
      );

      final response = await http
          .get(uri, headers: ApiConfig.authHeaders)
          .timeout(ApiConfig.connectionTimeout);

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        final List<dynamic> resgatesList = jsonResponse['data']['resgates'];
        final resgates = resgatesList.cast<Map<String, dynamic>>();

        return ApiResponse.success(
          message: jsonResponse['message'],
          data: resgates,
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Erro ao buscar resgates',
        );
      }
    } catch (e) {
      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }
}