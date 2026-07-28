import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/providers/treinos_provider.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';
import 'package:treino_mais/widgets/exercicio/exercicio_imagem.dart';

class TreinoDetalheScreen extends ConsumerWidget {
  final String treinoId;
  const TreinoDetalheScreen({super.key, required this.treinoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final treinos = ref.watch(treinosProvider);
    final exercicios = ref.watch(exerciciosProvider);
    final treino = treinos.where((t) => t.id == treinoId).firstOrNull;

    if (treino == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Treino')),
        body: Center(
          child: Text('Treino não encontrado', style: TextStyle(color: AppColors.textSecondary)),
        ),
      );
    }

    final historico = ref.watch(historicoProvider);
    final treinosFeitos = historico.where((h) => h.treino.id == treinoId).toList()
      ..sort((a, b) => b.dataExecucao.compareTo(a.dataExecucao));
    final ultimoTreino = treinosFeitos.isNotEmpty ? treinosFeitos.first : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(treino.nome),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/criar-treino?id=$treinoId'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (treino.descricao.isNotEmpty) ...[
              Text(
                treino.descricao,
                style: TextStyle(fontSize: 15, color: AppColors.textSecondary, height: 1.4),
              ),
              const SizedBox(height: 16),
            ],
            if (treino.diaSemana != null && treino.diaSemana!.isNotEmpty) ...[
              Text('DIAS',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: treino.diaSemana!.map((dia) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaria.withAlpha(30),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(dia, style: TextStyle(fontSize: 13, color: AppColors.primaria, fontWeight: FontWeight.w600)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],
            Row(
              children: [
                _infoChip(Icons.fitness_center, '${treino.exercicios.length} exercícios'),
                const SizedBox(width: 12),
                _infoChip(Icons.timer, _descansoMedio(treino)),
              ],
            ),
            const SizedBox(height: 20),
            Text('EXERCÍCIOS',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
            const SizedBox(height: 12),
            ...treino.exercicios.asMap().entries.map((entry) {
              final idx = entry.key;
              final ex = entry.value;
              final info = exercicios.where((e) => e.id == ex.exercicioId).firstOrNull;
              final cor = AppColors.muscleColors[info?.musculo] ?? AppColors.primaria;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Row(
                  children: [
                    ExercicioImagem(
                      imageUrl: info?.imageUrl,
                      musculo: info?.musculo ?? '',
                      size: 44,
                      borderRadius: 10,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(info?.nome ?? ex.exercicioId,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(
                            '${ex.series.length} séries • ${ex.descanso}s descanso',
                            style: TextStyle(fontSize: 12, color: cor),
                          ),
                        ],
                      ),
                    ),
                    Text('${idx + 1}º',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                  ],
                ),
              );
            }),
            if (ultimoTreino != null) ...[
              const SizedBox(height: 24),
              Text('ÚLTIMO TREINO',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
              const SizedBox(height: 8),
              _ultimoTreinoCard(ultimoTreino),
            ],
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
        color: AppColors.fundo,
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => context.push('/executar-treino/$treinoId'),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Iniciar Treino'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaria,
              padding: const EdgeInsets.all(18),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  String _descansoMedio(Treino treino) {
    if (treino.exercicios.isEmpty) return '60s descanso';
    final total = treino.exercicios.fold(0, (s, e) => s + e.descanso);
    final medio = total ~/ treino.exercicios.length;
    return '${medio}s descanso';
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primaria),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _ultimoTreinoCard(TreinoCompleto treino) {
    final data = DateTime.tryParse(treino.dataExecucao);
    final dataFmt = data != null
        ? '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}'
        : '';
    final duracao = treino.duracao;
    final m = (duracao % 3600) ~/ 60;
    final s = duracao % 60;

    double volume = 0;
    int totalSeries = 0;
    for (final ex in treino.exercicios) {
      totalSeries += ex.series.length;
      for (final s in ex.series) {
        volume += s.cargas * s.repeticoes;
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.sucesso.withAlpha(50)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: AppColors.sucesso, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(dataFmt, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                Text(
                  '$m min $s s • $totalSeries séries • ${volume.toStringAsFixed(0)} kg',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
