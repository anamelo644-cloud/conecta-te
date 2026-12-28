// lib/pages/institution/institution_onboarding_page.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../main.dart';
import 'institution_shell.dart';

class InstitutionOnboardingPage extends StatefulWidget {
  final bool fromProfile;

  const InstitutionOnboardingPage({super.key, this.fromProfile = false});

  @override
  State<InstitutionOnboardingPage> createState() =>
      _InstitutionOnboardingPageState();
}

class _InstitutionOnboardingPageState extends State<InstitutionOnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final List<_OnboardingStep> _steps = [
    _OnboardingStep(
      title: 'Bem-vindo ao',
      titleHighlight: 'Conecta-te para Instituições',
      description:
          'A sua instituição pode publicar conteúdos na app e conectar-se '
          'com a comunidade da zona metropolitana do Porto.',
      icon: Icons.business,
      color: Palette.green7,
    ),
    _OnboardingStep(
      title: 'Publique',
      titleHighlight: '4 tipos de conteúdo',
      description:
          'Voluntariados para voluntários e para quem necessita de ajuda, Eventos para divulgar atividades, '
          'Projetos Sociais para programas contínuos e Donativos para locais de recolha.',
      icon: Icons.dashboard,
      color: Palette.green7,
      details: [
        _DetailItem(Icons.volunteer_activism, 'Voluntariados', Palette.green7),
        _DetailItem(Icons.event, 'Eventos', Palette.green7),
        _DetailItem(Icons.assignment, 'Projetos Sociais', Palette.green7),
        _DetailItem(Icons.card_giftcard, 'Donativos', Palette.green7),
      ],
    ),
    _OnboardingStep(
      title: 'Conheça os',
      titleHighlight: '3 tipos de utilizadores',
      description:
          'Os utilizadores da app dividem-se em Ajudantes (querem ajudar), '
          'Beneficiários (precisam de ajuda) e Híbridos (ambos). '
          'Ao criar voluntariados e projetos, escolha a quem se destina com o campo "Destinado a".',
      icon: Icons.people_alt,
      color: Palette.green7,
      details: [
        _DetailItem(Icons.handshake, 'Ajudantes', Palette.green7),
        _DetailItem(Icons.favorite, 'Beneficiários', Palette.green7),
        _DetailItem(Icons.swap_horiz, 'Híbridos', Palette.green7),
      ],
    ),
    _OnboardingStep(
      title: 'Todos os conteúdos passam por',
      titleHighlight: 'aprovação',
      description:
          'Após publicar, o administrador revê o conteúdo antes de ficar visível. '
          'Acompanhe o estado na tab "Meus": Pendente, Aprovado ou Rejeitado.',
      icon: Icons.verified,
      color: Palette.green7,
      details: [
        _DetailItem(Icons.hourglass_top, 'Pendente', Colors.orange),
        _DetailItem(Icons.check_circle, 'Aprovado', Colors.green),
        _DetailItem(Icons.cancel, 'Rejeitado', Colors.red),
      ],
    ),
    _OnboardingStep(
      title: 'Gira as',
      titleHighlight: 'participações dos utilizadores',
      description:
          'Quando um utilizador submete uma participação num dos seus conteúdos publicados, '
          'recebe uma notificação. No separador "Partic." pode aprovar ou rejeitar cada submissão. '
          'Ao aprovar, os pontos são atribuídos automaticamente.',
      icon: Icons.assignment_turned_in,
      color: Palette.green7,
      details: [
        _DetailItem(Icons.notifications_active, 'Notificação imediata', Palette.green7),
        _DetailItem(Icons.check_circle_outline, 'Aprovar com 1 toque', Colors.green),
        _DetailItem(Icons.cancel_outlined, 'Rejeitar com motivo', Colors.red),
      ],
    ),
    _OnboardingStep(
      title: 'Pronto para',
      titleHighlight: 'começar',
      description:
          'Leia o guia completo para mais detalhes sobre cada tipo de conteúdo, '
          'dicas de visibilidade e como funcionam os diferentes tipos de utilizadores.',
      icon: Icons.rocket_launch,
      color: Palette.green7,
      isLastPage: true,
    ),
  ];

  void _nextPage() {
    if (_currentPage < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    if (widget.fromProfile) {
      if (mounted) Navigator.of(context).pop();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('institution_onboarding_completed', true);

    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => InstitutionShell()),
        (route) => false,
      );
    }
  }

  void _openGuiaCompleto() async {
    if (widget.fromProfile) {
      if (mounted) Navigator.of(context).pop();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('institution_onboarding_completed', true);

    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
            builder: (_) => InstitutionShell(openGuia: true)),
        (route) => false,
      );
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
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF5F5DC),
              Color(0xFFEDE8D0),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Indicadores no topo
              Padding(
                padding: const EdgeInsets.only(top: 20, right: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: List.generate(
                    _steps.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _currentPage == index
                            ? Palette.green7
                            : Colors.black26,
                      ),
                    ),
                  ),
                ),
              ),

              // Conteúdo
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemCount: _steps.length,
                  itemBuilder: (context, index) {
                    return _buildPage(_steps[index]);
                  },
                ),
              ),

              // Botões
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Skip
                    _currentPage < _steps.length - 1
                        ? TextButton(
                            onPressed: _finishOnboarding,
                            child: Text(
                              'Saltar',
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 16,
                              ),
                            ),
                          )
                        : const SizedBox(width: 80),

                    // Próximo / Começar
                    ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _currentPage == _steps.length - 1
                            ? Palette.green7
                            : Colors.white,
                        foregroundColor: _currentPage == _steps.length - 1
                            ? Colors.white
                            : Colors.black54,
                        elevation: _currentPage == _steps.length - 1 ? 2 : 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text(
                        _currentPage == _steps.length - 1
                            ? 'Começar'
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

  Widget _buildPage(_OnboardingStep step) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Título
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
                height: 1.3,
              ),
              children: [
                TextSpan(text: '${step.title} '),
                TextSpan(
                  text: step.titleHighlight,
                  style: TextStyle(
                    color: step.color,
                    decoration: TextDecoration.underline,
                    decorationColor: step.color.withOpacity(0.5),
                    decorationThickness: 2,
                  ),
                ),
                const TextSpan(text: '.'),
              ],
            ),
          ),
          const SizedBox(height: 36),

          // Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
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
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        step.color,
                        step.color.withOpacity(0.7),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Icon(
                    step.icon,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),

                // Descrição
                Text(
                  step.description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.black54,
                    height: 1.5,
                  ),
                ),

                // Detalhes (chips)
                if (step.details != null) ...[
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: step.details!.map((detail) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: detail.color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: detail.color.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(detail.icon, color: detail.color, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              detail.label,
                              style: TextStyle(
                                color: detail.color,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],

                // Botão "Saber mais" na última página
                if (step.isLastPage) ...[
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: _openGuiaCompleto,
                    icon: const Icon(Icons.menu_book),
                    label: const Text('Ler o guia completo'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Palette.green7,
                      side: const BorderSide(color: Palette.green7),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

}

class _OnboardingStep {
  final String title;
  final String titleHighlight;
  final String description;
  final IconData icon;
  final Color color;
  final List<_DetailItem>? details;
  final bool isLastPage;

  _OnboardingStep({
    required this.title,
    required this.titleHighlight,
    required this.description,
    required this.icon,
    required this.color,
    this.details,
    this.isLastPage = false,
  });
}

class _DetailItem {
  final IconData icon;
  final String label;
  final Color color;

  _DetailItem(this.icon, this.label, this.color);
}
