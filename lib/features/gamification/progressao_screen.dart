import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/gamification.dart';
import 'package:treino_mais/providers/gamification_provider.dart';

class ProgressaoScreen extends ConsumerWidget {
  const ProgressaoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final personagem = ref.watch(gamificacaoProvider);

    final progressoXp = personagem.xpProximoNivel > 0
        ? (personagem.xp / personagem.xpProximoNivel) * 100
        : 0.0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Progressão'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildNivelCard(personagem, progressoXp),
            const SizedBox(height: 16),
            _buildStreakCard(personagem),
            const SizedBox(height: 16),
            _buildMoedasRow(personagem),
            const SizedBox(height: 16),
            _buildMapaButton(context),
            const SizedBox(height: 24),
            _buildAtributosSection(ref, personagem),
            const SizedBox(height: 16),
            _buildCicloCard(personagem),
          ],
        ),
      ),
    );
  }

  Widget _buildNivelCard(Personagem p, double progressoXp) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          const Icon(Icons.star, color: AppColors.ouro, size: 40),
          const SizedBox(height: 8),
          Text(
            'Nível ${p.nivel}',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '${p.xp} / ${p.xpProximoNivel} XP',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (progressoXp / 100).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.divider,
              valueColor: const AlwaysStoppedAnimation(AppColors.ouro),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${progressoXp.round()}% para o próximo nível',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard(Personagem p) {
    final bonusLabel = _obterLabelBonusStreak(p.streak);
    final proximoBonus = _diasParaProximoBonus(p.streak);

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
          Row(
            children: [
              const Icon(Icons.local_fire_department, color: AppColors.streak, size: 24),
              const SizedBox(width: 8),
              Text(
                'Streak: ${p.streak} dias',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (bonusLabel.isNotEmpty)
            Text(
              'Bônus ativo: $bonusLabel',
              style: const TextStyle(fontSize: 14, color: AppColors.streak, fontWeight: FontWeight.w600),
            )
          else
            Text(
              'Treine mais $proximoBonus dias para ativar bônus',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }

  Widget _buildMoedasRow(Personagem p) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              children: [
                const Text('🪙', style: TextStyle(fontSize: 28)),
                const SizedBox(height: 4),
                Text(
                  '${p.moedas}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.ouro),
                ),
                Text('Moedas', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              children: [
                const Text('💎', style: TextStyle(fontSize: 28)),
                const SizedBox(height: 4),
                Text(
                  '${p.gems}',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.gems),
                ),
                Text('Gems', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMapaButton(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/mapa'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primaria.withAlpha(60)),
        ),
        child: Row(
          children: [
            Icon(Icons.map, color: AppColors.primaria, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mapa de Jornada', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  Text('Explore os biomas e batalhe', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAtributosSection(WidgetRef ref, Personagem p) {
    final temPontos = p.atributos.pontosDisponiveis > 0;
    final notifier = ref.read(gamificacaoProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ATRIBUTOS',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 1.5, color: AppColors.textSecondary),
            ),
            if (temPontos)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaria.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${p.atributos.pontosDisponiveis} pts disponíveis',
                  style: TextStyle(fontSize: 12, color: AppColors.primaria, fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _buildAtributoRow(ref, p, 'forca', 'Força', '+1.5 de ataque por ponto', AppColors.atributosCores['forca']!, Icons.fitness_center),
        const SizedBox(height: 8),
        _buildAtributoRow(ref, p, 'vigor', 'Vigor', '-2% de dano recebido por ponto', AppColors.atributosCores['vigor']!, Icons.shield),
        const SizedBox(height: 8),
        _buildAtributoRow(ref, p, 'agilidade', 'Agilidade', '+1% chance de crítico/esquiva por ponto', AppColors.atributosCores['agilidade']!, Icons.speed),
      ],
    );
  }

  Widget _buildAtributoRow(
    WidgetRef ref,
    Personagem p,
    String atributoKey,
    String nome,
    String descricao,
    Color cor,
    IconData icone,
  ) {
    final valor = atributoKey == 'forca'
        ? p.atributos.forca
        : atributoKey == 'vigor'
            ? p.atributos.vigor
            : p.atributos.agilidade;
    const maxBar = 10.0;
    final podeDistribuir = p.atributos.pontosDisponiveis > 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Icon(icone, color: cor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nome, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                Text(descricao, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: (valor / maxBar).clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: AppColors.divider,
                valueColor: AlwaysStoppedAnimation(cor),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '$valor',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: cor),
          ),
          if (podeDistribuir) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => ref.read(gamificacaoProvider.notifier).distribuirPonto(atributoKey),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: cor, width: 2),
                ),
                child: Icon(Icons.add, size: 16, color: cor),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCicloCard(Personagem p) {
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
            'Ciclo ${p.cicloAtual}',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaria),
          ),
          const SizedBox(height: 4),
          Text(
            p.cicloAtual == 1
                ? 'Complete todos os biomas para iniciar um novo ciclo!'
                : 'Você já completou ${p.cicloAtual - 1} ciclo(s)!',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          if (p.bonusDano > 0) ...[
            const SizedBox(height: 8),
            Text(
              'Bônus permanente: +${(p.bonusDano * 100).round()}% dano, +${(p.bonusPE * 100).round()}% PE',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ouro),
            ),
          ],
        ],
      ),
    );
  }

  String _obterLabelBonusStreak(int streak) {
    for (final tier in streakBonus) {
      if (streak >= (tier['dias'] as int)) {
        return tier['label'] as String;
      }
    }
    return '';
  }

  int _diasParaProximoBonus(int streak) {
    for (final tier in streakBonus) {
      final dias = tier['dias'] as int;
      if (streak < dias) {
        return dias - streak;
      }
    }
    return 0;
  }
}
