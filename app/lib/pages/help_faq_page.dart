// lib/pages/help_faq_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../main.dart';
import '../providers/app_provider.dart';

class HelpFaqPage extends StatefulWidget {
  const HelpFaqPage({super.key});

  @override
  State<HelpFaqPage> createState() => _HelpFaqPageState();
}

class _HelpFaqPageState extends State<HelpFaqPage> {
  static const _contaCategory = {
    'categoria': 'Conta',
    'perguntas': [
      {
        'pergunta': 'Esqueci-me da minha palavra-passe. O que fazer?',
        'resposta': 'Na página de login, clique em "Esqueci-me da palavra-passe". '
            'Introduza o seu email e receberá um código para redefinir a sua palavra-passe.',
      },
      {
        'pergunta': 'Como posso alterar os meus dados pessoais?',
        'resposta': 'Vá ao seu Perfil > Editar Perfil. Aí poderá alterar o seu nome, '
            'telefone, morada, data de nascimento e foto de perfil.',
      },
      {
        'pergunta': 'Como elimino a minha conta?',
        'resposta': 'Vá a Perfil > Configurações e Privacidade > Eliminar Conta. '
            'Note que esta ação é irreversível e todos os seus dados serão apagados.',
      },
    ],
  };

  static const _participacoesCategory = {
    'categoria': 'Participações',
    'perguntas': [
      {
        'pergunta': 'Como adicionar uma participação?',
        'resposta': 'Na página de detalhes de qualquer voluntariado, projeto, evento ou donativo, '
            'ao fundo da página encontra um botão "Adicionar Participação", onde pode registar a sua participação. '
            'Após submeter a participação, esta será aprovada, ou não, dependendo se é válida, pelo administrador da aplicação. '
            'Quando aprovada, recebe uma notificação a informar, com os pontos correspondentes que aparecem na página "Participações". Se rejeitada, será informado do motivo.',
      },
      {
        'pergunta': 'Qual é o estado das minhas participações?',
        'resposta': 'As participações podem ter três estados:\n'
            '• Pendente – aguarda aprovação da instituição\n'
            '• Aprovada – confirmada e contabilizada nos seus pontos\n'
            '• Rejeitada – não aprovada (será informado do motivo)',
      },
      {
        'pergunta': 'Como ganho pontos e recompensas?',
        'resposta': 'Cada participação aprovada atribui pontos à sua conta. '
            'No separador "Perfil" pode ver os seus pontos e aceder à Loja de Recompensas '
            'para trocar pontos por recompensas disponíveis.',
      },
    ],
  };

  static const _favoritosCategory = {
    'categoria': 'Favoritos',
    'perguntas': [
      {
        'pergunta': 'Como guardar um conteúdo?',
        'resposta': 'Na página de detalhes de qualquer voluntariado, projeto, evento ou donativo, '
            'no canto superior direito, encontra-se um ícone de marcador. '
            'Clique nesse ícone caso queira guardar esse conteúdo para ver mais tarde e, '
            'automaticamente irá ser guardado na página "Favoritos", onde poderá consultar todos os conteúdos que guardou.',
      },
      {
        'pergunta': 'Como aceder aos meus conteúdos guardados?',
        'resposta': 'Na barra de navegação inferior, clique em "Favoritos" (ícone de marcador). '
            'Aí encontrará todos os conteúdos que guardou, organizados por tipo.',
      },
      {
        'pergunta': 'Como remover um conteúdo dos favoritos?',
        'resposta': 'Na página de detalhes do conteúdo, clique novamente no ícone de marcador no canto superior direito '
            'para o remover dos favoritos. Também pode removê-lo diretamente na página "Favoritos".',
      },
    ],
  };

  static const _explorarCategory = {
    'categoria': 'Explorar',
    'perguntas': [
      {
        'pergunta': 'Como encontrar voluntariados, projetos, eventos e donativos perto de mim?',
        'resposta': 'No separador "Explorar" pode filtrar por Voluntariado, Projetos, '
            'Eventos e Donativos. No separador "Início" pode ver um mapa interativo '
            'com todos os conteúdos disponíveis na sua área.',
      },
    ],
  };

  static const _contactosCategory = {
    'categoria': 'Contactos',
    'perguntas': [
      {
        'pergunta': 'Como faço para contactar o responsável do conteúdo?',
        'resposta': 'No separador "Explorar" escolha o conteúdo em que está interessado/a, e deslize até ao fundo da página de detalhes. '
            'Lá encontrará os contactos da instituição responsável, para que possa contactar diretamente e esclarecer as suas dúvidas.',
      },
    ],
  };

  static const _recompensasCategory = {
    'categoria': 'Loja de Recompensas',
    'perguntas': [
      {
        'pergunta': 'Como acedo à Loja de Recompensas?',
        'resposta': 'No separador "Perfil", encontrará um botão "Loja de Recompensas". '
            'Aí pode ver todas as recompensas disponíveis e os pontos necessários para as resgatar.',
      },
      {
        'pergunta': 'Como troco os meus pontos por recompensas?',
        'resposta': 'Na Loja de Recompensas, clique na recompensa que pretende. '
            'Se tiver pontos suficientes, aparecerá um botão para resgatar. '
            'Após confirmar, os pontos são descontados e a recompensa fica registada no seu perfil.',
      },
      {
        'pergunta': 'Os meus pontos expiraram ou desapareceram. O que fazer?',
        'resposta': 'Os pontos são atribuídos apenas por participações aprovadas e não expiram. '
            'Se notar uma discrepância, verifique o histórico de participações no separador "Participações". '
            'Se o problema persistir, contacte o suporte.',
      },
    ],
  };

  static const _mapaCategory = {
    'categoria': 'Mapa',
    'perguntas': [
      {
        'pergunta': 'Como funciona o mapa na página Início?',
        'resposta': 'No separador "Início" encontra um mapa interativo com marcadores coloridos '
            'que representam os conteúdos disponíveis perto de si:\n'
            '• Verde – Voluntariados\n'
            '• Laranja – Projetos\n'
            '• Azul – Eventos\n'
            '• Vermelho – Donativos\n\n'
            'Clique num marcador para ver o resumo e aceder aos detalhes.',
      },
      {
        'pergunta': 'Os marcadores no mapa não aparecem. O que fazer?',
        'resposta': 'Verifique se:\n'
            '1. As permissões de localização estão ativas nas definições do telemóvel\n'
            '2. A ligação à internet está ativa\n'
            '3. Tente fechar e reabrir a app\n'
            'Se o problema persistir, contacte o suporte.',
      },
    ],
  };

  static const _tecnicoCategory = {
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
      {
        'pergunta': 'Como ativo as notificações?',
        'resposta': 'Vá a Perfil > Notificações e ative as notificações que deseja receber. '
            'Certifique-se também que as notificações estão ativas nas definições do seu telemóvel.',
      },
    ],
  };

  List<Map<String, dynamic>> get _faqItems {
    final tipo = context.read<AppProvider>().currentUser?.tipo ?? 'hibrido';
    if (tipo == 'beneficiario') {
      return [
        _contaCategory,
        _favoritosCategory,
        _explorarCategory,
        _mapaCategory,
        _contactosCategory,
        _tecnicoCategory,
      ];
    }
    return [
      _contaCategory,
      _participacoesCategory,
      _recompensasCategory,
      _explorarCategory,
      _mapaCategory,
      _contactosCategory,
      _tecnicoCategory,
    ];
  }

  String _selectedCategory = 'Todas';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredFaqs {
    List<Map<String, dynamic>> result = [];
    for (var category in _faqItems) {
      if (_selectedCategory != 'Todas' && category['categoria'] != _selectedCategory) {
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
        result.add({'categoria': category['categoria'], 'perguntas': filteredQuestions});
      }
    }
    return result;
  }

  Future<void> _launchEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'conectate.suporte.pt@gmail.com',
      queryParameters: {
        'subject': 'Pedido de Ajuda - Conecta-te App',
        'body': 'Olá,\n\nPreciso de ajuda com:\n\n',
      },
    );

    try {
      // Usar externalApplication para forçar o seletor de apps de email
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
    final categories = ['Todas', ..._faqItems.map((e) => e['categoria'] as String)];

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
            color: Theme.of(context).brightness == Brightness.dark ? Palette.darkSurface : Palette.green1,
            child: Column(
              children: [
                Icon(Icons.help_outline, size: 48, color: Palette.green7),
                const SizedBox(height: 12),
                const Text(
                  'Como podemos ajudar?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                // Barra de pesquisa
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
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                    selectedColor: Theme.of(context).brightness == Brightness.dark ? Palette.greenPrimary.withOpacity(0.25) : Palette.green3,
                    checkmarkColor: Palette.green7,
                    labelStyle: TextStyle(
                      color: isSelected ? Palette.green7 : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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
                      Icon(Icons.search_off, size: 64, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          'Nenhuma pergunta encontrada',
                          style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
                    itemCount: _filteredFaqs.length,
                    itemBuilder: (context, index) {
                      final category = _filteredFaqs[index];
                      return _buildCategorySection(category);
                    },
                  ),
          ),

          // Contactar Suporte
          Container(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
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
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 12),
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
            style: TextStyle(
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
