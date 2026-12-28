// lib/pages/register_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/app_provider.dart';
import '../providers/theme_provider.dart';
import '../main.dart';
import 'dart:io';
import '../services/foto_service.dart';
import 'main_shell.dart';
import 'package:flutter/gestures.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

import 'first_time_consent_screen.dart';
import 'email_verification_page.dart';
import '../services/auth_service.dart';
import '../services/email_verification_service.dart';

class RegisterPage extends StatefulWidget {
  final Map<String, dynamic>? googleData;

  const RegisterPage({super.key, this.googleData});

  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Keys para scroll automático aos campos com erro
  final _dataNascimentoKey = GlobalKey();
  final _generoKey = GlobalKey();
  final _termsKey = GlobalKey();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String _tipoSelecionado = 'ajudante';
  String? _generoSelecionado;
  DateTime? _dataNascimento;
  File? _fotoSelecionada;
  Uint8List? _fotoBytes;
  String? _fotoUrl;
  bool _termsAccepted = false;

  // Dados do Google (quando vem do Google Sign-In)
  bool get _isGoogleRegister => widget.googleData != null;
  String? get _googleEmail => widget.googleData?['email'];
  String? get _googleNome => widget.googleData?['nome'];

  static const String _termsUrl =
      'https://anamelo644-cloud.github.io/conectate-legal/';
  static const String _privacyUrl =
      'https://anamelo644-cloud.github.io/conectate-legal/politica_privacidade.html';

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    _fadeController.forward();

    // Preencher campos se for registro via Google
    if (_isGoogleRegister) {
      _nomeController.text = _googleNome ?? '';
      _emailController.text = _googleEmail ?? '';
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scrollController.dispose();
    _nomeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _scrollToKey(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        alignment: 0.3,
      );
    }
  }

  int _calcularIdade(DateTime dataNascimento) {
    final hoje = DateTime.now();
    int idade = hoje.year - dataNascimento.year;
    if (hoje.month < dataNascimento.month ||
        (hoje.month == dataNascimento.month && hoje.day < dataNascimento.day)) {
      idade--;
    }
    return idade;
  }

  bool get _temFoto => _fotoSelecionada != null || _fotoBytes != null;

  Future<void> _selecionarFotoDialog() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      backgroundColor: Colors.white,
      isScrollControlled: true,
      builder: (context) => Theme(
        data: ThemeData(
          brightness: Brightness.light,
          colorScheme: const ColorScheme.light(),
          useMaterial3: true,
        ),
        child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Escolher foto de perfil',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                if (!kIsWeb) ...[
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Palette.green1,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child:
                          const Icon(Icons.camera_alt, color: Palette.green7),
                    ),
                    title: const Text('Tirar foto'),
                    onTap: () async {
                      Navigator.pop(context);
                      try {
                        final foto = await FotoService.tirarFoto();
                        if (foto != null && mounted) {
                          setState(() {
                            _fotoSelecionada = foto;
                            _fotoBytes = null;
                          });
                        }
                      } catch (e) {
                        if (mounted) _showError('Erro ao tirar foto. Tente escolher da galeria.');
                      }
                    },
                  ),
                ],
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Palette.green1,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child:
                        const Icon(Icons.photo_library, color: Palette.green7),
                  ),
                  title: const Text('Escolher da galeria'),
                  onTap: () async {
                    Navigator.pop(context);

                    if (kIsWeb) {
                      try {
                        final ImagePicker picker = ImagePicker();
                        final XFile? image = await picker.pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 800,
                          maxHeight: 800,
                          imageQuality: 85,
                        );

                        if (image != null) {
                          final bytes = await image.readAsBytes();
                          setState(() {
                            _fotoBytes = bytes;
                            _fotoSelecionada = null;
                          });
                        }
                      } catch (e) {
                        _showError('Erro ao selecionar foto');
                      }
                    } else {
                      final foto = await FotoService.selecionarFoto();
                      if (foto != null) {
                        setState(() {
                          _fotoSelecionada = foto;
                          _fotoBytes = null;
                        });
                      }
                    }
                  },
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }

  Future<void> _selecionarData() async {
    final now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(now.year - 100, now.month, now.day),
      lastDate: DateTime(now.year - 16, now.month, now.day),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      helpText: 'Selecione a data de nascimento',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Palette.green7,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _dataNascimento) {
      setState(() {
        _dataNascimento = picked;
      });
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      _showError('Não foi possível abrir o link');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      // O Form já mostra os erros inline e faz scroll ao primeiro campo inválido
      return;
    }

    if (_dataNascimento == null) {
      _showError('Por favor, selecione a data de nascimento');
      _scrollToKey(_dataNascimentoKey);
      return;
    }

    if (_generoSelecionado == null) {
      _showError('Por favor, selecione o género');
      _scrollToKey(_generoKey);
      return;
    }

    if (!_termsAccepted) {
      _showError(
          'Deve aceitar os Termos e Condições e a Política de Privacidade');
      _scrollToKey(_termsKey);
      return;
    }

    final idade = _calcularIdade(_dataNascimento!);
    if (idade < 16) {
      _showError('Deves ter pelo menos 16 anos para criar uma conta');
      _scrollToKey(_dataNascimentoKey);
      return;
    }
    if (idade > 100) {
      _showError('Por favor, verifica a data de nascimento introduzida');
      _scrollToKey(_dataNascimentoKey);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final provider = Provider.of<AppProvider>(context, listen: false);

      bool success = false;

      if (_isGoogleRegister) {
        // ========== REGISTRO VIA GOOGLE ==========
        final authService = AuthService();
        final response = await authService.registerWithGoogle(
          nome: _nomeController.text.trim(),
          tipo: _tipoSelecionado,
          idade: idade,
          genero: _generoSelecionado,
        );

        if (response.success && response.data != null) {
          success = true;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('is_google_account', true);
          await provider.setUser(response.data!);
        } else {
          _showError(response.message);
        }
      } else {
        // ========== REGISTRO NORMAL ==========
        final email = _emailController.text.trim();
        final password = _passwordController.text;

        success = await provider.register(
          nome: _nomeController.text.trim(),
          idade: idade,
          genero: _generoSelecionado!,
          email: email,
          password: password,
          tipo: _tipoSelecionado,
          fotoPerfil: null,
          dataNascimento: _dataNascimento != null
              ? '${_dataNascimento!.year}-${_dataNascimento!.month.toString().padLeft(2, '0')}-${_dataNascimento!.day.toString().padLeft(2, '0')}'
              : null,
        );

        if (!success) {
          _showError(provider.errorMessage ?? 'Erro ao criar conta');
        }
      }

      if (!mounted) return;

      if (success) {

        // 📷 DEPOIS: Se temos foto E temos userId, fazer upload
        if (_fotoSelecionada != null && provider.currentUser != null) {
          _fotoUrl = await FotoService.uploadFoto(
            _fotoSelecionada!,
            userId: provider.currentUser!.id,
          );

          if (_fotoUrl != null) {
            final updatedUser = provider.currentUser!.copyWith(fotoPerfil: _fotoUrl);
            provider.updateCurrentUser(updatedUser);
          }
        }


        // 🆕 MARCAR EXPLICITAMENTE COMO PRIMEIRO LOGIN
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('is_first_login', true);

        if (!mounted) return;

        // 🎯 NAVEGAR DIRETAMENTE PARA FLUXO PÓS-LOGIN
        await _handlePostLoginFlow();
      }
    } catch (e) {
      if (mounted) {
        _showError('Erro inesperado: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handlePostLoginFlow() async {
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final provider = Provider.of<AppProvider>(context, listen: false);
    final userId = provider.currentUser?.id;
    final userEmail = provider.currentUser?.email ?? _emailController.text.trim();

    // Enviar email de verificação (apenas para registo normal, não Google)
    if (!_isGoogleRegister && userId != null) {
      await EmailVerificationService().sendVerificationEmail(userId);

      if (!mounted) return;

      final verified = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => EmailVerificationPage(
            userId: userId,
            email: userEmail,
          ),
        ),
      );

      if (!mounted) return;

      if (verified != true) {
        // Utilizador voltou sem verificar — apagar a conta criada
        await EmailVerificationService().cancelRegistration();
        provider.logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registo cancelado. Verifica o teu email para criar conta.'),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.of(context).pop();
        return;
      }
    }

    if (!mounted) return;

    // MOSTRAR TELA DE CONFIGURAÇÕES INICIAIS
    final preferences = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (ctx) => const FirstTimeConsentScreen(),
      ),
    );


    // Guardar preferências escolhidas
    if (preferences != null) {
      await prefs.setBool(
        'push_notifications',
        preferences['pushNotifications'] ?? true,
      );
      await prefs.setBool(
        'analytics_enabled',
        preferences['analytics'] ?? true,
      );
      await prefs.setBool(
        'email_promotions',
        preferences['emailPromotions'] ?? false,
      );
      await prefs.setBool(
        'location_permission',
        preferences['locationPermission'] ?? true,
      );
    }

    // ✅ MARCAR QUE ESTE UTILIZADOR JÁ COMPLETOU O CONSENTIMENTO
    if (userId != null) {
      final userConsentKey = 'consent_completed_$userId';
      await prefs.setBool(userConsentKey, true);
    }

    // Limpar flag global
    await prefs.setBool('is_first_login', false);

    // 🏠 NAVEGAR PARA APLICAÇÃO PRINCIPAL
    if (!mounted) return;

    context.read<ThemeProvider>().setTheme(ThemeMode.light);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainShell()),
      (route) => false, // Remove todas as rotas anteriores
    );

  }

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final idade =
        _dataNascimento != null ? _calcularIdade(_dataNascimento!) : null;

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
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Palette.green7,
              Palette.green5,
              Palette.green3,
              Colors.white,
            ],
            stops: const [0.0, 0.3, 0.6, 0.9],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(24),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Botão voltar
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          icon:
                              const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Logo / Foto de Perfil
                      Column(
                        children: [
                          GestureDetector(
                            onTap: _selecionarFotoDialog,
                            child: Stack(
                              children: [
                                Container(
                                  width: 90,
                                  height: 90,
                                  decoration: BoxDecoration(
                                    color: !_temFoto ? Colors.white : null,
                                    borderRadius: BorderRadius.circular(22),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: _temFoto
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(22),
                                          child: kIsWeb && _fotoBytes != null
                                              ? Image.memory(
                                                  _fotoBytes!,
                                                  width: 90,
                                                  height: 90,
                                                  fit: BoxFit.cover,
                                                  alignment: Alignment.topCenter,
                                                )
                                              : Image.file(
                                                  _fotoSelecionada!,
                                                  width: 90,
                                                  height: 90,
                                                  fit: BoxFit.cover,
                                                  alignment: Alignment.topCenter,
                                                ),
                                        )
                                      : const Icon(
                                          Icons.person_add,
                                          size: 45,
                                          color: Palette.green7,
                                        ),
                                ),
                                if (!_temFoto)
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Palette.green7,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                            color: Colors.white, width: 2),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            !_temFoto
                                ? 'Adicionar foto (opcional)'
                                : 'Toca para alterar',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              shadows: const [
                                Shadow(
                                  color: Colors.black26,
                                  offset: Offset(0, 1),
                                  blurRadius: 3,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // Título
                      const Text(
                        'Criar Conta',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.0,
                          shadows: [
                            Shadow(
                              color: Colors.black26,
                              offset: Offset(0, 2),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Subtítulo
                      const Text(
                        'Junta-te à comunidade Conecta-te',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.white,
                          fontStyle: FontStyle.italic,
                          shadows: [
                            Shadow(
                              color: Colors.black26,
                              offset: Offset(0, 1),
                              blurRadius: 3,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Card com formulário
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Campo Nome
                            TextFormField(
                              controller: _nomeController,
                              decoration: InputDecoration(
                                labelText: 'Nome completo',
                                hintText: 'O teu nome',
                                prefixIcon: Container(
                                  margin: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Palette.green1,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.person_outline,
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
                                  return 'Por favor, insira o nome';
                                }
                                if (value.length < 3) {
                                  return 'Nome muito curto';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            // Campo Data de Nascimento
                            InkWell(
                              key: _dataNascimentoKey,
                              onTap: _selecionarData,
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  hintText: 'Data de Nascimento',
                                  prefixIcon: Container(
                                    margin: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Palette.green1,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.calendar_today,
                                      color: Palette.green7,
                                      size: 20,
                                    ),
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: Palette.green1,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 16,
                                  ),
                                ),
                                child: Text(
                                  _dataNascimento != null
                                      ? '${_dataNascimento!.day.toString().padLeft(2, '0')}/${_dataNascimento!.month.toString().padLeft(2, '0')}/${_dataNascimento!.year}'
                                      : 'Data de Nascimento',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: _dataNascimento != null
                                        ? Colors.black87
                                        : Colors.black54,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Campo Género
                            DropdownButtonFormField<String>(
                              key: _generoKey,
                              value: _generoSelecionado,
                              decoration: InputDecoration(
                                hintText: 'Género',
                                prefixIcon: Container(
                                  margin: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Palette.green1,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.wc,
                                    color: Palette.green7,
                                    size: 20,
                                  ),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: Palette.green1,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 16,
                                ),
                                hintStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.black54,
                                ),
                              ),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: Colors.black87,
                              ),
                              hint: const Text('Género'),
                              items: const [
                                DropdownMenuItem(
                                    value: 'feminino', child: Text('Feminino')),
                                DropdownMenuItem(
                                    value: 'masculino',
                                    child: Text('Masculino')),
                                DropdownMenuItem(
                                    value: 'outro', child: Text('Outro')),
                                DropdownMenuItem(
                                  value: 'prefiro_nao_dizer',
                                  child: Text('Prefiro não dizer'),
                                ),
                              ],
                              onChanged: (value) {
                                setState(() => _generoSelecionado = value);
                              },
                              validator: (value) {
                                if (value == null) {
                                  return 'Por favor, selecione o género';
                                }
                                return null;
                              },
                            ),

                            const SizedBox(height: 16),

                            // Indicador de registro via Google
                            if (_isGoogleRegister) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.blue.shade200,
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      'assets/images/google_logo.png',
                                      height: 20,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Icon(Icons.login, color: Colors.blue.shade700, size: 20);
                                      },
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'A registar com conta Google',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.blue.shade700,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Campo Email
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              readOnly: _isGoogleRegister,
                              enabled: !_isGoogleRegister,
                              decoration: InputDecoration(
                                labelText: 'Email',
                                hintText: 'seu@email.com',
                                prefixIcon: Container(
                                  margin: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Palette.green1,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.email_outlined,
                                      color: Palette.green7),
                                ),
                                suffixIcon: _isGoogleRegister
                                    ? const Icon(Icons.lock, color: Colors.grey, size: 20)
                                    : null,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: _isGoogleRegister ? Theme.of(context).colorScheme.surfaceContainerHighest : Palette.green1,
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Por favor, insira o email';
                                }
                                if (!value.contains('@') ||
                                    !value.contains('.')) {
                                  return 'Email inválido';
                                }
                                return null;
                              },
                            ),

                            // Campos de Password (apenas se NAO for Google)
                            if (!_isGoogleRegister) ...[
                              const SizedBox(height: 16),

                              // Campo Password
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  hintText: 'Mínimo 6 caracteres',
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
                                      setState(() =>
                                          _obscurePassword = !_obscurePassword);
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
                                    return 'Por favor, insira a palavra-passe';
                                  }
                                  if (value.length < 6) {
                                    return 'Password deve ter no mínimo 6 caracteres';
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 16),

                              // Campo Confirmar Password
                              TextFormField(
                                controller: _confirmPasswordController,
                                obscureText: _obscureConfirmPassword,
                                decoration: InputDecoration(
                                  labelText: 'Confirmar Password',
                                  hintText: 'Digite novamente',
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
                                      _obscureConfirmPassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: Palette.green7,
                                    ),
                                    onPressed: () {
                                      setState(() => _obscureConfirmPassword =
                                          !_obscureConfirmPassword);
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
                                    return 'Por favor, confirme a palavra-passe';
                                  }
                                  if (value != _passwordController.text) {
                                    return 'As palavras-passe n\u00e3o coincidem';
                                  }
                                  return null;
                                },
                              ),
                            ],

                            const SizedBox(height: 24),

                            // Título Tipo de Conta
                            Text(
                              'Tipo de Conta',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Palette.green7,
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Opções de tipo de conta
                            _buildTipoCard(
                              tipo: 'ajudante',
                              titulo: 'Ajudante',
                              descricao: 'Participa como voluntário para ajudar outros',
                              icone: Icons.diversity_3,
                            ),

                            const SizedBox(height: 8),

                            _buildTipoCard(
                              tipo: 'beneficiario',
                              titulo: 'Beneficiário',
                              descricao: 'Participa para receber apoio quando precisa',
                              icone: Icons.favorite,
                            ),

                            const SizedBox(height: 8),

                            _buildTipoCard(
                              tipo: 'hibrido',
                              titulo: 'Híbrido',
                              descricao: 'Ajuda e recebe apoio',
                              icone: Icons.swap_horiz,
                            ),

                            const SizedBox(height: 24),

                            // Checkbox Termos
                            Container(
                              key: _termsKey,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Palette.green1,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _termsAccepted
                                      ? Palette.green7
                                      : Colors.grey.shade300,
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: _termsAccepted,
                                    onChanged: (value) {
                                      setState(() =>
                                          _termsAccepted = value ?? false);
                                    },
                                    activeColor: Palette.green7,
                                  ),
                                  Expanded(
                                    child: RichText(
                                      text: TextSpan(
                                        style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.black87),
                                        children: [
                                          const TextSpan(
                                              text: 'Li e aceito os '),
                                          TextSpan(
                                            text: '[Termos e Condições]',
                                            style: const TextStyle(
                                              color: Palette.green7,
                                              fontWeight: FontWeight.bold,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap =
                                                  () => _openUrl(_termsUrl),
                                          ),
                                          const TextSpan(text: ' e '),
                                          TextSpan(
                                            text: '[Política de Privacidade]',
                                            style: const TextStyle(
                                              color: Palette.green7,
                                              fontWeight: FontWeight.bold,
                                              decoration:
                                                  TextDecoration.underline,
                                            ),
                                            recognizer: TapGestureRecognizer()
                                              ..onTap =
                                                  () => _openUrl(_privacyUrl),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            if (!_termsAccepted) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.orange.shade200,
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline,
                                      color: Colors.orange.shade700,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Deve aceitar os termos para se registar',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.orange.shade700,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 24),

                            // Botão Criar Conta
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _termsAccepted
                                      ? Palette.green7
                                      : Colors.grey.shade400,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: (_termsAccepted && !_isLoading)
                                    ? _handleRegister
                                    : null,
                                child: _isLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white)
                                    : const Text(
                                        'Criar Conta',
                                        style: TextStyle(
                                            fontSize: 16, color: Colors.white),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Link para login
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Já tem conta? ',
                              style: TextStyle(
                                  color: Colors.black87, fontSize: 15),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: const Size(0, 0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Faça login',
                                style: TextStyle(
                                  color: Palette.green7,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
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
      ),
      ),
    );
  }

  Widget _buildTipoCard({
    required String tipo,
    required String titulo,
    required String descricao,
    required IconData icone,
  }) {
    final isSelected = _tipoSelecionado == tipo;

    return InkWell(
      onTap: () => setState(() => _tipoSelecionado = tipo),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Palette.green1 : const Color(0xFFEEEEEE),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Palette.green7 : const Color(0xFFEEEEEE),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? Palette.green7 : Colors.grey[400],
                shape: BoxShape.circle,
              ),
              child: Icon(
                icone,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Palette.green7 : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    descricao,
                    style: TextStyle(
                      fontSize: 13,
                      color: isSelected
                          ? Colors.black87
                          : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Palette.green7,
                size: 28,
              ),
          ],
        ),
      ),
    );
  }
}
