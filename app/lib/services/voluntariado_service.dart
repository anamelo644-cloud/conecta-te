// Serviço responsável por listar voluntariados e categorias.
// Comunica com get_voluntariados.php e get_categorias_voluntariados.php.

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/voluntariado.dart';
import '../models/api_response.dart';
import 'api_config.dart';

class VoluntariadoService {
  /// Listar voluntariados
  Future<ApiResponse<VoluntariadoList>> getVoluntariados({
    String? search,
    String? tipo,
    String? categoria,
    String? tipoUtilizador,
    bool apenasAtivos = true,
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

      if (categoria != null && categoria.isNotEmpty) {
        queryParams['categoria'] = categoria;
      }

      if (tipoUtilizador != null && tipoUtilizador.isNotEmpty) {
        queryParams['tipo_utilizador'] = tipoUtilizador;
      }

      if (apenasAtivos) {
        queryParams['apenas_ativos'] = '1';
      }

      final uri = Uri.parse('${ApiConfig.baseUrl}/get_voluntariados.php')
          .replace(queryParameters: queryParams);

      final response = await http
          .get(uri, headers: ApiConfig.headers)
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Voluntariados - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(utf8.decode(response.bodyBytes));

        if (data['success'] == true) {
          // CORRETO - Aceder a data['data']['voluntariados']
          final List<dynamic> voluntariadosJson =
              data['data']['voluntariados'] ?? [];

          final voluntariados = voluntariadosJson
              .map((json) => Voluntariado.fromJson(json))
              .toList();

          final voluntariadoList = VoluntariadoList(
            items: voluntariados,
            totalItems: data['data']['pagination']?['total_items'] ??
                voluntariados.length,
            currentPage: data['data']['pagination']?['current_page'] ?? page,
            totalPages: data['data']['pagination']?['total_pages'] ?? 1,
          );

          return ApiResponse.success(
            message: 'Voluntariados carregados com sucesso',
            data: voluntariadoList,
          );
        } else {
          return ApiResponse.error(
            message: data['message'] ?? 'Erro ao carregar voluntariados',
          );
        }
      } else {
        return ApiResponse.error(
          message: 'Erro no servidor: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Erro ao buscar voluntariados: $e');
      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Buscar categorias disponíveis (DINÂMICO)
  Future<ApiResponse<List<String>>> getCategorias() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/get_categorias_voluntariados.php'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.connectionTimeout);

      final data = json.decode(utf8.decode(response.bodyBytes));

      if (data['success'] == true) {
        final List<String> categorias = (data['data']['categorias'] as List)
            .map((e) => e.toString())
            .toList();

        return ApiResponse.success(
          message: 'Categorias carregadas com sucesso',
          data: categorias,
        );
      } else {
        return ApiResponse.error(
          message: data['message'] ?? 'Erro ao buscar categorias',
        );
      }
    } catch (e) {
      print('❌ Erro ao buscar categorias: $e');
      return ApiResponse.error(
        message: 'Erro ao buscar categorias: ${e.toString()}',
      );
    }
  }
}

/// Model para lista paginada
class VoluntariadoList {
  final List<Voluntariado> items;
  final int totalItems;
  final int currentPage;
  final int totalPages;

  VoluntariadoList({
    required this.items,
    required this.totalItems,
    required this.currentPage,
    required this.totalPages,
  });
}
