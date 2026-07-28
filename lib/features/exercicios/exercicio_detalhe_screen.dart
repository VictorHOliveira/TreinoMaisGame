import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';
import 'package:treino_mais/providers/treinos_provider.dart';
import 'package:treino_mais/widgets/exercicio/exercicio_imagem.dart';

class ExercicioDetalheScreen extends ConsumerWidget {
  final String exercicioId;
  const ExercicioDetalheScreen({super.key, required this.exercicioId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exercicio = ref.watch(exerciciosProvider.notifier).obterPorId(exercicioId);
    final historico = ref.watch(historicoProvider);

    if (exercicio == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Exercício')),
        body: Center(
          child: Text('Exercício não encontrado', style: TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }

    final cor = ExerciciosNotifier.corGrupoMuscular(exercicio.musculo);

    final pr = _calcularRecorde(historico, exercicioId);
    final stats = _calcularStats(historico, exercicioId);

    return Scaffold(
      appBar: AppBar(
        title: Text(exercicio.nome),
        actions: [
          if (exercicio.personalizado == true) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => context.push('/editar-exercicio/${exercicio.id}'),
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _confirmarDeletar(context, ref, exercicio),
            ),
          ],
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ExercicioImagem(
                imageUrl: exercicio.imageUrl,
                musculo: exercicio.musculo,
                size: 200,
                borderRadius: 20,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: cor.withAlpha(30),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 8, height: 8, decoration: BoxDecoration(color: cor, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(exercicio.musculo, style: TextStyle(color: cor, fontWeight: FontWeight.w600, fontSize: 13)),
                    ],
                  ),
                ),
                if (exercicio.personalizado == true) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaria.withAlpha(30),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('Personalizado', style: TextStyle(color: AppColors.primaria, fontWeight: FontWeight.w600, fontSize: 13)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            if (exercicio.descricao.isNotEmpty) ...[
              Text(exercicio.descricao, style: TextStyle(fontSize: 15, color: AppColors.textSecondary, height: 1.5)),
              const SizedBox(height: 16),
            ],
            if (exercicio.equipamento != null && exercicio.equipamento!.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.build, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text(exercicio.equipamento!, style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            if (pr != null) _buildPrCard(pr),
            if (stats != null) ...[
              const SizedBox(height: 12),
              _buildStatsCard(stats),
            ],
          ],
        ),
      ),
    );
  }

  _RecordeInfo? _calcularRecorde(List<TreinoCompleto> historico, String exercicioId) {
    var melhorCarga = 0.0;
    var melhorReps = 0;
    String? melhorData;

    for (final treino in historico) {
      for (final ex in treino.exercicios) {
        if (ex.exercicioId != exercicioId) continue;
        for (final s in ex.series) {
          if (s.cargas > melhorCarga || (s.cargas == melhorCarga && s.repeticoes > melhorReps)) {
            melhorCarga = s.cargas;
            melhorReps = s.repeticoes;
            melhorData = treino.dataExecucao;
          }
        }
      }
    }

    if (melhorCarga == 0) return null;
    return _RecordeInfo(carga: melhorCarga, repeticoes: melhorReps, data: melhorData ?? '');
  }

  _ExerciseStats? _calcularStats(List<TreinoCompleto> historico, String exercicioId) {
    var totalSeries = 0;
    var totalVolume = 0;
    var appearances = 0;

    for (final treino in historico) {
      for (final ex in treino.exercicios) {
        if (ex.exercicioId != exercicioId) continue;
        appearances++;
        totalSeries += ex.series.length;
        for (final s in ex.series) {
          totalVolume += (s.cargas * s.repeticoes).round();
        }
      }
    }

    if (appearances == 0) return null;
    return _ExerciseStats(
      totalTreinos: appearances,
      totalSeries: totalSeries,
      totalVolume: totalVolume,
    );
  }

  Widget _buildPrCard(_RecordeInfo pr) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ouro.withAlpha(15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.ouro.withAlpha(40)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.ouro.withAlpha(30),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.emoji_events, color: AppColors.ouro, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recorde Pessoal', style: TextStyle(fontSize: 12, color: AppColors.ouro, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  '${pr.carga.toStringAsFixed(0)} kg × ${pr.repeticoes} reps',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.ouro),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(_ExerciseStats stats) {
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
            'ESTATÍSTICAS',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _statItem(Icons.fitness_center, '${stats.totalTreinos}', 'Treinos'),
              const SizedBox(width: 12),
              _statItem(Icons.layers, '${stats.totalSeries}', 'Séries'),
              const SizedBox(width: 12),
              _statItem(Icons.monitor_weight_outlined, '${stats.totalVolume}kg', 'Volume'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statItem(IconData icon, String valor, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.fundo,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: AppColors.primaria),
            const SizedBox(height: 4),
            Text(valor, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  void _confirmarDeletar(BuildContext context, WidgetRef ref, Exercicio exercicio) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Deletar exercício'),
        content: Text('Deletar "${exercicio.nome}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              ref.read(exerciciosProvider.notifier).deletarExercicioPersonalizado(exercicio.id);
              Navigator.pop(ctx);
              if (context.mounted) context.pop();
            },
            child: const Text('Deletar', style: TextStyle(color: AppColors.erro)),
          ),
        ],
      ),
    );
  }
}

class _RecordeInfo {
  final double carga;
  final int repeticoes;
  final String data;
  const _RecordeInfo({required this.carga, required this.repeticoes, required this.data});
}

class _ExerciseStats {
  final int totalTreinos;
  final int totalSeries;
  final int totalVolume;
  const _ExerciseStats({required this.totalTreinos, required this.totalSeries, required this.totalVolume});
}
