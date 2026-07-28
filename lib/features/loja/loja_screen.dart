import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/store.dart';
import 'package:treino_mais/providers/store_provider.dart';
import 'package:treino_mais/providers/gamification_provider.dart';

class LojaScreen extends ConsumerWidget {
  const LojaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventarioNotifier = ref.read(inventarioProvider.notifier);
    final gamificacao = ref.watch(gamificacaoProvider);
    final itensPowerUp = obterItensPorCategoria(CategoriaItem.powerup);
    final itensCosmetico = obterItensPorCategoria(CategoriaItem.cosmetico);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Loja'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🪙', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 4),
                Text('${gamificacao.moedas}',
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.ouro)),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('POWER-UPS',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
          const SizedBox(height: 10),
          ...itensPowerUp.map((item) => _ItemCard(
                item: item,
                possuido: inventarioNotifier.itemPossuido(item.id),
                moedas: gamificacao.moedas,
                onComprar: () => _comprar(ref, item, context),
              )),
          const SizedBox(height: 20),
          Text('COSMÉTICOS',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
          const SizedBox(height: 10),
          ...itensCosmetico.map((item) => _ItemCard(
                item: item,
                possuido: inventarioNotifier.itemPossuido(item.id),
                moedas: gamificacao.moedas,
                onComprar: () => _comprar(ref, item, context),
              )),
        ],
      ),
    );
  }

  void _comprar(WidgetRef ref, ItemLoja item, BuildContext context) {
    final gamificacao = ref.read(gamificacaoProvider);
    if (gamificacao.moedas < item.preco) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Moedas insuficientes')),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text('Comprar ${item.nome}?'),
        content: Text('Preço: ${item.preco} moedas\n${item.descricao}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              ref.read(gamificacaoProvider.notifier).adicionarMoedas(-item.preco);
              ref.read(inventarioProvider.notifier).comprar(item.id, gamificacao);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${item.nome} comprado!')),
              );
            },
            child: const Text('Comprar', style: TextStyle(color: AppColors.ouro)),
          ),
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final ItemLoja item;
  final bool possuido;
  final int moedas;
  final VoidCallback onComprar;

  const _ItemCard({required this.item, required this.possuido, required this.moedas, required this.onComprar});

  @override
  Widget build(BuildContext context) {
    final podeComprar = moedas >= item.preco && !possuido;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: possuido ? AppColors.sucesso.withAlpha(60) : AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaria.withAlpha(30),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.star, color: AppColors.primaria, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.nome, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Text(item.descricao, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (possuido)
            const Text('✓ Possuído', style: TextStyle(fontSize: 12, color: AppColors.sucesso, fontWeight: FontWeight.w600))
          else
            GestureDetector(
              onTap: podeComprar ? onComprar : null,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: podeComprar ? AppColors.ouro.withAlpha(30) : const Color(0xFF2A2A4A),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('${item.preco} 🪙',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: podeComprar ? AppColors.ouro : AppColors.textSecondary)),
              ),
            ),
        ],
      ),
    );
  }
}
