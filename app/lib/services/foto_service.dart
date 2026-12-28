// lib/services/foto_service.dart

import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'api_config.dart';
import 'auth_service.dart';
import 'institution_service.dart';

class FotoService {
  // ⬇️ REMOVIDO: IP fixo
  
  // ⬇️ AGORA usa ApiConfig.baseUrl que muda automaticamente

  static Future<String?> uploadFoto(File imageFile, {int? userId}) async {
    try {
      print('📤 Iniciando upload de foto...');
      final uri = Uri.parse('${ApiConfig.baseUrl}/upload_photo_workaround.php');

      final request = http.MultipartRequest('POST', uri);

      // O servidor identifica a pessoa pelo token
      final token = AuthService().authToken;
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      // Adicionar ficheiro
      request.files.add(
        await http.MultipartFile.fromPath('foto', imageFile.path),
      );

      // Adicionar user_id se fornecido
      if (userId != null) {
        request.fields['user_id'] = userId.toString();
      }

      print('🌐 Enviando para $uri...');

      // 🔥 TIMEOUT DE 60 SEGUNDOS PARA UPLOAD DE FOTO
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          print('⏰ Upload timeout após 60 segundos');
          throw Exception('Timeout ao fazer upload da foto');
        },
      );

      final response = await http.Response.fromStream(streamedResponse);

      print('📥 Status do upload: ${response.statusCode}');
      print('📥 Response: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        if (responseData['success'] == true) {
          // A resposta vem dentro de 'data' -> 'foto_url'
          final fotoUrl = responseData['data']?['foto_url'];
          print('✅ Upload bem-sucedido: $fotoUrl');
          return fotoUrl;
        } else {
          print('❌ Erro no upload: ${responseData['message']}');
          return null;
        }
      } else {
        print('❌ Erro HTTP: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('💥 Erro ao fazer upload da foto: $e');
      return null;
    }
  }

  /// Upload de imagem para conteúdos de instituição (sem user_id)
  static Future<String?> uploadContentImage(File imageFile) async {
    try {
      print('📤 Iniciando upload de imagem de conteúdo...');
      final uri = Uri.parse('${ApiConfig.baseUrl}/upload_content_image.php');

      final request = http.MultipartRequest('POST', uri);

      // Usado por instituições (conteúdos) e por utilizadores (reportes, sugestões)
      final token = InstitutionService().authToken ?? AuthService().authToken;
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.files.add(
        await http.MultipartFile.fromPath('foto', imageFile.path),
      );

      print('🌐 Enviando para $uri...');

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
        onTimeout: () {
          print('⏰ Upload timeout após 60 segundos');
          throw Exception('Timeout ao fazer upload da imagem');
        },
      );

      final response = await http.Response.fromStream(streamedResponse);

      print('📥 Status do upload: ${response.statusCode}');
      print('📥 Response: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['success'] == true) {
          final fotoUrl = responseData['data']?['foto_url'];
          print('✅ Upload de conteúdo bem-sucedido: $fotoUrl');
          return fotoUrl;
        } else {
          print('❌ Erro no upload: ${responseData['message']}');
          return null;
        }
      } else {
        print('❌ Erro HTTP: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('💥 Erro ao fazer upload de imagem de conteúdo: $e');
      return null;
    }
  }

  static Future<File?> selecionarFoto() async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (image != null) {
      return File(image.path);
    }

    return null;
  }

  static Future<File?> tirarFoto() async {
    final ImagePicker picker = ImagePicker();

    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (image != null) {
      return File(image.path);
    }

    return null;
  }
}