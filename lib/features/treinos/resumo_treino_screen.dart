import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/providers/treinos_provider.dart';
import 'package:treino_mais/providers/gamification_provider.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';
import 'package:treino_mais/providers/medidas_provider.dart';
import 'package:treino_mais/providers/missions_provider.dart';
import 'package:treino_mais/providers/theme_provider.dart';

class ResumoTreinoScreen extends ConsumerStatefulWidget {
  const ResumoTreinoScreen({super.key});

  @override
  ConsumerState<ResumoTreinoScreen> createState() => _ResumoTreinoScreenState();
}

class _ResumoTreinoScreenState extends ConsumerState<ResumoTreinoScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      if (ref.read(gamificacaoAtivaProvider)) {
        await ref.read(gamificacaoProvider.notifier).atualizarStreak();
        ref.read(missoesProvider.notifier).atualizarProgresso();
      }
    });
  }

  String _formatarDuracao(int segundos) {
    final h = segundos ~/ 3600;
    final m = (segundos % 3600) ~/ 60;
    final s = segundos % 60;
    if (h > 0) return '${h}h ${m}min ${s}s';
    return '${m}min ${s}s';
  }

  String _formatarData() {
    final agora = DateTime.now();
    final meses = [
      'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
      'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez'
    ];
    return '${agora.day} de ${meses[agora.month - 1]} de ${agora.year}';
  }

  @override
  Widget build(BuildContext context) {
    final historico = ref.watch(historicoProvider);
    final gamificacao = ref.watch(gamificacaoProvider);
    final perfil = ref.watch(perfilProvider);
    final exerciciosRef = ref.watch(exerciciosProvider);

    final ultimoTreino = historico.isNotEmpty ? historico.last : null;
    final extra = GoRouterState.of(context).extra;
    final duracao = (extra is Map<String, dynamic>) ? (extra['duracao'] as int? ?? 0) : 0;

    int totalSeries = 0;
    int totalExercicios = 0;
    double volumeTotal = 0;
    if (ultimoTreino != null) {
      totalExercicios = ultimoTreino.exercicios.length;
      for (final ex in ultimoTreino.exercicios) {
        totalSeries += ex.series.length;
        for (final s in ex.series) {
          volumeTotal += s.cargas * s.repeticoes;
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Resumo do Treino'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            const Icon(Icons.check_circle, size: 48, color: AppColors.sucesso),
            const SizedBox(height: 10),
            Text('TREINO CONCLUÍDO',
                style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2)),
            const SizedBox(height: 6),
            Text(perfil.nome.isNotEmpty ? perfil.nome : 'Atleta',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('${_formatarData()} • ${_formatarDuracao(duracao)}',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(height: 24),

            Row(
              children: [
                _statCard(Icons.fitness_center, '${volumeTotal.toStringAsFixed(0)} kg', 'Volume'),
                _statCard(Icons.layers, '$totalSeries sets', 'Séries'),
                _statCard(Icons.fitness_center, '$totalExercicios mov', 'Exercícios'),
              ],
            ),
            const SizedBox(height: 24),

            if (ref.watch(gamificacaoAtivaProvider)) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primaria.withAlpha(50)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('RECOMPENSAS',
                        style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1)),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _rewardItem('⚡', '+${gamificacao.xp}', 'PE', AppColors.pe),
                        _rewardItem('🔥', '${gamificacao.streak}', 'Streak', AppColors.streak),
                        _rewardItem('🪙', '${gamificacao.moedas}', 'Moedas', AppColors.ouro),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            if (ultimoTreino != null) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Text('EXERCÍCIOS REALIZADOS',
                    style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1)),
              ),
              const SizedBox(height: 12),
              ...ultimoTreino.exercicios.map((ex) {
                final info = exerciciosRef.where((e) => e.id == ex.exercicioId).firstOrNull;
                final volEx = ex.series.fold(0.0, (s, serie) => s + serie.cargas * serie.repeticoes);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(info?.nome ?? ex.exercicioId,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      ),
                      Text('${volEx.toStringAsFixed(0)} kg',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaria)),
                    ],
                  ),
                );
              }),
            ],

            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.fitness_center, size: 18, color: AppColors.primaria),
                SizedBox(width: 6),
                Text('TREINO MAIS',
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => context.push('/compartilhar'),
                icon: const Icon(Icons.share),
                label: const Text('Compartilhar Treino'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaria,
                  side: BorderSide(color: AppColors.primaria),
                  padding: const EdgeInsets.all(14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _statCard(IconData icon, String valor, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          children: [
            Icon(icon, size: 22, color: AppColors.primaria),
            const SizedBox(height: 6),
            Text(valor, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _rewardItem(String emoji, String valor, String label, Color cor) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 4),
        Text(valor, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: cor)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}
