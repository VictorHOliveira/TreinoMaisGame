import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/providers/treinos_provider.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';

class HistoricoScreen extends ConsumerStatefulWidget {
  const HistoricoScreen({super.key});

  @override
  ConsumerState<HistoricoScreen> createState() => _HistoricoScreenState();
}

class _HistoricoScreenState extends ConsumerState<HistoricoScreen> {
  int _periodoDias = 30;

  @override
  Widget build(BuildContext context) {
    final historico = ref.watch(historicoProvider);
    final exercicios = ref.watch(exerciciosProvider);

    final cutoff = DateTime.now().subtract(Duration(days: _periodoDias));
    final filtrados = historico.where((h) {
      final data = DateTime.tryParse(h.dataExecucao);
      return data != null && data.isAfter(cutoff);
    }).toList()
      ..sort((a, b) => b.dataExecucao.compareTo(a.dataExecucao));

    int totalSeries = 0;
    double volumeTotal = 0;
    for (final h in filtrados) {
      for (final ex in h.exercicios) {
        totalSeries += ex.series.length;
        for (final s in ex.series) {
          volumeTotal += s.cargas * s.repeticoes;
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Histórico'),
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.date_range),
            onSelected: (v) => setState(() => _periodoDias = v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 30, child: Text('Últimos 30 dias')),
              const PopupMenuItem(value: 90, child: Text('Últimos 90 dias')),
              const PopupMenuItem(value: 365, child: Text('Último ano')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                _statMini(Icons.fitness_center, '${filtrados.length}', 'Treinos'),
                const SizedBox(width: 8),
                _statMini(Icons.layers, '$totalSeries', 'Séries'),
                const SizedBox(width: 8),
                _statMini(Icons.fitness_center, '${volumeTotal.toStringAsFixed(0)} kg', 'Volume'),
              ],
            ),
          ),
          Expanded(
            child: filtrados.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.history, size: 64, color: Colors.grey[600]),
                        const SizedBox(height: 12),
                        Text('Nenhum treino no período',
                            style: TextStyle(fontSize: 16, color: Colors.grey[500])),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtrados.length,
                    itemBuilder: (context, index) {
                      final treino = filtrados[index];
                      return _HistoricoCard(
                        treinoCompleto: treino,
                        exercicios: exercicios,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _statMini(IconData icon, String valor, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: AppColors.primaria),
            const SizedBox(height: 4),
            Text(valor, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            Text(label, style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _HistoricoCard extends StatelessWidget {
  final TreinoCompleto treinoCompleto;
  final List<Exercicio> exercicios;

  const _HistoricoCard({required this.treinoCompleto, required this.exercicios});

  @override
  Widget build(BuildContext context) {
    final data = DateTime.tryParse(treinoCompleto.dataExecucao);
    final dataFmt = data != null
        ? '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}'
        : '';
    final horaFmt = data != null
        ? '${data.hour.toString().padLeft(2, '0')}:${data.minute.toString().padLeft(2, '0')}'
        : '';

    final duracao = treinoCompleto.duracao;
    final h = duracao ~/ 3600;
    final m = (duracao % 3600) ~/ 60;
    final s = duracao % 60;
    String duracaoFmt;
    if (h > 0) {
      duracaoFmt = '${h}h ${m}min';
    } else {
      duracaoFmt = '${m}min ${s}s';
    }

    double volume = 0;
    int totalSeries = 0;
    for (final ex in treinoCompleto.exercicios) {
      totalSeries += ex.series.length;
      for (final sr in ex.series) {
        volume += sr.cargas * sr.repeticoes;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.sucesso, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  treinoCompleto.treino.nome,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text('$dataFmt $horaFmt',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              const Spacer(),
              Text(duracaoFmt,
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _miniStat(Icons.fitness_center, '${volume.toStringAsFixed(0)} kg'),
              const SizedBox(width: 12),
              _miniStat(Icons.layers, '$totalSeries séries'),
              const SizedBox(width: 12),
              _miniStat(Icons.fitness_center, '${treinoCompleto.exercicios.length} exercícios'),
            ],
          ),
          if (treinoCompleto.exercicios.isNotEmpty) ...[
            const SizedBox(height: 8),
            Divider(color: AppColors.divider, height: 1),
            const SizedBox(height: 8),
            ...treinoCompleto.exercicios.map((ex) {
              final info = exercicios.where((e) => e.id == ex.exercicioId).firstOrNull;
              final volEx = ex.series.fold(0.0, (s, sr) => s + sr.cargas * sr.repeticoes);
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        info?.nome ?? ex.exercicioId,
                        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ),
                    Text(
                      '${volEx.toStringAsFixed(0)} kg',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primaria),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _miniStat(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}
