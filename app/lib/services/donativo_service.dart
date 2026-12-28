// Serviço responsável por listar e filtrar donativos disponíveis.
// Comunica com donativos.php.

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/donativo.dart';
import '../models/api_response.dart';
import 'api_config.dart'; 

class DonativoService {

  // static const String baseUrl = 'http://10.0.2.2/conectate_pap/api';

  // Obter todos os donativos
  Future<ApiResponse<List<Donativo>>> getDonativos({
    String? search,
    String? tipo,
    String? categoria,
    String? tipoUtilizador,
  }) async {
    try {
      String url = '${ApiConfig.baseUrl}/donativos.php';

      List<String> params = [];
      if (search != null && search.isNotEmpty) {
        params.add('search=${Uri.encodeComponent(search)}');
      }
      if (tipo != null && tipo.isNotEmpty) {
        params.add('tipo=${Uri.encodeComponent(tipo)}');
      }
      if (categoria != null && categoria.isNotEmpty) {
        params.add('categoria=${Uri.encodeComponent(categoria)}');
      }
      if (tipoUtilizador != null && tipoUtilizador.isNotEmpty) {
        params.add('tipo_utilizador=${Uri.encodeComponent(tipoUtilizador)}');
      }

      if (params.isNotEmpty) {
        url += '?${params.join('&')}';
      }

      print('🌐 Chamando API: $url');
      final response = await http.get(Uri.parse(url));
      print('📡 Status Code: ${response.statusCode}');
      print('📦 Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true) {
          final List<dynamic> donativosJson = data['data'] ?? [];
          final donativos =
              donativosJson.map((json) => Donativo.fromJson(json)).toList();

          print('✅ ${donativos.length} donativos carregados');

          return ApiResponse<List<Donativo>>(
            success: true,
            data: donativos,
            message: data['message'],
          );
        } else {
          return ApiResponse<List<Donativo>>(
            success: false,
            message: data['message'] ?? 'Erro ao carregar donativos',
          );
        }
      } else {
        return ApiResponse<List<Donativo>>(
          success: false,
          message: 'Erro de conexão: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('❌ Erro ao obter donativos: $e');
      return ApiResponse<List<Donativo>>(
        success: false,
        message: 'Erro: $e',
      );
    }
  }

  // Obter tipos de donativos disponíveis
  Future<ApiResponse<List<String>>> getTipos() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/donativos.php?action=getTipos'),
      );

      print('📡 getTipos - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true) {
          final List<dynamic> tiposJson = data['data'] ?? [];
          final tipos = tiposJson.map((e) => e.toString()).toList();

          print('✅ ${tipos.length} tipos carregados');

          return ApiResponse<List<String>>(
            success: true,
            data: tipos,
            message: data['message'],
          );
        } else {
          return ApiResponse<List<String>>(
            success: false,
            message: data['message'] ?? 'Erro ao carregar tipos',
          );
        }
      } else {
        return ApiResponse<List<String>>(
          success: false,
          message: 'Erro de conexão: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('❌ Erro ao obter tipos: $e');
      return ApiResponse<List<String>>(
        success: false,
        message: 'Erro: $e',
      );
    }
  }

  // Obter categorias de donativos disponíveis
  Future<ApiResponse<List<String>>> getCategorias() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/donativos.php?action=getCategorias'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true) {
          final List<dynamic> categoriasJson = data['data'] ?? [];
          final categorias = categoriasJson.map((e) => e.toString()).toList();

          return ApiResponse<List<String>>(
            success: true,
            data: categorias,
            message: data['message'],
          );
        } else {
          return ApiResponse<List<String>>(
            success: false,
            message: data['message'] ?? 'Erro ao carregar categorias',
          );
        }
      } else {
        return ApiResponse<List<String>>(
          success: false,
          message: 'Erro de conexão: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('❌ Erro ao obter categorias: $e');
      return ApiResponse<List<String>>(
        success: false,
        message: 'Erro: $e',
      );
    }
  }

  // Obter detalhes de um donativo específico
  Future<ApiResponse<Donativo>> getDonativo(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/donativos.php?id=$id'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true) {
          final donativo = Donativo.fromJson(data['data']);

          return ApiResponse<Donativo>(
            success: true,
            data: donativo,
            message: data['message'],
          );
        } else {
          return ApiResponse<Donativo>(
            success: false,
            message: data['message'] ?? 'Erro ao carregar donativo',
          );
        }
      } else {
        return ApiResponse<Donativo>(
          success: false,
          message: 'Erro de conexão: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('❌ Erro ao obter donativo: $e');
      return ApiResponse<Donativo>(
        success: false,
        message: 'Erro: $e',
      );
    }
  }
}
