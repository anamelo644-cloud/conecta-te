// lib/pages/explorar_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/app_provider.dart';
import 'voluntariados_page.dart';
import 'projetos_page.dart';
import 'eventos_page.dart';
import 'donativo_page.dart';

enum ExplorarTab { voluntariado, projetos, eventos, donativos }

class ExplorarPage extends StatefulWidget {
  final ExplorarTab initialTab;
  const ExplorarPage({super.key, this.initialTab = ExplorarTab.voluntariado});

  @override
  State<ExplorarPage> createState() => _ExplorarPageState();
}

class _ExplorarPageState extends State<ExplorarPage>
    with SingleTickerProviderStateMixin {
  late ExplorarTab _selectedTab;

  static const _tabColors = {
    ExplorarTab.voluntariado: Palette.green7,
    ExplorarTab.projetos: Colors.orange,
    ExplorarTab.eventos: Colors.blue,
    ExplorarTab.donativos: Colors.red,
  };

  final _tabs = const [
    _TabInfo(ExplorarTab.voluntariado, 'Voluntariado', Icons.volunteer_activism),
    _TabInfo(ExplorarTab.projetos, 'Projetos', Icons.business_center),
    _TabInfo(ExplorarTab.eventos, 'Eventos', Icons.event),
    _TabInfo(ExplorarTab.donativos, 'Donativos', Icons.card_giftcard),
  ];

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<AppProvider>();
      p.loadVoluntariados();
      p.loadProjetos();
      p.loadEventos();
      p.loadDonativos();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // ── GREEN HEADER ─────────────────────────────────────────────────
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? Palette.darkAppBar : Palette.green7,
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Explorar',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Descobre oportunidades perto de ti',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── FILTER CHIPS ─────────────────────────────────────────────────
          Container(
            color: isDark ? Palette.darkSurface : Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: _tabs.map((tab) {
                  final isSelected = _selectedTab == tab.type;
                  final tabColor = _tabColors[tab.type]!;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = tab.type),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? tabColor
                              : tabColor.withOpacity(isDark ? 0.15 : 0.1),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: tabColor.withOpacity(0.35),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  )
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              tab.icon,
                              size: 16,
                              color: isSelected ? Colors.white : tabColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              tab.label,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isSelected ? Colors.white : tabColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // ── CONTENT ──────────────────────────────────────────────────────
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.04, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: _buildContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedTab) {
      case ExplorarTab.voluntariado:
        return const VoluntariadosPage(key: ValueKey('vol'), embedded: true);
      case ExplorarTab.projetos:
        return const ProjetosPage(key: ValueKey('proj'), embedded: true);
      case ExplorarTab.eventos:
        return const EventosPage(key: ValueKey('ev'), embedded: true);
      case ExplorarTab.donativos:
        return const DonativosPage(key: ValueKey('don'), embedded: true);
    }
  }
}

class _TabInfo {
  final ExplorarTab type;
  final String label;
  final IconData icon;
  const _TabInfo(this.type, this.label, this.icon);
}
