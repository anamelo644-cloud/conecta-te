// Serviço responsável por listar e filtrar projectos sociais.
// Comunica com get_projetos.php.

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/projeto.dart';
import '../models/api_response.dart';
import 'api_config.dart';

class ProjetoService {
  /// Listar projetos
  Future<ApiResponse<ProjetoList>> getProjetos({
    String? search,
    String? tipo,
    String? tipoUtilizador,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      if (tipo != null && tipo.isNotEmpty) {
        queryParams['tipo'] = tipo;
      }

      if (tipoUtilizador != null && tipoUtilizador.isNotEmpty) {
        queryParams['tipo_utilizador'] = tipoUtilizador;
      }

      final uri = Uri.parse('${ApiConfig.baseUrl}/get_projetos.php')
          .replace(queryParameters: queryParams);

      print('🔗 Projetos URL: $uri');

      final response = await http
          .get(uri, headers: ApiConfig.headers)
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Projetos - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));
        print('📦 Resposta completa projetos: $data');

        if (data['success'] == true) {
          final List<dynamic> projetosJson = data['data']['projetos'] ?? [];

          final projetos =
              projetosJson.map((json) => Projeto.fromJson(json)).toList();

          final projetoList = ProjetoList(
            items: projetos,
            totalItems:
                data['data']?['pagination']?['total_items'] ?? projetos.length,
            currentPage: data['data']?['pagination']?['current_page'] ?? page,
            totalPages: data['data']?['pagination']?['total_pages'] ?? 1,
          );

          return ApiResponse.success(
            message: 'Projetos carregados com sucesso',
            data: projetoList,
          );
        } else {
          return ApiResponse.error(
            message: data['message'] ?? 'Erro ao carregar projetos',
          );
        }
      } else {
        return ApiResponse.error(
          message: 'Erro no servidor: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('❌ Erro ao buscar projetos: $e');
      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Buscar tipos disponíveis (DINÂMICO)
  Future<ApiResponse<List<String>>> getTipos() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/get_tipos_projetos.php'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.connectionTimeout);

      final data = json.decode(utf8.decode(response.bodyBytes));

      if (data['success'] == true) {
        final List<String> tipos =
            (data['data']['tipos'] as List).map((e) => e.toString()).toList();

        return ApiResponse.success(
          message: 'Tipos carregados com sucesso',
          data: tipos,
        );
      } else {
        return ApiResponse.error(
          message: data['message'] ?? 'Erro ao buscar tipos',
        );
      }
    } catch (e) {
      print('❌ Erro ao buscar tipos: $e');
      return ApiResponse.error(
        message: 'Erro ao buscar tipos: ${e.toString()}',
      );
    }
  }
}

/// Model para lista paginada
class ProjetoList {
  final List<Projeto> items;
  final int totalItems;
  final int currentPage;
  final int totalPages;

  ProjetoList({
    required this.items,
    required this.totalItems,
    required this.currentPage,
    required this.totalPages,
  });
}
