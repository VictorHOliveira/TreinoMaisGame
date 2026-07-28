import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/battle.dart';
import 'package:treino_mais/providers/battle_provider.dart';

class MapaScreen extends ConsumerWidget {
  const MapaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressao = ref.watch(progressaoProvider);
    final biomaAtual = obterBiomaAtual(progressao);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Mapa de Jornada'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHeader(progressao, biomaAtual),
          const SizedBox(height: 24),
          Text(
            'BIOMAS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ...biomas.asMap().entries.map((entry) {
            final idx = entry.key;
            final bioma = entry.value;
            final isAtual = idx == progressao.biomaAtualIndex;
            final isConquistado = idx < progressao.biomaAtualIndex;
            final isDesbloqueado = idx <= progressao.biomaAtualIndex;
            final isProximo = idx == progressao.biomaAtualIndex + 1 &&
                proximoBiomaDesbloqueado(progressao);

            return _buildBiomaCard(
              context,
              bioma: bioma,
              index: idx,
              isAtual: isAtual,
              isConquistado: isConquistado,
              isDesbloqueado: isDesbloqueado || isProximo,
              progressao: progressao,
              onBatalha: isAtual
                  ? () => context.push('/batalha')
                  : null,
            );
          }),
          const SizedBox(height: 24),
          _buildProgressSummary(progressao),
        ],
      ),
    );
  }

  Widget _buildHeader(ProgressaoJornada progressao, Bioma biomaAtual) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(int.parse('0xFF${biomaAtual.cor.substring(1)}')),
            AppColors.card,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            _iconeEmoji(biomaAtual.icone),
            style: const TextStyle(fontSize: 48),
          ),
          const SizedBox(height: 8),
          Text(
            biomaAtual.nome,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Nível ${biomaAtual.nivelMinimo}–${biomaAtual.nivelMaximo}',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _headerStat(Icons.fitness_center, '${progressao.batalhasVencidas}'),
              const SizedBox(width: 20),
              _headerStat(Icons.star, '${progressao.missoesCompletas}/${biomaAtual.totalMissoes}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerStat(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildBiomaCard(
    BuildContext context, {
    required Bioma bioma,
    required int index,
    required bool isAtual,
    required bool isConquistado,
    required bool isDesbloqueado,
    required ProgressaoJornada progressao,
    VoidCallback? onBatalha,
  }) {
    final cor = Color(int.parse('0xFF${bioma.cor.substring(1)}'));
    final lockColor = isDesbloqueado ? cor : AppColors.textSecondary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          _buildVerticalConnector(index, cor, isConquistado),
          const SizedBox(width: 12),
          Expanded(
            child: GestureDetector(
              onTap: onBatalha,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isAtual
                      ? cor.withAlpha(20)
                      : isConquistado
                          ? AppColors.card
                          : AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isAtual ? cor : isConquistado ? AppColors.sucesso.withAlpha(60) : AppColors.divider,
                    width: isAtual ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isDesbloqueado ? cor.withAlpha(30) : AppColors.card,
                        shape: BoxShape.circle,
                      ),
                      child: isDesbloqueado
                          ? Text(
                              _iconeEmoji(bioma.icone),
                              style: const TextStyle(fontSize: 24),
                              textAlign: TextAlign.center,
                            )
                          : Icon(Icons.lock, color: AppColors.textSecondary, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  bioma.nome,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: isDesbloqueado ? AppColors.textPrimary : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              if (isConquistado)
                                Icon(Icons.check_circle, color: AppColors.sucesso, size: 18)
                              else if (isAtual)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: cor.withAlpha(30),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'ATUAL',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: cor),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            bioma.inimigo.nome,
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _biomaStat('❤️', '${bioma.inimigo.hp}'),
                              const SizedBox(width: 10),
                              _biomaStat('⚔️', '${bioma.inimigo.ataque}'),
                              const SizedBox(width: 10),
                              _biomaStat('🪙', '${bioma.recompensas.moedas}'),
                              if (bioma.recompensas.gems > 0) ...[
                                const SizedBox(width: 10),
                                _biomaStat('💎', '${bioma.recompensas.gems}'),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isAtual)
                      Icon(Icons.chevron_right, color: cor, size: 22),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalConnector(int index, Color cor, bool isConquistado) {
    return SizedBox(
      width: 4,
      height: 50,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isConquistado ? AppColors.sucesso : AppColors.divider,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _biomaStat(String emoji, String valor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 12)),
        const SizedBox(width: 2),
        Text(valor, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildProgressSummary(ProgressaoJornada progressao) {
    final total = biomas.length;
    final conquistados = progressao.biomaAtualIndex;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PROGRESSO GERAL',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? conquistados / total : 0,
              minHeight: 8,
              backgroundColor: AppColors.divider,
              valueColor: const AlwaysStoppedAnimation(AppColors.ouro),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$conquistados/$total biomas conquistados',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                'Batalhas vencidas: ${progressao.batalhasVencidas}',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const Spacer(),
              if (conquistados >= total)
                Text(
                  '🏆 Todos conquistados!',
                  style: TextStyle(fontSize: 12, color: AppColors.ouro, fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String _iconeEmoji(String icone) {
    switch (icone) {
      case 'camp':
        return '🏕️';
      case 'fitness':
        return '🏋️';
      case 'shield':
        return '🏰';
      case 'castle':
        return '⚔️';
      default:
        return '🏟️';
    }
  }
}
