// lib/pages/institution/institution_help_faq_page.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../main.dart';

class InstitutionHelpFaqPage extends StatefulWidget {
  const InstitutionHelpFaqPage({super.key});

  @override
  State<InstitutionHelpFaqPage> createState() => _InstitutionHelpFaqPageState();
}

class _InstitutionHelpFaqPageState extends State<InstitutionHelpFaqPage> {
  final List<Map<String, dynamic>> _faqItems = [
    {
      'categoria': 'Publicação de Conteúdos',
      'perguntas': [
        {
          'pergunta': 'Como publico um voluntariado, evento, projeto ou donativo?',
          'resposta': 'Vá à tab "Criar" na barra inferior e selecione o tipo de conteúdo que pretende publicar. '
              'Preencha o formulário com os detalhes e submeta. O conteúdo ficará pendente até ser aprovado pelo administrador.',
        },
        {
          'pergunta': 'O que é o campo "Destinado a" nos voluntariados e projetos?',
          'resposta': 'Este campo define a quem se destina o conteúdo:\n'
              '• "Quero ajudar" – visível para Ajudantes e Híbridos\n'
              '• "Preciso de ajuda" – visível para Beneficiários e Híbridos\n\n'
              'Certifique-se de escolher a opção correta para que o conteúdo chegue às pessoas certas.',
        },
        {
          'pergunta': 'Posso editar um conteúdo após a submissão?',
          'resposta': 'Sim. Vá à tab "Meus" e clique em "Editar" no conteúdo que pretende alterar. '
              'Após a edição, o conteúdo voltará ao estado Pendente para nova revisão pelo administrador.',
        },
        {
          'pergunta': 'Como elimino um conteúdo publicado?',
          'resposta': 'Na tab "Meus", clique em "Eliminar" no conteúdo que pretende remover. '
              'Esta ação é irreversível e o conteúdo deixará de ser visível para os utilizadores.',
        },
      ],
    },
    {
      'categoria': 'Aprovações',
      'perguntas': [
        {
          'pergunta': 'Quanto tempo demora a aprovação?',
          'resposta': 'A revisão é feita pelo administrador da plataforma. '
              'O tempo pode variar, mas normalmente é efetuada dentro de 1 a 2 dias úteis. '
              'Receberá uma notificação quando o estado mudar.',
        },
        {
          'pergunta': 'O meu conteúdo foi rejeitado. O que fazer?',
          'resposta': 'Na tab "Meus", clique no conteúdo rejeitado para ver o motivo da rejeição. '
              'Clique em "Editar", corrija os problemas indicados e submeta novamente para revisão.',
        },
        {
          'pergunta': 'Quais são os estados possíveis de um conteúdo?',
          'resposta': '• Pendente – submetido e aguarda revisão do administrador\n'
              '• Aprovado – visível para os utilizadores da app\n'
              '• Rejeitado – não aprovado; veja o motivo e edite o conteúdo',
        },
      ],
    },
    {
      'categoria': 'Participações',
      'perguntas': [
        {
          'pergunta': 'Como vejo as participações submetidas nos meus voluntariados e projetos?',
          'resposta': 'Aceda ao separador "Participações" na barra de navegação inferior. '
              'Aí encontrará todas as participações submetidas pelos utilizadores nos seus conteúdos, '
              'organizadas por estado: Pendentes, Aprovadas, Rejeitadas e Todas.',
        },
        {
          'pergunta': 'Como aprovo ou rejeito uma participação?',
          'resposta': 'No separador "Participações", pode aprovar ou rejeitar diretamente em cada entrada '
              'usando os botões rápidos, ou clicar na participação para ver os detalhes completos '
              '(incluindo fotografia comprovativa) e depois decidir. '
              'Em caso de rejeição, pode indicar o motivo.',
        },
        {
          'pergunta': 'O que acontece quando aprovo uma participação?',
          'resposta': 'O utilizador recebe automaticamente os pontos associados à atividade '
              'e uma notificação a informar que a sua participação foi aprovada. '
              'Os pontos podem ser trocados por recompensas na plataforma.',
        },
        {
          'pergunta': 'O que acontece quando rejeito uma participação?',
          'resposta': 'O utilizador recebe uma notificação a informar que a participação foi rejeitada, '
              'com o motivo indicado (se preenchido). Nenhum ponto é atribuído.',
        },
      ],
    },
    {
      'categoria': 'Conta e Perfil',
      'perguntas': [
        {
          'pergunta': 'Como atualizo os dados da minha instituição?',
          'resposta': 'Vá ao separador "Perfil" e clique em "Editar Perfil". '
              'Poderá alterar o nome, descrição, contactos, morada e logótipo da instituição.',
        },
        {
          'pergunta': 'Como ativo ou desativo notificações?',
          'resposta': 'Vá ao separador "Perfil" e clique em "Notificações". '
              'Poderá ativar ou desativar as notificações de participações, aprovações e comunicados da plataforma.',
        },
        {
          'pergunta': 'Como termino sessão ou elimino a conta?',
          'resposta': 'Para terminar sessão: separador "Perfil" > "Terminar Sessão".\n'
              'Para eliminar a conta: separador "Perfil" > "Configurações e Privacidade" > "Eliminar Conta". '
              'Esta ação é irreversível.',
        },
      ],
    },
    {
      'categoria': 'Técnico',
      'perguntas': [
        {
          'pergunta': 'A app não está a funcionar corretamente. O que fazer?',
          'resposta': 'Tente as seguintes soluções:\n'
              '1. Feche e abra a app novamente\n'
              '2. Verifique a sua ligação à internet\n'
              '3. Atualize a app para a versão mais recente\n'
              '4. Se o problema persistir, contacte o suporte.',
        },
      ],
    },
  ];

  String _selectedCategory = 'Todas';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  List<Map<String, dynamic>> get _filteredFaqs {
    List<Map<String, dynamic>> result = [];

    for (var category in _faqItems) {
      if (_selectedCategory != 'Todas' &&
          category['categoria'] != _selectedCategory) {
        continue;
      }

      List<Map<String, String>> filteredQuestions = [];
      for (var q in category['perguntas']) {
        if (_searchQuery.isEmpty ||
            q['pergunta'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
            q['resposta'].toLowerCase().contains(_searchQuery.toLowerCase())) {
          filteredQuestions.add(Map<String, String>.from(q));
        }
      }

      if (filteredQuestions.isNotEmpty) {
        result.add({
          'categoria': category['categoria'],
          'perguntas': filteredQuestions,
        });
      }
    }

    return result;
  }

  Future<void> _launchEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'conectate.suporte.pt@gmail.com',
      queryParameters: {
        'subject': 'Pedido de Ajuda - Conecta-te Instituições',
        'body': 'Olá,\n\nPreciso de ajuda com:\n\n',
      },
    );

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Nenhuma aplicação de email encontrada'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao abrir email: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = [
      'Todas',
      ..._faqItems.map((e) => e['categoria'] as String)
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajuda e FAQ'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Theme.of(context).brightness == Brightness.dark
                ? Palette.darkSurface
                : Palette.green1,
            child: Column(
              children: [
                const Icon(Icons.help_outline, size: 48, color: Palette.green7),
                const SizedBox(height: 12),
                const Text(
                  'Como podemos ajudar?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  style: const TextStyle(color: Colors.black87),
                  decoration: InputDecoration(
                    hintText: 'Pesquisar pergunta...',
                    hintStyle: const TextStyle(color: Colors.black54),
                    prefixIcon: const Icon(Icons.search, color: Colors.black54),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ],
            ),
          ),

          // Categorias
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final isSelected = category == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedCategory = category);
                    },
                    selectedColor: Theme.of(context).brightness ==
                            Brightness.dark
                        ? Palette.greenPrimary.withOpacity(0.25)
                        : Palette.green3,
                    checkmarkColor: Palette.green7,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Palette.green7
                          : Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.7),
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),

          // FAQ List
          Expanded(
            child: _filteredFaqs.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 48),
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.4),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          'Nenhuma pergunta encontrada',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withOpacity(0.6),
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                        16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
                    itemCount: _filteredFaqs.length,
                    itemBuilder: (context, index) {
                      return _buildCategorySection(_filteredFaqs[index]);
                    },
                  ),
          ),

          // Contactar Suporte
          Container(
            padding: EdgeInsets.fromLTRB(
                16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'Não encontrou o que procurava?',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _launchEmail,
                    icon: const Icon(Icons.email),
                    label: const Text('Contactar Suporte'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Palette.green7,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'conectate.suporte.pt@gmail.com',
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(Map<String, dynamic> category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            category['categoria'],
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Palette.green7,
            ),
          ),
        ),
        ...List.generate(
          (category['perguntas'] as List).length,
          (index) => _buildFaqItem(category['perguntas'][index]),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildFaqItem(Map<String, dynamic> faq) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      key: ValueKey(faq['pergunta']),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        key: ValueKey('tile_${faq['pergunta']}'),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: CircleAvatar(
          backgroundColor: Palette.green1,
          radius: 16,
          child: const Icon(Icons.question_mark, size: 16, color: Palette.green7),
        ),
        title: Text(
          faq['pergunta'],
          style: TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        iconColor: Palette.green7,
        collapsedIconColor: isDark ? Colors.white60 : Colors.black45,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              faq['resposta'],
              style: TextStyle(
                color: isDark ? Colors.white70 : Colors.black54,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
