// lib/services/email_verification_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'auth_service.dart';

class EmailVerificationService {
  Future<Map<String, dynamic>> sendVerificationEmail(int userId) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.sendEmailVerification),
        headers: ApiConfig.authHeaders,
        body: jsonEncode({'user_id': userId}),
      ).timeout(ApiConfig.connectionTimeout);

      final data = jsonDecode(response.body);
      return {'success': data['success'] == true, 'message': data['message'] ?? 'Erro desconhecido'};
    } catch (e) {
      return {'success': false, 'message': 'Erro de ligação: $e'};
    }
  }

  Future<Map<String, dynamic>> verifyCode(int userId, String code) async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.verifyEmail),
        headers: ApiConfig.authHeaders,
        body: jsonEncode({'user_id': userId, 'code': code}),
      ).timeout(ApiConfig.connectionTimeout);

      final data = jsonDecode(response.body);
      return {'success': data['success'] == true, 'message': data['message'] ?? 'Erro desconhecido'};
    } catch (e) {
      return {'success': false, 'message': 'Erro de ligação: $e'};
    }
  }

  Future<bool> cancelRegistration() async {
    try {
      final response = await http.post(
        Uri.parse(ApiConfig.cancelRegistration),
        headers: ApiConfig.authHeaders,
      ).timeout(ApiConfig.connectionTimeout);

      final data = jsonDecode(response.body);
      return data['success'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isEmailVerified(int userId) async {
    try {
      final token = AuthService().authToken;
      final response = await http.get(
        Uri.parse('${ApiConfig.checkEmailVerified}?user_id=$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ).timeout(ApiConfig.connectionTimeout);

      final data = jsonDecode(response.body);
      return data['verified'] == true;
    } catch (_) {
      return false;
    }
  }
}
