// lib/pages/onboarding_page.dart
// Página de introdução à app antes do login

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';
import '../services/notification_service.dart';
import 'login_page.dart';

class OnboardingPage extends StatefulWidget {
  final bool fromProfile;

  const OnboardingPage({super.key, this.fromProfile = false});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _notificationGranted = false;
  bool _notificationRequested = false;
  // ignore: unused_field, prefer_final_fields
  bool _locationGranted = false;
  // ignore: unused_field, prefer_final_fields
  bool _locationRequested = false;

  final List<OnboardingItem> _pages = [
    OnboardingItem(
      title: 'Bem-vindo ao',
      titleHighlight: 'Conecta-te',
      description: 'A plataforma que te conecta a oportunidades de voluntariado, projetos sociais e muito mais na área metropolitana do Porto.',
      icon: Icons.volunteer_activism,
    ),
    OnboardingItem(
      title: 'Descobre novos locais como',
      titleHighlight: 'voluntariados e projetos sociais',
      description: 'Descobre atividades que fazem a diferença. Ajuda quem precisa e podes também ser ajudado.',
      icon: Icons.people_outline,
    ),
    OnboardingItem(
      title: 'Submete',
      titleHighlight: 'participações',
      description: 'Após participares, submete a tua participação com foto de comprovativo para validação do administrador.',
      icon: Icons.camera_alt_outlined,
    ),
    OnboardingItem(
      title: 'Ganha',
      titleHighlight: 'pontos e recompensas',
      description: 'Cada participação aprovada dá-te pontos que podes trocar por recompensas exclusivas na loja.',
      icon: Icons.card_giftcard_outlined,
    ),
    OnboardingItem(
      title: 'Sugere',
      titleHighlight: 'novos locais',
      description: 'Conheces uma associação ou organização que ainda não está na app? No teu Perfil encontras o botão "Sugerir Local" para a partilhares connosco e ajudares a comunidade a crescer!',
      icon: Icons.lightbulb,
    ),
    OnboardingItem(
      title: 'Guarda os teus',
      titleHighlight: 'Favoritos',
      description: 'Podes guardar qualquer conteúdo como favorito tocando no ícone de marcador. Se tiveres conta de Beneficiário, encontras os Favoritos na barra inferior. Se fores Ajudante ou Híbrido, acedes em Perfil → Os Meus Favoritos.',
      icon: Icons.bookmark_outlined,
    ),
    OnboardingItem(
      title: 'És uma',
      titleHighlight: 'instituição',
      description: 'Instituições e associações podem criar conta para publicar locais de voluntariado, eventos, projetos sociais e donativos. Juntos chegamos a mais pessoas!',
      icon: Icons.business_outlined,
    ),
    // Página de localização
    OnboardingItem(
      title: 'Ativa a',
      titleHighlight: 'localização',
      description: 'Permitir o acesso à localização ajuda-nos a mostrar os voluntariados, eventos, projetos e donativos mais perto de ti.',
      icon: Icons.location_on_outlined,
      isLocationPage: true,
    ),
    // Página de notificações
    OnboardingItem(
      title: 'Ativa as',
      titleHighlight: 'notificações',
      description: 'Recebe alertas sobre novos locais, informações, e o estado das tuas participações. Assim nunca perdes nada!',
      icon: Icons.notifications_active_outlined,
      isNotificationPage: true,
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _finishOnboarding() async {
    // Se veio do perfil, apenas voltar
    if (widget.fromProfile) {
      if (mounted) {
        Navigator.of(context).pop();
      }
      return;
    }

    // Caso contrário, marcar onboarding como concluído e ir para login
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  Future<void> _requestLocationPermission() async {
    setState(() => _locationRequested = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) setState(() => _locationGranted = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (mounted) {
        setState(() {
          _locationGranted = permission == LocationPermission.always ||
              permission == LocationPermission.whileInUse;
        });
      }
    } catch (e) {
      print('📍 Erro ao pedir permissão de localização: $e');
      if (mounted) setState(() => _locationGranted = false);
    }
  }

  Future<void> _requestNotificationPermission() async {
    setState(() => _notificationRequested = true);

    final granted = await NotificationService().requestPermissions();

    if (mounted) {
      setState(() => _notificationGranted = granted);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: Theme.of(context).brightness == Brightness.dark
                ? [
                    Theme.of(context).scaffoldBackgroundColor,
                    Theme.of(context).scaffoldBackgroundColor,
                  ]
                : [
                    const Color(0xFFF5F5DC),
                    const Color(0xFFEDE8D0),
                  ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Indicadores de página (pontos) no topo direito
              Padding(
                padding: const EdgeInsets.only(top: 20, right: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: List.generate(
                    _pages.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentPage == index
                            ? Palette.green7
                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.4),
                      ),
                    ),
                  ),
                ),
              ),

              // Conteúdo das páginas
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final item = _pages[index];
                    if (item.isLocationPage) {
                      return _buildLocationPage(item);
                    }
                    if (item.isNotificationPage) {
                      return _buildNotificationPage(item);
                    }
                    return _buildPage(item);
                  },
                ),
              ),

              // Botões na parte inferior
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Botão Skip (só aparece se não for a última página)
                    _currentPage < _pages.length - 1
                        ? TextButton(
                            onPressed: _finishOnboarding,
                            child: Text(
                              'Saltar',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                fontSize: 16,
                              ),
                            ),
                          )
                        : const SizedBox(width: 80),

                    // Botão Próximo / Começar
                    ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _currentPage == _pages.length - 1
                            ? Palette.green7
                            : (Theme.of(context).brightness == Brightness.dark ? Palette.darkSurface : Colors.white),
                        foregroundColor: _currentPage == _pages.length - 1
                            ? Colors.white
                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                        elevation: _currentPage == _pages.length - 1 ? 2 : 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text(
                        _currentPage == _pages.length - 1
                            ? (widget.fromProfile ? 'Concluir' : 'Começar')
                            : 'Próximo',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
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
    );
  }

  Widget _buildPage(OnboardingItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Título com destaque
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
                height: 1.3,
              ),
              children: [
                TextSpan(text: '${item.title} '),
                TextSpan(
                  text: item.titleHighlight,
                  style: TextStyle(
                    color: Palette.green7,
                    decoration: TextDecoration.underline,
                    decorationColor: Palette.green7.withOpacity(0.5),
                    decorationThickness: 2,
                  ),
                ),
                const TextSpan(text: '.'),
              ],
            ),
          ),
          const SizedBox(height: 50),

          // Card com ícone
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: isDark ? Palette.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                // Ícone grande dentro de círculo colorido
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Palette.green7,
                        Palette.green5,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Icon(
                    item.icon,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 30),

                // Descrição
                Text(
                  item.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Página especial para ativar localização
  Widget _buildLocationPage(OnboardingItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Título com destaque
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
                height: 1.3,
              ),
              children: [
                TextSpan(text: '${item.title} '),
                TextSpan(
                  text: item.titleHighlight,
                  style: TextStyle(
                    color: Palette.green7,
                    decoration: TextDecoration.underline,
                    decorationColor: Palette.green7.withOpacity(0.5),
                    decorationThickness: 2,
                  ),
                ),
                const TextSpan(text: '.'),
              ],
            ),
          ),
          const SizedBox(height: 50),

          // Card com ícone e botão
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? Palette.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                // Ícone
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Palette.green7, Palette.green5],
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Icon(
                    _locationGranted
                        ? Icons.location_on
                        : Icons.location_on_outlined,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),

                // Descrição
                Text(
                  item.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),

                // Botão de ativar localização ou estado
                if (_locationRequested && _locationGranted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    decoration: BoxDecoration(
                      color: Palette.green1,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Palette.green7.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, color: Palette.green7, size: 22),
                        const SizedBox(width: 10),
                        Text(
                          'Localização ativada',
                          style: TextStyle(
                            color: Palette.green8,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (_locationRequested && !_locationGranted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.info_outline, color: Colors.orange.shade700, size: 22),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Podes ativar mais tarde nas definições',
                            style: TextStyle(
                              color: Colors.orange.shade700,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _requestLocationPermission,
                      icon: const Icon(Icons.location_on, color: Colors.white),
                      label: const Text(
                        'Ativar Localização',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Palette.green7,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 2,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Página especial para ativar notificações
  Widget _buildNotificationPage(OnboardingItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Título com destaque
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
                height: 1.3,
              ),
              children: [
                TextSpan(text: '${item.title} '),
                TextSpan(
                  text: item.titleHighlight,
                  style: TextStyle(
                    color: Palette.green7,
                    decoration: TextDecoration.underline,
                    decorationColor: Palette.green7.withOpacity(0.5),
                    decorationThickness: 2,
                  ),
                ),
                const TextSpan(text: '.'),
              ],
            ),
          ),
          const SizedBox(height: 50),

          // Card com ícone e botão
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? Palette.darkSurface : Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                // Ícone
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: _notificationGranted
                          ? [Palette.green7, Palette.green5]
                          : [Palette.green7, Palette.green5],
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Icon(
                    _notificationGranted
                        ? Icons.notifications_active
                        : Icons.notifications_outlined,
                    size: 60,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),

                // Descrição
                Text(
                  item.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),

                // Botão de ativar notificações ou estado
                if (_notificationRequested && _notificationGranted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    decoration: BoxDecoration(
                      color: Palette.green1,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Palette.green7.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle, color: Palette.green7, size: 22),
                        const SizedBox(width: 10),
                        Text(
                          'Notificações ativadas',
                          style: TextStyle(
                            color: Palette.green8,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                else if (_notificationRequested && !_notificationGranted)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.info_outline, color: Colors.orange.shade700, size: 22),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Podes ativar mais tarde nas definições',
                            style: TextStyle(
                              color: Colors.orange.shade700,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _requestNotificationPermission,
                      icon: const Icon(Icons.notifications_active, color: Colors.white),
                      label: const Text(
                        'Ativar Notificações',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Palette.green7,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 2,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingItem {
  final String title;
  final String titleHighlight;
  final String description;
  final IconData icon;
  final bool isNotificationPage;
  final bool isLocationPage;

  OnboardingItem({
    required this.title,
    required this.titleHighlight,
    required this.description,
    required this.icon,
    this.isNotificationPage = false,
    this.isLocationPage = false,
  });
}
