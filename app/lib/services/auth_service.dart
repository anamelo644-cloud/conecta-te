// lib/services/auth_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/utilizadores.dart';
import '../models/api_response.dart';
import 'api_config.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId:
        'O-TEU-CLIENT-ID.apps.googleusercontent.com',
  );

  Utilizador? _currentUser;
  Utilizador? get currentUser => _currentUser;

  String? _authToken;
  String? get authToken => _authToken;

  /// Login do utilizador
Future<ApiResponse<Utilizador>> login(String email, String password) async {
  try {
    final body = jsonEncode({
      'email': email,
      'password': password,
    });

    final response = await http
        .post(
          Uri.parse(ApiConfig.login),
          headers: ApiConfig.headers,
          body: body,
        )
        .timeout(ApiConfig.connectionTimeout);

    final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

    if (response.statusCode == 200 && jsonResponse['success'] == true) {
      final userData = Map<String, dynamic>.from(jsonResponse['data']);
      userData['telefone'] = userData['telefone']?.toString();
      userData['morada'] = userData['morada']?.toString();
      userData['data_nascimento'] = userData['data_nascimento']?.toString();

      final user = Utilizador.fromJson(userData);
      _currentUser = user;
      _authToken = userData['token']?.toString();

      await _saveUserSession(user);
      await _saveToken(_authToken);

      return ApiResponse.success(
        message: jsonResponse['message'],
        data: user,
      );
    } else {
      return ApiResponse.error(
        message: jsonResponse['message'] ?? 'Erro ao fazer login',
        details: jsonResponse['details'],
      );
    }
  } catch (e) {
    return ApiResponse.error(
      message: 'Erro de conexão: ${e.toString()}',
    );
  }
}

/// Google Sign-In
Future<ApiResponse<Utilizador>> signInWithGoogle() async {
  try {
    await _googleSignIn.signOut();

    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

    if (googleUser == null) {
      return ApiResponse.error(message: 'Login cancelado');
    }

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final UserCredential userCredential =
        await _firebaseAuth.signInWithCredential(credential);
    final User? firebaseUser = userCredential.user;

    if (firebaseUser == null) {
      return ApiResponse.error(message: 'Erro na autenticação Firebase');
    }

    // O servidor confirma este token com a Google
    final idToken = await firebaseUser.getIdToken();
    if (idToken == null) {
      return ApiResponse.error(message: 'Erro na autenticação Firebase');
    }

    final apiResponse = await _loginOrRegisterWithGoogle(idToken);

    return apiResponse;
  } catch (e) {
    return ApiResponse.error(
      message: 'Erro ao fazer login com Google: ${e.toString()}',
    );
  }
}

  /// Verificar se utilizador existe na API
  Future<ApiResponse<Utilizador>> _loginOrRegisterWithGoogle(
      String idToken) async {
    print('🔐 [AUTH] Verificando utilizador na API...');

    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.baseUrl + '/google_login.php'),
            headers: ApiConfig.headers,
            body: jsonEncode({'id_token': idToken}),
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.body.isEmpty) {
        return ApiResponse.error(
          message: 'Servidor retornou resposta vazia (Status: ${response.statusCode}). Verifique o endpoint google_login.php no servidor.',
        );
      }

      final Map<String, dynamic> jsonResponse;
      try {
        jsonResponse = jsonDecode(response.body);
      } catch (e) {
        return ApiResponse.error(
          message: 'Resposta inválida do servidor (Status: ${response.statusCode})',
        );
      }

      if (jsonResponse['success'] == true) {
        final userData = Map<String, dynamic>.from(jsonResponse['data']);
        userData['telefone'] = userData['telefone']?.toString();
        userData['morada'] = userData['morada']?.toString();
        userData['data_nascimento'] = userData['data_nascimento']?.toString();

        final user = Utilizador.fromJson(userData);
        _currentUser = user;

        // Guardar token de autenticação (corrigido)
        _authToken = userData['token']?.toString();
        print('🔑 [Google Login] Token recebido: ${_authToken != null ? "${_authToken!.substring(0, 10)}..." : "NULL"}');

        await _saveUserSession(user);
        await _saveToken(_authToken);

        return ApiResponse.success(
          message: jsonResponse['message'],
          data: user,
        );
      } else if (jsonResponse['requires_registration'] == true) {
        // Utilizador não existe - precisa de registo
        print('⚠️ Utilizador não existe, requer registo');
        return ApiResponse.error(
          message: 'requires_registration',
          details: {
            'google_data': jsonResponse['google_data'],
          },
        );
      } else {
        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Erro ao processar login Google',
        );
      }
    } catch (e) {
      print('💥 Erro ao comunicar com API: $e');
      return ApiResponse.error(
        message: 'Erro de conexão com servidor: ${e.toString()}',
      );
    }
  }

  /// Registar utilizador via Google (apos escolher tipo de conta)
  Future<ApiResponse<Utilizador>> registerWithGoogle({
    required String nome,
    required String tipo,
    int? idade,
    String? genero,
    String? telefone,
    String? morada,
    String? dataNascimento,
    String? fotoPerfil,
  }) async {
    print('🔐 [AUTH] Registando utilizador via Google...');

    try {
      // Token novo: o anterior pode ter expirado enquanto preenchia o formulário
      final idToken = await _firebaseAuth.currentUser?.getIdToken();
      if (idToken == null) {
        return ApiResponse.error(
          message: 'A sessão Google expirou. Volta a entrar com o Google.',
        );
      }

      final body = jsonEncode({
        'id_token': idToken,
        'nome': nome,
        'tipo': tipo,
        if (idade != null) 'idade': idade,
        if (genero != null) 'genero': genero,
        if (telefone != null) 'telefone': telefone,
        if (morada != null) 'morada': morada,
        if (dataNascimento != null) 'data_nascimento': dataNascimento,
        if (fotoPerfil != null) 'foto_perfil': fotoPerfil,
      });

      final response = await http
          .post(
            Uri.parse(ApiConfig.baseUrl + '/google_register.php'),
            headers: ApiConfig.headers,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 201 && jsonResponse['success'] == true) {
        print('✅ Registo via Google bem-sucedido!');

        final userData =
            jsonResponse['data']['utilizador'] ?? jsonResponse['data'];
        final user = Utilizador.fromJson(userData);
        _currentUser = user;

        // Guardar token de autenticação (corrigido)
        _authToken = jsonResponse['data']['token']?.toString() ?? userData['token']?.toString();
        print('🔑 [Google Register] Token recebido: ${_authToken != null ? "${_authToken!.substring(0, 10)}..." : "NULL"}');

        await _saveUserSession(user);
        await _saveToken(_authToken);

        return ApiResponse.success(
          message: jsonResponse['message'],
          data: user,
        );
      } else {
        print('❌ Registo via Google falhou: ${jsonResponse['message']}');

        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Erro ao criar conta',
        );
      }
    } catch (e, stackTrace) {
      print('💥 Erro no registo via Google: $e');
      print('📚 Stack trace: $stackTrace');

      return ApiResponse.error(
        message: 'Erro de conexão: ${e.toString()}',
      );
    }
  }

  /// Registo - COM IDADE E GÉNERO
  Future<ApiResponse<Utilizador>> register({
    required String nome,
    required int idade,
    required String genero,
    required String email,
    required String password,
    required String tipo,
    String? telefone,
    String? morada,
    String? dataNascimento,
    String? fotoPerfil, // ← NOVO
  }) async {
    print('🔐 [AUTH] Iniciando registo...');
    print(
        '📝 Dados: nome=$nome, idade=$idade, genero=$genero, email=$email, tipo=$tipo');

    try {
      final body = jsonEncode({
        'nome': nome,
        'idade': idade,
        'genero': genero,
        'email': email,
        'password': password,
        'tipo': tipo,
        if (telefone != null) 'telefone': telefone,
        if (morada != null) 'morada': morada,
        if (dataNascimento != null) 'data_nascimento': dataNascimento,
        if (fotoPerfil != null) 'foto_perfil': fotoPerfil, // ← NOVO
      });


      final response = await http
          .post(
            Uri.parse(ApiConfig.register),
            headers: ApiConfig.headers,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Registo - Status: ${response.statusCode}');
      print('📥 Registo - Body: ${response.body}');

      if (response.body.isEmpty) {
        return ApiResponse.error(
          message: 'Servidor retornou resposta vazia. Tente novamente.',
        );
      }

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 201 && jsonResponse['success'] == true) {
        print('✅ Registo bem-sucedido!');

        final userData =
            jsonResponse['data']['utilizador'] ?? jsonResponse['data'];
        final user = Utilizador.fromJson(userData);
        _currentUser = user;
        _authToken = jsonResponse['data']['token']?.toString();
        await _saveUserSession(user);
        await _saveToken(_authToken);

        return ApiResponse.success(
          message: jsonResponse['message'],
          data: user,
        );
      } else {
        print('❌ Registo falhou: ${jsonResponse['message']}');

        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Erro ao criar conta',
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

  /// Verificar sessão guardada
  Future<bool> checkSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user');

      if (userJson != null) {
        print('✅ Sessão encontrada');
        final userData = jsonDecode(userJson);
        _currentUser = Utilizador.fromJson(userData);
        _authToken = prefs.getString('auth_token');
        return true;
      }

      print('⚠️ Nenhuma sessão guardada');
      return false;
    } catch (e) {
      print('❌ Erro ao verificar sessão: $e');
      return false;
    }
  }

  /// Guardar sessão localmente
  Future<void> _saveUserSession(Utilizador user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user', jsonEncode(user.toJson()));
      print('💾 Sessão guardada com sucesso');
    } catch (e) {
      print('❌ Erro ao guardar sessão: $e');
    }
  }

  /// Guardar token de autenticação
  Future<void> _saveToken(String? token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (token != null) {
        await prefs.setString('auth_token', token);
      } else {
        await prefs.remove('auth_token');
      }
    } catch (e) {
      print('❌ Erro ao guardar token: $e');
    }
  }

  /// Logout
  Future<void> logout() async {
    _currentUser = null;
    _authToken = null;
    await _firebaseAuth.signOut();
    await _googleSignIn.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    await prefs.remove('auth_token');
    print('👋 Logout realizado');
  }

  /// Atualizar utilizador atual
  void updateCurrentUser(Utilizador user) {
    _currentUser = user;
    _saveUserSession(user);
  }

  /// Verificar se está autenticado
  bool get isAuthenticated => _currentUser != null;

  /// Eliminar conta
  Future<ApiResponse<void>> deleteAccount() async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.deleteAccount),
            headers: ApiConfig.authHeaders,
          )
          .timeout(ApiConfig.connectionTimeout);

      final jsonResponse = jsonDecode(response.body);

      if (jsonResponse['success'] == true) {
        await logout();
        return ApiResponse.success(message: jsonResponse['message']);
      } else {
        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Erro ao eliminar conta',
        );
      }
    } catch (e) {
      return ApiResponse.error(message: 'Erro de conexão: $e');
    }
  }

  /// Atualizar perfil do utilizador
  Future<ApiResponse<Utilizador>> updateProfile({
    required int userId,
    String? nome,
    String? telefone,
    String? morada,
    String? dataNascimento,
    String? fotoPerfil,
  }) async {
    print('🔐 [AUTH] Atualizando perfil...');
    print('📝 UserId: $userId');

    try {
      final body = jsonEncode({
        'id_utilizador': userId,
        if (nome != null) 'nome': nome,
        if (telefone != null) 'telefone': telefone,
        if (morada != null) 'morada': morada,
        if (dataNascimento != null) 'data_nascimento': dataNascimento,
        if (fotoPerfil != null) 'foto_perfil': fotoPerfil,
      });


      final response = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/update_profile.php'),
            headers: ApiConfig.authHeaders,
            body: body,
          )
          .timeout(ApiConfig.connectionTimeout);

      print('📥 Status Code: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      if (response.statusCode == 200 && jsonResponse['success'] == true) {
        print('✅ Perfil atualizado com sucesso!');

        final userData = Map<String, dynamic>.from(jsonResponse['data']);
        userData['telefone'] = userData['telefone']?.toString();
        userData['morada'] = userData['morada']?.toString();
        userData['data_nascimento'] = userData['data_nascimento']?.toString();

        final user = Utilizador.fromJson(userData);
        _currentUser = user;
        await _saveUserSession(user);

        return ApiResponse.success(
          message: jsonResponse['message'],
          data: user,
        );
      } else {
        print('❌ Atualizacao falhou: ${jsonResponse['message']}');

        return ApiResponse.error(
          message: jsonResponse['message'] ?? 'Erro ao atualizar perfil',
        );
      }
    } catch (e, stackTrace) {
      print('💥 Erro ao atualizar perfil: $e');
      print('📚 Stack trace: $stackTrace');

      return ApiResponse.error(
        message: 'Erro de ligação: ${e.toString()}',
      );
    }
  }
}
