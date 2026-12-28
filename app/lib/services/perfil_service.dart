// lib/services/perfil_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/utilizadores.dart';
import '../models/api_response.dart';
import 'api_config.dart';

class PerfilService {
  // Singleton
  static final PerfilService _instance = PerfilService._internal();
  factory PerfilService() => _instance;
  PerfilService._internal();

  /// Obter perfil completo do utilizador
  Future<ApiResponse<Map<String, dynamic>>> getPerfil(int idUtilizador) async {
    try {
      final queryParams = {'id_utilizador': idUtilizador.toString()};

      final uri = Uri.parse(ApiConfig.getPerfil).replace(
        queryParameters: queryParams,
      );

      final response = await http
          .get(uri, headers: ApiConfig.authHeaders)
          .timeout(ApiConfig.connectionTimeout);

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        return ApiResponse.success(
          message: jsonResponse['message'],
          data: jsonResponse['data'],
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Erro ao buscar perfil',
        );
      }
    } catch (e) {
      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Atualizar perfil do utilizador
  Future<ApiResponse<Utilizador>> updatePerfil({
    required int idUtilizador,
    String? nome,
    String? telefone,
    String? morada,
    String? dataNascimento,
    String? passwordAtual,
    String? passwordNova,
  }) async {
    try {
      final body = {
        'id_utilizador': idUtilizador,
        if (nome != null) 'nome': nome,
        if (telefone != null) 'telefone': telefone,
        if (morada != null) 'morada': morada,
        if (dataNascimento != null) 'data_nascimento': dataNascimento,
        if (passwordAtual != null && passwordNova != null) ...{
          'password_atual': passwordAtual,
          'password': passwordNova,
        },
      };

      final response = await http
          .post(
            Uri.parse(ApiConfig.updatePerfil),
            headers: ApiConfig.authHeaders,
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.connectionTimeout);

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        final user = Utilizador.fromJson(jsonResponse['data']);

        return ApiResponse.success(
          message: jsonResponse['message'],
          data: user,
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Erro ao atualizar perfil',
        );
      }
    } catch (e) {
      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }
}