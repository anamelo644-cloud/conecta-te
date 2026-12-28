// lib/pages/institution/institution_shell.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/institution_provider.dart';
import '../../main.dart';
import '../../widgets/support_button.dart';
import 'institution_dashboard_page.dart';
import 'institution_criar_page.dart';
import 'institution_conteudos_page.dart';
import 'institution_perfil_page.dart';
import 'institution_guia_page.dart';
import 'institution_participacoes_page.dart';

class InstitutionShell extends StatefulWidget {
  final bool openGuia;

  InstitutionShell({Key? key, this.openGuia = false}) : super(key: key ?? shellKey);

  /// Chave global para permitir navegação entre tabs a partir de páginas filhas
  static final GlobalKey<_InstitutionShellState> shellKey = GlobalKey<_InstitutionShellState>();

  /// Método estático para mudar de tab a partir de qualquer lugar
  static void switchToTab(int index) {
    shellKey.currentState?._switchTab(index);
  }

  @override
  State<InstitutionShell> createState() => _InstitutionShellState();
}

class _InstitutionShellState extends State<InstitutionShell> with WidgetsBindingObserver {
  int _currentIndex = 0;
  DateTime? _lastBackPress;

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  final List<Widget> _pages = const [
    InstitutionDashboardPage(),
    InstitutionCriarPage(),
    InstitutionConteudosPage(),
    InstitutionParticipacoesPage(),
    InstitutionPerfilPage(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<InstitutionProvider>(context, listen: false).loadConteudos();
      // Abrir guia completo se veio do onboarding
      if (widget.openGuia) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const InstitutionGuiaPage()),
        );
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Recarregar conteúdos quando a app volta ao foreground
      Provider.of<InstitutionProvider>(context, listen: false).loadConteudos();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastBackPress != null &&
            now.difference(_lastBackPress!) < const Duration(seconds: 2)) {
          SystemNavigator.pop();
        } else {
          _lastBackPress = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pressione novamente para sair'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      },
      child: Theme(
        data: Theme.of(context).copyWith(
          scaffoldBackgroundColor: isDark
              ? Theme.of(context).scaffoldBackgroundColor
              : const Color(0xFFF0F0F0),
        ),
        child: Scaffold(
          body: Stack(
            children: [
              IndexedStack(
                index: _currentIndex,
                children: _pages,
              ),
              if (_currentIndex != 4) const SupportButton(),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) =>
                  setState(() => _currentIndex = index),
              backgroundColor: isDark
                  ? Palette.darkBackground
                  : Theme.of(context).scaffoldBackgroundColor,
              indicatorColor: Palette.green7.withOpacity(0.15),
              surfaceTintColor: Colors.transparent,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              animationDuration: const Duration(milliseconds: 300),
              height: 65,
              destinations: [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined,
                      color: isDark ? Palette.darkTextMuted : Colors.grey[600]),
                  selectedIcon: const Icon(Icons.dashboard, color: Palette.green7),
                  label: 'Início',
                ),
                NavigationDestination(
                  icon: Icon(Icons.add_circle_outline,
                      color: isDark ? Palette.darkTextMuted : Colors.grey[600]),
                  selectedIcon: const Icon(Icons.add_circle, color: Palette.green7),
                  label: 'Criar',
                ),
                NavigationDestination(
                  icon: Icon(Icons.list_alt_outlined,
                      color: isDark ? Palette.darkTextMuted : Colors.grey[600]),
                  selectedIcon: const Icon(Icons.list_alt, color: Palette.green7),
                  label: 'Conteúdos',
                ),
                NavigationDestination(
                  icon: Icon(Icons.assignment_outlined,
                      color: isDark ? Palette.darkTextMuted : Colors.grey[600]),
                  selectedIcon: const Icon(Icons.assignment, color: Palette.green7),
                  label: 'Partic.',
                ),
                NavigationDestination(
                  icon: Icon(Icons.business_outlined,
                      color: isDark ? Palette.darkTextMuted : Colors.grey[600]),
                  selectedIcon: const Icon(Icons.business, color: Palette.green7),
                  label: 'Perfil',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
