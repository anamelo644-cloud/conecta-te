// lib/pages/donativo_detalhes_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/donativo.dart';
import '../main.dart';
import '../utils/color_generator.dart';

class DonativoDetalhesPage extends StatelessWidget {
  final Donativo donativo;

  const DonativoDetalhesPage({Key? key, required this.donativo})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Donativo'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho com imagem (igual ao projeto)
            _buildHeader(context),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título
                  Text(
                    donativo.nome,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Organização
                  if (donativo.organizacao.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(Icons.business,
                            size: 18, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            donativo.organizacao,
                            style: TextStyle(
                              fontSize: 16,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Info Cards (apenas Local e Tipo/Categoria)
                  _buildInfoCards(context),

                  const SizedBox(height: 24),

                  // Descrição
                  if (donativo.descricao.isNotEmpty) ...[
                    const Text(
                      'Sobre este ponto de doação',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        donativo.descricao,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.6,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Itens Precisos
                  if (donativo.itensPrecisos.isNotEmpty) ...[
                    _buildSection(
                      'Itens que precisamos',
                      donativo.itensPrecisos,
                      Icons.inventory_2_outlined,
                      context,
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Como Doar
                  if (donativo.comoDoar.isNotEmpty) ...[
                    _buildSection(
                      'Como fazer o seu donativo',
                      donativo.comoDoar,
                      Icons.handshake_outlined,
                      context,
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Horário de Recepção
                  if (donativo.horarioRecepcao.isNotEmpty) ...[
                    _buildSection(
                      'Horário de receção',
                      donativo.horarioRecepcao,
                      Icons.schedule,
                      context,
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Contacto
                  if (donativo.contactoEmail.isNotEmpty ||
                      (donativo.contactoTelefone != null &&
                          donativo.contactoTelefone!.isNotEmpty)) ...[
                    _buildContactCard(context),
                    const SizedBox(height: 30),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    // Se temos imagem URL, mostramos a imagem real
    if (donativo.imagemUrl != null && donativo.imagemUrl!.isNotEmpty) {
      return SizedBox(
        height: 200,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              donativo.imagemUrl!,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Palette.green7, Palette.green5],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.card_giftcard,
                      size: 80,
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                );
              },
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.3),
                    Colors.transparent,
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              left: 20,
              child: _buildBadge(
                ColorGenerator.formatarTexto(donativo.tipo),
                Icons.category,
                context,
              ),
            ),
          ],
        ),
      );
    }

    // Se não temos imagem, mostramos o gradiente padrão com ícone
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Palette.green7, Palette.green5],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Center(
            child: Icon(
              Icons.card_giftcard,
              size: 80,
              color: Colors.white.withOpacity(0.3),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: _buildBadge(
              ColorGenerator.formatarTexto(donativo.tipo),
              Icons.category,
              context,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, IconData icon, BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Palette.green7),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              color: Palette.green7,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCards(BuildContext context) {
    // Mostra Local e Categoria (mais relevante que Estado)
    final bool hasLocation = donativo.localizacao.isNotEmpty;
    final bool hasCategoria = donativo.categoria.isNotEmpty;

    if (!hasLocation && !hasCategoria) {
      return const SizedBox.shrink();
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasLocation)
            Expanded(
              child: _buildInfoCard(
                Icons.location_on,
                'Local',
                donativo.localizacao,
                context,
              ),
            ),
          if (hasLocation && hasCategoria) const SizedBox(width: 12),
          if (hasCategoria)
            Expanded(
              child: _buildInfoCard(
                Icons.label,
                'Categoria',
                ColorGenerator.formatarTexto(donativo.categoria),
                context,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value, BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurface : Palette.green1,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Palette.green3),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Palette.green7, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    String title,
    String content,
    IconData icon,
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 22, color: Palette.green7),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            content,
            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurface : Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.contact_mail, color: Theme.of(context).brightness == Brightness.dark ? Palette.greenPrimary : Colors.blue[700]),
              const SizedBox(width: 8),
              const Text(
                'Contacto',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (donativo.contactoEmail.isNotEmpty) ...[
            GestureDetector(
              onTap: () async {
                final uri = Uri(scheme: 'mailto', path: donativo.contactoEmail);
                try {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Nenhuma app de email encontrada')),
                    );
                  }
                }
              },
              onLongPress: () {
                Clipboard.setData(ClipboardData(text: donativo.contactoEmail));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Email copiado!')),
                );
              },
              child: Row(
                children: [
                  Icon(Icons.email, size: 18, color: Theme.of(context).brightness == Brightness.dark ? Palette.greenPrimary : Colors.blue[700]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      donativo.contactoEmail,
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark ? Palette.greenPrimary : Colors.blue[700],
                        fontSize: 14,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (donativo.contactoTelefone != null &&
              donativo.contactoTelefone!.isNotEmpty &&
              donativo.contactoEmail.isNotEmpty)
            const SizedBox(height: 8),
          if (donativo.contactoTelefone != null &&
              donativo.contactoTelefone!.isNotEmpty) ...[
            GestureDetector(
              onTap: () async {
                final uri = Uri(scheme: 'tel', path: donativo.contactoTelefone!);
                try {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Não foi possível abrir o telefone')),
                    );
                  }
                }
              },
              onLongPress: () {
                Clipboard.setData(ClipboardData(text: donativo.contactoTelefone!));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Telefone copiado!')),
                );
              },
              child: Row(
                children: [
                  Icon(Icons.phone, size: 18, color: Theme.of(context).brightness == Brightness.dark ? Palette.greenPrimary : Colors.blue[700]),
                  const SizedBox(width: 8),
                  Text(
                    donativo.contactoTelefone!,
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark ? Palette.greenPrimary : Colors.blue[700],
                      fontSize: 14,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}