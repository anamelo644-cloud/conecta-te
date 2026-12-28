// lib/pages/main_shell.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/app_provider.dart';
import '../widgets/support_button.dart';
import 'homepage.dart';
import 'explorar_page.dart';
import 'participacoes_page.dart';
import 'favoritos_page.dart';
import 'profilepage.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  DateTime? _lastBackPress;

  String _getUserTipo(BuildContext context) {
    return Provider.of<AppProvider>(context, listen: false).currentUser?.tipo ?? 'hibrido';
  }

  Widget _getTab3(String tipo) {
    if (tipo == 'beneficiario') return const FavoritosPage();
    return const ParticipacoesPage();
  }

  Widget _getCurrentPage(String tipo) {
    switch (_currentIndex) {
      case 0:
        return HomePage(onSwitchTab: (i) => setState(() => _currentIndex = i));
      case 1:
        return const ExplorarPage();
      case 2:
        return _getTab3(tipo);
      case 3:
        return const ProfilePage();
      default:
        return const HomePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tipo = _getUserTipo(context);
    final isBeneficiario = tipo == 'beneficiario';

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
      child: Scaffold(
        body: Stack(
          children: [
            _getCurrentPage(tipo),
            if (_currentIndex != 3) const SupportButton(),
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
                icon: Icon(Icons.map_outlined,
                    color: isDark ? Palette.darkTextMuted : Colors.grey[600]),
                selectedIcon: const Icon(Icons.map, color: Palette.green7),
                label: 'Início',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined,
                    color: isDark ? Palette.darkTextMuted : Colors.grey[600]),
                selectedIcon: const Icon(Icons.explore, color: Palette.green7),
                label: 'Explorar',
              ),
              NavigationDestination(
                icon: Icon(
                  isBeneficiario ? Icons.bookmark_outline : Icons.checklist_outlined,
                  color: isDark ? Palette.darkTextMuted : Colors.grey[600],
                ),
                selectedIcon: Icon(
                  isBeneficiario ? Icons.bookmark : Icons.checklist,
                  color: Palette.green7,
                ),
                label: isBeneficiario ? 'Favoritos' : 'Participações',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline,
                    color: isDark ? Palette.darkTextMuted : Colors.grey[600]),
                selectedIcon: const Icon(Icons.person, color: Palette.green7),
                label: 'Perfil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
