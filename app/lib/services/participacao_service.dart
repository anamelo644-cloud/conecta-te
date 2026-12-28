// Serviço responsável por submeter e gerir participações com comprovativo fotográfico.
// Comunica com submit_participacao.php e get_participacoes.php.

import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/api_response.dart';
import '../models/participacao.dart';
import 'api_config.dart';

class ParticipacaoService {
  // Submeter nova participação com foto
  Future<ApiResponse> submitParticipacao({
    required int idUtilizador,
    required String tipo,
    required int idAtividade,
    required String nomeAtividade,
    required String dataParticipacao,
    required String descricaoAtividade,
    required File foto,
  }) async {
    try {
      print('📤 Iniciando submissão de participação...');
      print('🆔 ID Utilizador: $idUtilizador');
      print('📁 Tipo: $tipo');
      print('🎯 ID Atividade: $idAtividade');
      print('📅 Data: $dataParticipacao');

      final uri = Uri.parse('${ApiConfig.baseUrl}/submit_participacao.php');
      print('🌐 URL: $uri');

      var request = http.MultipartRequest('POST', uri);

      // Adicionar headers de autenticação
      request.headers.addAll(ApiConfig.authHeaders);

      // Adicionar campos de texto
      request.fields['id_utilizador'] = idUtilizador.toString();
      request.fields['tipo'] = tipo;
      request.fields['id_atividade'] = idAtividade.toString();
      request.fields['nome_atividade'] = nomeAtividade;
      request.fields['data_participacao'] = dataParticipacao;
      request.fields['descricao_atividade'] = descricaoAtividade;

      print('📋 Campos adicionados ao request');

      // Adicionar ficheiro de foto
      var stream = http.ByteStream(foto.openRead());
      var length = await foto.length();
      var multipartFile = http.MultipartFile(
        'foto',
        stream,
        length,
        filename: foto.path.split('/').last,
      );
      request.files.add(multipartFile);

      print('📷 Foto adicionada: ${foto.path.split('/').last} (${length} bytes)');

      // Enviar request
      print('🚀 Enviando request...');
      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      print('📊 Status Code: ${response.statusCode}');
      print('📄 Response Body: ${response.body}');

      // Verificar se a resposta está vazia
      if (response.body.isEmpty) {
        print('❌ Resposta vazia do servidor!');
        return ApiResponse(
          success: false,
          message: 'Erro: Servidor retornou resposta vazia. Verifique o PHP.',
        );
      }

      // Tentar fazer parse do JSON
      Map<String, dynamic> jsonResponse;
      try {
        jsonResponse = json.decode(response.body);
        print('✅ JSON parseado com sucesso');
      } catch (e) {
        print('❌ Erro ao fazer parse do JSON: $e');
        print('📄 Resposta recebida: ${response.body}');
        return ApiResponse(
          success: false,
          message: 'Erro ao processar resposta do servidor. Verifique os logs PHP.',
        );
      }

      if (response.statusCode == 201 || response.statusCode == 200) {
        print('✅ Participação submetida com sucesso!');
        return ApiResponse(
          success: true,
          message:
              jsonResponse['message'] ?? 'Participação submetida com sucesso!',
          data: jsonResponse['data'],
        );
      } else {
        print('⚠️ Erro na submissão: ${jsonResponse['message']}');
        return ApiResponse(
          success: false,
          message: jsonResponse['message'] ?? 'Erro ao submeter participação',
        );
      }
    } catch (e) {
      print('❌ Exceção capturada: $e');
      return ApiResponse(
        success: false,
        message: 'Erro de conexão: $e',
      );
    }
  }

  // Buscar minhas participações
  Future<ApiResponse<ParticipacoesResponse>> getMinhasParticipacoes({
    required int idUtilizador,
    String? estado,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final queryParams = {
        'id_utilizador': idUtilizador.toString(),
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (estado != null && estado != 'todas') {
        queryParams['estado'] = estado;
      }

      final uri = Uri.parse('${ApiConfig.baseUrl}/get_minhas_participacoes.php')
          .replace(queryParameters: queryParams);

      print('🌐 GET request: $uri');
      final response = await http.get(uri, headers: ApiConfig.authHeaders);

      print('📊 Status Code: ${response.statusCode}');
      print('📄 Response: ${response.body}');

      if (response.body.isEmpty) {
        print('❌ Resposta vazia!');
        return ApiResponse(
          success: false,
          message: 'Servidor retornou resposta vazia',
        );
      }

      final jsonResponse = json.decode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        final participacoesResponse =
            ParticipacoesResponse.fromJson(jsonResponse['data']);

        return ApiResponse(
          success: true,
          message: jsonResponse['message'] ?? 'Participações carregadas',
          data: participacoesResponse,
        );
      } else {
        return ApiResponse(
          success: false,
          message: jsonResponse['message'] ?? 'Erro ao carregar participações',
        );
      }
    } catch (e) {
      print('❌ Exceção: $e');
      return ApiResponse(
        success: false,
        message: 'Erro de conexão: $e',
      );
    }
  }

  // Apagar participação (apenas pendentes)
  Future<ApiResponse> deleteParticipacao({
    required int participacaoId,
    required int userId,
  }) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/delete_participacao.php');

      final response = await http.post(
        uri,
        headers: ApiConfig.authHeaders,
        body: json.encode({
          'participacao_id': participacaoId,
        }),
      );

      if (response.body.isEmpty) {
        return ApiResponse(
          success: false,
          message: 'Servidor retornou resposta vazia',
        );
      }

      final jsonResponse = json.decode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        return ApiResponse(
          success: true,
          message:
              jsonResponse['message'] ?? 'Participação apagada com sucesso',
        );
      } else {
        return ApiResponse(
          success: false,
          message: jsonResponse['message'] ?? 'Erro ao apagar participação',
        );
      }
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'Erro de conexão: $e',
      );
    }
  }
}