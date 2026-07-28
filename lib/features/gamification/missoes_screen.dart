import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/missions.dart';
import 'package:treino_mais/providers/missions_provider.dart';

class MissoesScreen extends ConsumerWidget {
  const MissoesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(missoesProvider);
    final notifier = ref.read(missoesProvider.notifier);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => context.go('/'),
          ),
          title: const Text('Missões'),
          bottom: TabBar(
            indicatorColor: AppColors.primaria,
            tabs: [
              Tab(text: 'Diárias'),
              Tab(text: 'Semanais'),
              Tab(text: 'Personalizadas'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _MissaoLista(
              missoes: estado.diarias,
              tipo: 'diaria',
              onReivindicar: (configId) => notifier.reivindicarMissao(configId, 'diaria'),
            ),
            _MissaoLista(
              missoes: estado.semanais,
              tipo: 'semanal',
              onReivindicar: (configId) => notifier.reivindicarMissao(configId, 'semanal'),
            ),
            _MissaoLista(
              missoes: estado.personalizadas,
              tipo: 'personalizada',
              onReivindicar: (configId) => notifier.reivindicarMissao(configId, 'personalizada'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MissaoLista extends StatelessWidget {
  final List<Missao> missoes;
  final String tipo;
  final Function(String configId) onReivindicar;

  const _MissaoLista({required this.missoes, required this.tipo, required this.onReivindicar});

  @override
  Widget build(BuildContext context) {
    if (missoes.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emoji_events, size: 64, color: Colors.grey[600]),
            const SizedBox(height: 12),
            Text('Nenhuma missão disponível',
                style: TextStyle(fontSize: 16, color: Colors.grey[500])),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: missoes.length,
      itemBuilder: (context, index) {
        final missao = missoes[index];
        return _MissaoCard(missao: missao, onReivindicar: () => onReivindicar(missao.configId));
      },
    );
  }
}

class _MissaoCard extends StatelessWidget {
  final Missao missao;
  final VoidCallback onReivindicar;

  const _MissaoCard({required this.missao, required this.onReivindicar});

  @override
  Widget build(BuildContext context) {
    final podeReivindicar = missao.concluida && !missao.recompensaReivindicada;
    final cor = podeReivindicar ? AppColors.sucesso : AppColors.primaria;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: podeReivindicar ? AppColors.sucesso.withAlpha(80) : AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(missao.icone, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(missao.titulo,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    Text(missao.descricao,
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: missao.progressoPercent,
                    backgroundColor: AppColors.divider,
                    valueColor: AlwaysStoppedAnimation<Color>(cor),
                    minHeight: 8,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text('${missao.progressoAtual}/${missao.progressoMaximo}',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text('+${missao.recompensa.pe} PE  +${missao.recompensa.moedas} moedas',
                  style: const TextStyle(fontSize: 11, color: AppColors.ouro)),
              const Spacer(),
              if (podeReivindicar)
                ElevatedButton(
                  onPressed: onReivindicar,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.sucesso, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6)),
                  child: const Text('Reivindicar', style: TextStyle(fontSize: 12)),
                )
              else if (missao.recompensaReivindicada)
                const Text('✓ Concluído',
                    style: TextStyle(fontSize: 12, color: AppColors.sucesso, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }
}
