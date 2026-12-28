import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/favoritos_provider.dart';
import 'voluntariado_detalhes_page.dart';
import 'evento_detalhes_page.dart';
import 'projeto_detalhes_page.dart';
import 'donativo_detalhes_page.dart';

class FavoritosPage extends StatelessWidget {
  const FavoritosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritos'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<FavoritosProvider>(
        builder: (context, favs, _) {
          final items = favs.items;

          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_outline,
                    size: 80,
                    color: Palette.green7.withOpacity(0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Sem favoritos ainda',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.45),
                      ),
                      children: [
                        const TextSpan(text: 'Toca em '),
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Icon(
                            Icons.bookmark_border,
                            size: 18,
                            color: Palette.green7.withOpacity(0.5),
                          ),
                        ),
                        const TextSpan(text: ' em qualquer conteúdo\npara o guardar aqui.'),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.fromLTRB(
                16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
            itemCount: items.length,
            itemBuilder: (context, index) {
              return _FavoritoCard(item: items[index]);
            },
          );
        },
      ),
    );
  }
}

class _FavoritoCard extends StatelessWidget {
  final FavoritoItem item;
  const _FavoritoCard({required this.item});

  void _openDetail(BuildContext context) {
    switch (item.tipo) {
      case 'voluntariado':
        final v = item.toVoluntariado();
        if (v != null) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => VoluntariadoDetalhesPage(voluntariado: v)));
        }
        break;
      case 'evento':
        final e = item.toEvento();
        if (e != null) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => EventoDetalhesPage(evento: e)));
        }
        break;
      case 'projeto':
        final p = item.toProjeto();
        if (p != null) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => ProjetoDetalhesPage(projeto: p)));
        }
        break;
      case 'donativo':
        final d = item.toDonativo();
        if (d != null) {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => DonativoDetalhesPage(donativo: d)));
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? Theme.of(context).cardColor : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.07),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _openDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Ícone do tipo
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: item.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(item.icon, color: item.color, size: 24),
              ),
              const SizedBox(width: 14),

              // Conteúdo
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge tipo
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: item.color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.tipoLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: item.color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.nome,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (item.subtitulo.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.subtitulo,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.55),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Botão remover favorito
              Consumer<FavoritosProvider>(
                builder: (context, favs, _) => GestureDetector(
                  onTap: () => favs.toggle(
                    tipo: item.tipo,
                    id: item.id,
                    json: item.json,
                  ),
                  child: Icon(
                    Icons.bookmark,
                    color: item.color,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
