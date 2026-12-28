// lib/pages/login_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/app_provider.dart';
import '../providers/theme_provider.dart';
import '../services/auth_service.dart';
import '../main.dart';
import 'register_page.dart';
import 'main_shell.dart';
import 'first_time_consent_screen.dart';
import 'forgot_password_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _obscurePassword = true;

  late AnimationController _fadeController;
  late AnimationController _leftScrollController;
  late AnimationController _rightScrollController;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _leftScrollController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat();

    _rightScrollController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 45),
    )..repeat();
    
    _tryAutoLogin();
  }

  Future<void> _tryAutoLogin() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final hasSession = await provider.initialize();
    if (hasSession && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
    }
  }
  
  @override
  void dispose() {
    _fadeController.dispose();
    _leftScrollController.dispose();
    _rightScrollController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    final provider = Provider.of<AppProvider>(context, listen: false);
    final email = _emailController.text.trim();
    final success = await provider.login(
      email,
      _passwordController.text,
    );

    setState(() => _isLoading = false);

    if (success) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_google_account', false);
      await _handlePostLoginFlow();
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(provider.errorMessage ?? 'Erro ao fazer login'),
              ),
            ],
          ),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _handleGoogleSignIn() async {
    setState(() => _isGoogleLoading = true);

    final authService = AuthService();
    final response = await authService.signInWithGoogle();

    setState(() => _isGoogleLoading = false);

    if (response.success && response.data != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_google_account', true);
      final provider = Provider.of<AppProvider>(context, listen: false);
      await provider.setUser(response.data!);

      await _handlePostLoginFlow();
    } else if (response.message == 'requires_registration') {
      // Utilizador novo via Google - redirecionar para registro
      if (!mounted) return;

      final googleData = response.details?['google_data'] as Map<String, dynamic>?;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => RegisterPage(
            googleData: googleData,
          ),
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(response.message),
              ),
            ],
          ),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  Future<void> _handlePostLoginFlow() async {
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final provider = Provider.of<AppProvider>(context, listen: false);
    final userId = provider.currentUser?.id;

    if (userId == null) {
      // Navegar direto para MainShell se não temos userId
      if (!mounted) return;
      context.read<ThemeProvider>().setTheme(ThemeMode.light);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()),
        (route) => false,
      );
      return;
    }

    final userConsentKey = 'consent_completed_$userId';
    final hasCompletedConsent = prefs.getBool(userConsentKey) ?? false;
    final isFirstLoginFlag = prefs.getBool('is_first_login') ?? false;
    final shouldShowConsent = !hasCompletedConsent && isFirstLoginFlag;

    if (shouldShowConsent) {
      if (!mounted) return;

      final preferences = await Navigator.push<Map<String, dynamic>>(
        context,
        MaterialPageRoute(
          builder: (ctx) => const FirstTimeConsentScreen(),
        ),
      );

      if (preferences != null) {
        await prefs.setBool('push_notifications', preferences['pushNotifications'] ?? true);
        await prefs.setBool('analytics_enabled', preferences['analytics'] ?? true);
        await prefs.setBool('email_promotions', preferences['emailPromotions'] ?? false);
        await prefs.setBool('location_permission', preferences['locationPermission'] ?? true);
      }

      await prefs.setBool(userConsentKey, true);
      await prefs.setBool('is_first_login', false);
    }

    if (!mounted) return;

    // Verificar se autenticação biométrica está ativada
    final biometricEnabled = prefs.getBool('biometric_enabled') ?? false;
    if (biometricEnabled) {
      final localAuth = LocalAuthentication();
      try {
        final authenticated = await localAuth.authenticate(
          localizedReason: 'Confirme a sua identidade para aceder à app',
          options: const AuthenticationOptions(
            stickyAuth: true,
            biometricOnly: false,
          ),
        );
        if (!authenticated) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Autenticação biométrica falhou'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return; // Não navega para MainShell
        }
      } on PlatformException {
        // Se houver erro, permite continuar (não bloquear o utilizador)
      }
    }

    if (!mounted) return;

    context.read<ThemeProvider>().setTheme(ThemeMode.light);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false,
    );

  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        brightness: Brightness.light,
        primaryColor: Palette.green7,
        scaffoldBackgroundColor: Colors.white,
        cardColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Palette.green7,
          brightness: Brightness.light,
          primary: Palette.green7,
          secondary: Palette.green5,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Palette.green7.withOpacity(0.5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Palette.green7, width: 2),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Palette.green7,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        useMaterial3: true,
      ),
      child: Scaffold(
      body: Stack(
        children: [
          _buildPhotoCarousel(),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Palette.green7.withOpacity(0.82),
                  Palette.green5.withOpacity(0.72),
                  Palette.green3.withOpacity(0.68),
                  Colors.white.withOpacity(0.93),
                ],
                stops: const [0.0, 0.3, 0.6, 0.9],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
                child: FadeTransition(
                  opacity: _fadeController,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 15,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: Image.asset(
                              'assets/images/logo.png',
                              width: 68,
                              height: 68,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.volunteer_activism,
                                  size: 44,
                                  color: Palette.green7,
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Conecta-te',
                          style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.2,
                            shadows: [
                              Shadow(
                                color: Colors.black38,
                                offset: Offset(0, 3),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Juntos somos mais fortes',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontStyle: FontStyle.italic,
                            shadows: [
                              Shadow(
                                color: Colors.black26,
                                offset: Offset(0, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 25,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          child: Column(
                            children: [
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  labelText: 'Email',
                                  hintText: 'exemplo@email.com',
                                  prefixIcon: Container(
                                    margin: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Palette.green1,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.email_outlined,
                                        color: Palette.green7),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: Palette.green1,
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor insira o email';
                                  }
                                  if (!value.contains('@')) {
                                    return 'Email inválido';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  hintText: 'Insira a sua password',
                                  prefixIcon: Container(
                                    margin: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Palette.green1,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.lock_outline,
                                        color: Palette.green7),
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: Palette.green7,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _obscurePassword = !_obscurePassword;
                                      });
                                    },
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: Palette.green1,
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Por favor insira a palavra-passe';
                                  }
                                  if (value.length < 6) {
                                    return 'Password deve ter pelo menos 6 caracteres';
                                  }
                                  return null;
                                },
                              ),
                              // Link Esqueci-me da palavra-passe
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const ForgotPasswordPage(),
                                      ),
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                  ),
                                  child: Text(
                                    'Esqueci-me da palavra-passe',
                                    style: TextStyle(
                                      color: Palette.green7,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _handleLogin,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Palette.green7,
                                    elevation: 2,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: _isLoading
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    Colors.white),
                                          ),
                                        )
                                      : const Text(
                                          'Entrar',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                      child:
                                          Divider(color: Colors.grey[300])),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16),
                                    child: Text(
                                      'ou',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                      child:
                                          Divider(color: Colors.grey[300])),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: Colors.grey[300]!),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: _isGoogleLoading
                                      ? null
                                      : _handleGoogleSignIn,
                                  icon: _isGoogleLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    Palette.green7),
                                          ),
                                        )
                                      : Image.asset(
                                          'assets/images/google_logo.png',
                                          height: 24,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            return const Icon(
                                              Icons.login,
                                              color: Palette.green7,
                                              size: 24,
                                            );
                                          },
                                        ),
                                  label: Text(
                                    'Continuar com Google',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Novo aqui? ',
                                    style: TextStyle(
                                      color: Colors.grey[800],
                                      fontSize: 14,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const RegisterPage()),
                                      );
                                    },
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 0),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Junta-te a nós!',
                                      style: TextStyle(
                                        color: Palette.green7,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              // Divider para Instituições
                              Row(
                                children: [
                                  Expanded(child: Divider(color: Colors.grey[300])),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: Text(
                                      'É uma instituição?',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  Expanded(child: Divider(color: Colors.grey[300])),
                                ],
                              ),
                              const SizedBox(height: 10),
                              // Botão Entrar como Instituição
                              SizedBox(
                                width: double.infinity,
                                height: 46,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.pushNamed(context, '/institution-login');
                                  },
                                  icon: const Icon(Icons.business, size: 20),
                                  label: const Text(
                                    'Entrar como Instituição',
                                    style: TextStyle(fontSize: 15),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Palette.green7,
                                    side: const BorderSide(color: Palette.green7),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildPhotoCarousel() {
    final leftPhotos = [
      'assets/images/volunteer1.jpg',
      'assets/images/volunteer3.jpg',
      'assets/images/volunteer5.jpg',
      'assets/images/volunteer7.jpg',
      'assets/images/volunteer9.jpg',
      'assets/images/volunteer11.jpg',
    ];

    final rightPhotos = [
      'assets/images/volunteer2.jpg',
      'assets/images/volunteer4.jpg',
      'assets/images/volunteer6.jpg',
      'assets/images/volunteer8.jpg',
      'assets/images/volunteer10.jpg',
      'assets/images/volunteer12.jpg',
    ];

    return Stack(
      children: [
        Positioned(
          left: 5,
          top: 0,
          bottom: 0,
          child: SizedBox(
            width: 140,
            child: AnimatedBuilder(
              animation: _leftScrollController,
              builder: (context, child) {
                return _buildScrollingColumn(
                  photos: leftPhotos,
                  controller: _leftScrollController,
                  scrollUp: true,
                );
              },
            ),
          ),
        ),
        Positioned(
          right: 5,
          top: 0,
          bottom: 0,
          child: SizedBox(
            width: 140,
            child: AnimatedBuilder(
              animation: _rightScrollController,
              builder: (context, child) {
                return _buildScrollingColumn(
                  photos: rightPhotos,
                  controller: _rightScrollController,
                  scrollUp: false,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScrollingColumn({
    required List<String> photos,
    required AnimationController controller,
    required bool scrollUp,
  }) {
    const photoHeight = 180.0;
    const spacing = 20.0;
    const totalItemHeight = photoHeight + spacing;

    final totalHeight = photos.length * totalItemHeight;

    final offset = scrollUp
        ? -controller.value * totalHeight
        : controller.value * totalHeight;

    return ClipRect(
      child: OverflowBox(
        maxHeight: double.infinity,
        child: Transform.translate(
          offset: Offset(0, offset),
          child: Column(
            children: [
              ...photos.map((photo) => _buildPhotoItem(photo)),
              ...photos.map((photo) => _buildPhotoItem(photo)),
              ...photos.map((photo) => _buildPhotoItem(photo)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoItem(String assetPath) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Opacity(
        opacity: 0.5,
        child: Container(
          width: 140,
          height: 180,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 12,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              assetPath,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Palette.green3,
                  child: const Icon(Icons.image, color: Colors.white, size: 40),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}