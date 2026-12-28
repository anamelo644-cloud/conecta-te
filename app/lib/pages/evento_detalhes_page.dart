// lib/pages/evento_detalhes_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/evento.dart';
import '../providers/favoritos_provider.dart';
import '../main.dart';
import '../utils/color_generator.dart';

class EventoDetalhesPage extends StatefulWidget {
  final Evento evento;

  const EventoDetalhesPage({
    super.key,
    required this.evento,
  });

  @override
  State<EventoDetalhesPage> createState() => _EventoDetalhesPageState();
}

class _EventoDetalhesPageState extends State<EventoDetalhesPage> {
  OverlayEntry? _hintEntry;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowHint());
  }

  @override
  void dispose() {
    _removeHint();
    super.dispose();
  }

  void _maybeShowHint() async {
    final favs = context.read<FavoritosProvider>();
    if (favs.bookmarkHintShown) return;
    await favs.markBookmarkHintShown();
    if (!mounted) return;
    _showHintOverlay();
  }

  void _showHintOverlay() {
    _hintEntry = OverlayEntry(
      builder: (ctx) => Positioned(
        top: MediaQuery.of(context).padding.top + kToolbarHeight,
        right: 8,
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onTap: _removeHint,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Padding(
                  padding: EdgeInsets.only(right: 14),
                  child: Icon(Icons.arrow_drop_up, color: Colors.black87, size: 28),
                ),
                Container(
                  constraints: const BoxConstraints(maxWidth: 220),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Toca aqui para guardar\nnos Favoritos',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_hintEntry!);
    Future.delayed(const Duration(milliseconds: 3500), _removeHint);
  }

  void _removeHint() {
    _hintEntry?.remove();
    _hintEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do Evento'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        actions: [
          Consumer<FavoritosProvider>(
            builder: (context, favs, _) {
              final isFav = favs.isFavorito('evento', widget.evento.id);
              return IconButton(
                icon: Icon(isFav ? Icons.bookmark : Icons.bookmark_border),
                color: Colors.white,
                onPressed: () => favs.toggle(
                  tipo: 'evento',
                  id: widget.evento.id,
                  json: widget.evento.toJson(),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho com imagem de fundo
            _buildHeader(context),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título
                  Text(
                    widget.evento.nome,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Info Cards
                  _buildInfoCards(context),

                  const SizedBox(height: 24),

                  // Descrição
                  if (widget.evento.descricao != null) ...[
                    const Text(
                      'Sobre este evento',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.evento.descricao!,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.5,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Categoria
                  if (widget.evento.categoriaNome != null) ...[
                    _buildSection(
                      'Categoria',
                      widget.evento.categoriaNome!,
                      Icons.category,
                      context,
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Participantes
                  if (widget.evento.totalParticipantes > 0) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Palette.green1,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Palette.green3),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.people,
                              color: Palette.green7, size: 24),
                          const SizedBox(width: 12),
                          Text(
                            '${widget.evento.totalParticipantes} pessoas já participam',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Palette.green7,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Contacto
                  if ((widget.evento.contactoEmail != null &&
                          widget.evento.contactoEmail!.isNotEmpty) ||
                      (widget.evento.contactoTelefone != null &&
                          widget.evento.contactoTelefone!.isNotEmpty) ||
                      (widget.evento.responsavel != null &&
                          widget.evento.responsavel!.isNotEmpty) ||
                      (widget.evento.organizacao != null &&
                          widget.evento.organizacao!.isNotEmpty)) ...[
                    _buildContactCard(context),
                    const SizedBox(height: 20),
                  ],

                  // Status do evento
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: widget.evento.eventoPassed
                          ? Colors.red.withOpacity(0.1)
                          : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: widget.evento.eventoPassed ? Colors.red : Colors.green,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          widget.evento.eventoPassed
                              ? Icons.event_busy
                              : Icons.event_available,
                          color:
                              widget.evento.eventoPassed ? Colors.red : Colors.green,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.evento.eventoPassed
                                ? 'Este evento já decorreu'
                                : 'Evento disponível',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: widget.evento.eventoPassed
                                  ? Colors.red
                                  : Colors.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: widget.evento.imagemUrl == null || widget.evento.imagemUrl!.isEmpty
            ? LinearGradient(
                colors: [Palette.green7, Palette.green5],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: widget.evento.imagemUrl != null && widget.evento.imagemUrl!.isNotEmpty
            ? (Theme.of(context).brightness == Brightness.dark ? Palette.darkSurfaceVariant : Colors.grey.shade300)
            : null,
      ),
      child: Stack(
        children: [
          // Imagem de fundo (se existir)
          if (widget.evento.imagemUrl != null && widget.evento.imagemUrl!.isNotEmpty)
            Positioned.fill(
              child: Image.network(
                widget.evento.imagemUrl!,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  // Se a imagem falhar, mostrar o gradiente padrão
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
                        Icons.volunteer_activism,
                        size: 80,
                        color: Colors.white.withOpacity(0.3),
                      ),
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                      color: Colors.white,
                    ),
                  );
                },
              ),
            )
          else
            // Ícone padrão se não houver imagem
            Center(
              child: Icon(
                Icons.volunteer_activism,
                size: 80,
                color: Colors.white.withOpacity(0.3),
              ),
            ),

          // Gradiente overlay para melhorar legibilidade dos badges
          if (widget.evento.imagemUrl != null && widget.evento.imagemUrl!.isNotEmpty)
            Positioned.fill(
              child: Container(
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
            ),

          // Badges na parte inferior
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (widget.evento.tipo != null)
                  _buildBadge(
                      ColorGenerator.formatarTexto(widget.evento.tipo!), Icons.label, context),
                if (widget.evento.diasAteEvento != null && !widget.evento.eventoPassed)
                  _buildBadge('${widget.evento.diasAteEvento} dias', Icons.timer, context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text, IconData icon, BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Palette.green7),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Palette.green7,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCards(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _buildInfoCard(
              Icons.calendar_today,
              'Data',
              widget.evento.dataFormatada ?? 'A definir',
              context,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildInfoCard(
              Icons.location_on,
              'Local',
              widget.evento.localizacao ?? 'A definir',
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
              Icon(Icons.contact_mail, color: Theme.of(context).brightness == Brightness.dark ? Palette.greenPrimary : Theme.of(context).brightness == Brightness.dark ? Palette.greenPrimary : Colors.blue[700]),
              const SizedBox(width: 8),
              const Text(
                'Contacto',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (widget.evento.responsavel != null && widget.evento.responsavel!.isNotEmpty) ...[
            Row(
              children: [
                Icon(Icons.person, size: 18, color: Theme.of(context).brightness == Brightness.dark ? Palette.greenPrimary : Colors.blue[700]),
                const SizedBox(width: 8),
                Text(
                  widget.evento.responsavel!,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (widget.evento.organizacao != null && widget.evento.organizacao!.isNotEmpty) ...[
            Row(
              children: [
                Icon(Icons.business, size: 18, color: Theme.of(context).brightness == Brightness.dark ? Palette.greenPrimary : Colors.blue[700]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.evento.organizacao!,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (widget.evento.contactoEmail != null &&
              widget.evento.contactoEmail!.isNotEmpty) ...[
            GestureDetector(
              onTap: () async {
                final uri =
                    Uri(scheme: 'mailto', path: widget.evento.contactoEmail!);
                try {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Nenhuma app de email encontrada')),
                    );
                  }
                }
              },
              onLongPress: () {
                Clipboard.setData(
                    ClipboardData(text: widget.evento.contactoEmail!));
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
                      widget.evento.contactoEmail!,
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
            const SizedBox(height: 8),
          ],
          if (widget.evento.contactoTelefone != null &&
              widget.evento.contactoTelefone!.isNotEmpty) ...[
            GestureDetector(
              onTap: () async {
                final uri = Uri(
                    scheme: 'tel', path: widget.evento.contactoTelefone!);
                try {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } catch (_) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text('Não foi possível abrir o telefone')),
                    );
                  }
                }
              },
              onLongPress: () {
                Clipboard.setData(
                    ClipboardData(text: widget.evento.contactoTelefone!));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Telefone copiado!')),
                );
              },
              child: Row(
                children: [
                  Icon(Icons.phone, size: 18, color: Theme.of(context).brightness == Brightness.dark ? Palette.greenPrimary : Colors.blue[700]),
                  const SizedBox(width: 8),
                  Text(
                    widget.evento.contactoTelefone!,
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

  Widget _buildSection(String title, String content, IconData icon, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 22, color: Palette.green7),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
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
}
