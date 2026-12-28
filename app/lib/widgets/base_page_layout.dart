import 'package:flutter/material.dart';
import 'support_button.dart';

/// Layout base para páginas com botão de suporte
class BasePageLayout extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final bool showSupportButton;

  const BasePageLayout({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.showSupportButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: Stack(
        children: [
          body,
          if (showSupportButton) const SupportButton(),
        ],
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}

/// Variante simplificada (só com body)
class SimplePageWithSupport extends StatelessWidget {
  final String title;
  final Widget body;
  final Color? appBarColor;

  const SimplePageWithSupport({
    super.key,
    required this.title,
    required this.body,
    this.appBarColor,
  });

  @override
  Widget build(BuildContext context) {
    return BasePageLayout(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: appBarColor ?? const Color(0xFF6CB245),
      ),
      body: body,
    );
  }
}
