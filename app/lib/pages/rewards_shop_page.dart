// lib/pages/rewards_shop_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import '../providers/app_provider.dart';
import '../models/recompensas.dart';

class RewardsShopPage extends StatefulWidget {
  const RewardsShopPage({super.key});

  @override
  State<RewardsShopPage> createState() => _RewardsShopPageState();
}

class _RewardsShopPageState extends State<RewardsShopPage> {
  String _selectedCategory = 'Todos';
  final List<String> _categories = ['Todos', 'Produtos', 'Vouchers', 'Experiências'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadRecompensas();
    });
  }

  List<Recompensa> get _filteredRewards {
    final recompensas = context.read<AppProvider>().recompensas;
    if (_selectedCategory == 'Todos') {
      return recompensas;
    }
    return recompensas.where((r) => r.categoria == _selectedCategory).toList();
  }

  void _showRedeemDialog(Recompensa reward) {
    final user = context.read<AppProvider>().currentUser;
    final userPoints = user?.pontos ?? 0;
    final canRedeem = userPoints >= reward.pontosNecessarios && reward.disponivel;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(reward.nome),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(reward.descricao),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 4),
                Text(
                  '${reward.pontosNecessarios} pontos',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Os seus pontos: $userPoints',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
            ),
            if (!canRedeem && reward.disponivel)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Pontos insuficientes',
                  style: TextStyle(color: Colors.red[700]),
                ),
              ),
            if (!reward.disponivel)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Recompensa indisponível',
                  style: TextStyle(color: Colors.orange[700]),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: canRedeem
                ? () {
                    Navigator.pop(ctx);
                    if (reward.isProdutoFisico) {
                      _showAddressConfirmation(reward);
                    } else {
                      _showDigitalConfirmation(reward);
                    }
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Palette.green7,
              disabledBackgroundColor: Colors.grey[300],
            ),
            child: const Text('Resgatar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// Dialog de confirmação de morada para produtos físicos
  void _showAddressConfirmation(Recompensa reward) {
    final user = context.read<AppProvider>().currentUser;
    final moradaController = TextEditingController(text: user?.morada ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Morada de Envio'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'A recompensa "${reward.nome}" será enviada para a morada indicada num prazo de 15 dias úteis.',
                style: TextStyle(color: Theme.of(ctx).colorScheme.onSurface.withOpacity(0.6)),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: moradaController,
                decoration: const InputDecoration(
                  labelText: 'Morada de envio',
                  hintText: 'Insira a morada completa',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 8),
              Text(
                'Receberá um email de confirmação com os detalhes do envio.',
                style: TextStyle(color: Theme.of(ctx).colorScheme.onSurface.withOpacity(0.5), fontSize: 12),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final morada = moradaController.text.trim();
              if (morada.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Por favor, insira uma morada de envio'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              Navigator.pop(ctx);
              _redeemReward(reward, moradaEnvio: morada);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Palette.green7,
            ),
            child: const Text('Confirmar e Resgatar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  /// Dialog de confirmação para vouchers/experiências (digital)
  void _showDigitalConfirmation(Recompensa reward) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar Resgate'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tem a certeza que deseja resgatar "${reward.nome}" por ${reward.pontosNecessarios} pontos?',
            ),
            const SizedBox(height: 12),
            Text(
              'Receberá um email com o código/detalhes da recompensa.',
              style: TextStyle(color: Theme.of(ctx).colorScheme.onSurface.withOpacity(0.6), fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _redeemReward(reward);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Palette.green7,
            ),
            child: const Text('Confirmar e Resgatar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _redeemReward(Recompensa reward, {String? moradaEnvio}) async {
    final provider = context.read<AppProvider>();

    // Mostrar loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    final success = await provider.resgatarRecompensa(
      reward.id,
      moradaEnvio: moradaEnvio,
    );

    if (!mounted) return;
    Navigator.pop(context); // fechar loading

    if (success) {
      // Refresh pontos do servidor
      await provider.refreshProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Recompensa "${reward.nome}" resgatada com sucesso! '
            '(-${reward.pontosNecessarios} pontos). Verifique o seu email.',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 4),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Erro ao resgatar recompensa'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser;
    final userPoints = user?.pontos ?? 0;
    final isLoading = provider.isLoadingRecompensas;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Loja de Recompensas'),
        backgroundColor: Palette.green7,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header com pontos
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: Theme.of(context).brightness == Brightness.dark
                    ? [Palette.darkBackground, Palette.darkSurface]
                    : [Palette.green7, Palette.green3],
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'Os Seus Pontos',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 32),
                    const SizedBox(width: 8),
                    Text(
                      '$userPoints',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Troque os seus pontos por recompensas incríveis!',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Categorias
          Container(
            height: 50,
            margin: const EdgeInsets.symmetric(vertical: 12),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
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
                      color: isSelected ? Palette.green7 : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),

          // Lista de recompensas
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredRewards.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.card_giftcard, size: 64, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.4)),
                            const SizedBox(height: 16),
                            Text(
                              'Nenhuma recompensa nesta categoria',
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6)),
                            ),
                          ],
                        ),
                      )
                    : GridView.builder(
                        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).padding.bottom),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.75,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: _filteredRewards.length,
                        itemBuilder: (context, index) {
                          final reward = _filteredRewards[index];
                          return _buildRewardCard(reward, userPoints);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildRewardCard(Recompensa reward, int userPoints) {
    final canAfford = userPoints >= reward.pontosNecessarios;
    final isAvailable = reward.disponivel;

    return GestureDetector(
      onTap: () => _showRedeemDialog(reward),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagem
            Stack(
              children: [
                Container(
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Palette.green1,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Icon(
                    _getCategoryIcon(reward.categoria),
                    size: 50,
                    color: Palette.green7,
                  ),
                ),
                if (!isAvailable)
                  Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: const Center(
                      child: Text(
                        'INDISPONÍVEL',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // Conteúdo
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reward.nome,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: canAfford && isAvailable ? Colors.amber : Colors.grey,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${reward.pontosNecessarios}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: canAfford && isAvailable ? Palette.green7 : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String categoria) {
    switch (categoria) {
      case 'Vouchers':
        return Icons.card_giftcard;
      case 'Experiências':
        return Icons.celebration;
      case 'Produtos':
        return Icons.shopping_bag;
      default:
        return Icons.star;
    }
  }
}
