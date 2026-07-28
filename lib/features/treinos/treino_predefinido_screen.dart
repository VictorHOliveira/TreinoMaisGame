import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/data/treinos_predefinidos.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';
import 'package:treino_mais/providers/treinos_provider.dart';
import 'package:uuid/uuid.dart';

class TreinoPreDefinidoScreen extends ConsumerWidget {
  final String treinoId;
  const TreinoPreDefinidoScreen({super.key, required this.treinoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final treino = treinosPreDefinidos.where((t) => t.id == treinoId).firstOrNull;
    if (treino == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Treino')),
        body: const Center(child: Text('Treino não encontrado')),
      );
    }

    final todosTreinos = ref.watch(treinosProvider);
    final jaImportado = todosTreinos.any((t) => t.id == treino.id);
    final exercicios = ref.watch(exerciciosProvider);

    final corNivel = AppColors.nivelCores[treino.nivel] ?? AppColors.primaria;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.pop(),
        ),
        title: const Text('Treino Pronto'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: corNivel.withAlpha(30),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: corNivel, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text(treino.nivel.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: corNivel)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(treino.nome, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(treino.descricao, style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4)),
            const SizedBox(height: 20),
            Row(
              children: [
                _infoChip(Icons.calendar_today, '${treino.frequenciaSemanal}x/semana'),
                const SizedBox(width: 16),
                _infoChip(Icons.timer, '~${treino.duracaoEstimada} min'),
                const SizedBox(width: 16),
                _infoChip(Icons.fitness_center, '${treino.dias.length} dias'),
              ],
            ),
            const SizedBox(height: 24),
            ...treino.dias.map((dia) => _buildDiaCard(dia, exercicios)),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        color: AppColors.fundo,
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: jaImportado
                ? null
                : () {
                    _importarTreino(ref, treino);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Treino importado!')),
                    );
                    context.pop();
                  },
            icon: Icon(jaImportado ? Icons.check_circle : Icons.download),
            label: Text(jaImportado ? 'Já Importado' : 'Importar Treino'),
            style: ElevatedButton.styleFrom(
              backgroundColor: jaImportado ? AppColors.card : AppColors.primaria,
              padding: const EdgeInsets.all(16),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.primaria),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildDiaCard(DiaTreino dia, List<dynamic> exercicios) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(dia.nome, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaria.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(dia.diaDaSemana, style: TextStyle(fontSize: 12, color: AppColors.primaria, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...dia.exercicios.map((ex) {
            final exInfo = exercicios.where((e) => e.id == ex.exercicioId).firstOrNull;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(exInfo?.nome ?? ex.exercicioId, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        if (exInfo != null)
                          Text(exInfo.musculo, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Text('${ex.series}x${ex.repeticoes}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaria)),
                  const SizedBox(width: 8),
                  Text('${ex.descanso}s', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  void _importarTreino(WidgetRef ref, TreinoPreDefinido pre) {
    final uuid = const Uuid();
    final exerciciosImportados = pre.dias.expand((d) => d.exercicios).map((e) {
      final numSeries = e.series;
      final repeticoes = int.tryParse(e.repeticoes) ?? 12;
      return ExercicioTreino(
        exercicioId: e.exercicioId,
        series: List.generate(numSeries, (i) => Serie(
          id: uuid.v4(),
          numero: i + 1,
          cargas: 0,
          repeticoes: repeticoes,
        )),
        descanso: e.descanso,
      );
    }).toList();

    final treino = Treino(
      id: pre.id,
      nome: pre.nome,
      descricao: pre.descricao,
      diaSemana: pre.dias.map((d) => d.diaDaSemana).toList(),
      exercicios: exerciciosImportados,
      criadoEm: DateTime.now().toIso8601String(),
    );

    ref.read(treinosProvider.notifier).adicionarTreino(treino);
  }
}
