import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/providers/treinos_provider.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';
import 'package:treino_mais/widgets/calendar_widget.dart';

class ConcluidosScreen extends ConsumerStatefulWidget {
  const ConcluidosScreen({super.key});

  @override
  ConsumerState<ConcluidosScreen> createState() => _ConcluidosScreenState();
}

class _ConcluidosScreenState extends ConsumerState<ConcluidosScreen> {
  String? _diaSelecionado;

  @override
  Widget build(BuildContext context) {
    final historico = ref.watch(historicoProvider);
    ref.watch(exerciciosProvider);
    final datasComTreino = historico.map((t) => t.dataExecucao.split('T')[0]).toSet();

    final treinosDoDia = _diaSelecionado != null
        ? historico.where((t) => t.dataExecucao.split('T')[0] == _diaSelecionado).toList()
        : <TreinoCompleto>[];

    final dataFmt = _diaSelecionado != null ? _formatarData(_diaSelecionado!) : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.go('/'),
        ),
        title: const Text('Treinos Concluídos'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CalendarWidget(
              datasComAtividade: datasComTreino,
              dotColor: AppColors.sucesso,
              selectedDay: _diaSelecionado,
              onDayTap: (dataStr) {
                setState(() {
                  if (_diaSelecionado == dataStr) {
                    _diaSelecionado = null;
                  } else {
                    _diaSelecionado = dataStr;
                  }
                });
              },
            ),
            if (_diaSelecionado != null && treinosDoDia.isNotEmpty) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.sucesso, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(dataFmt!, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...treinosDoDia.map((t) {
                final index = historico.indexWhere((h) =>
                    h.dataExecucao == t.dataExecucao && h.treino.id == t.treino.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildTreinoCard(t, index),
                );
              }),
            ],
            if (_diaSelecionado != null && treinosDoDia.isEmpty) ...[
              const SizedBox(height: 20),
              Center(
                child: Text('Nenhum treino neste dia', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatarData(String dataStr) {
    final data = DateTime.tryParse(dataStr);
    if (data == null) return dataStr;
    return DateFormat("EEEE, dd 'de' MMMM", 'pt_BR').format(data);
  }

  void _confirmarExclusao(TreinoCompleto treino, int index) {
    if (index < 0) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Tem certeza?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
          'O treino "${treino.treino.nome}" será excluído permanentemente do histórico, recordes e dados vinculados.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancelar', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(historicoProvider.notifier).removerTreino(index);
              final historico = ref.read(historicoProvider);
              final stillHasWorkouts = historico.any((t) => t.dataExecucao.split('T')[0] == _diaSelecionado);
              if (!stillHasWorkouts && mounted) {
                setState(() => _diaSelecionado = null);
              }
            },
            child: const Text('Excluir', style: TextStyle(color: AppColors.erro, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildTreinoCard(TreinoCompleto treino, int index) {
    return Container(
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
              Expanded(
                child: Text(treino.treino.nome, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              GestureDetector(
                onTap: () => _confirmarExclusao(treino, index),
                child: Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: AppColors.erro.withAlpha(25), shape: BoxShape.circle),
                  child: Icon(Icons.delete_outline, size: 20, color: AppColors.erro),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('${treino.duracao}min', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          const SizedBox(height: 12),
          ...treino.exercicios.map((ex) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ref.read(exerciciosProvider.notifier).obterPorId(ex.exercicioId)?.nome ?? ex.exercicioId,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.fundo, borderRadius: BorderRadius.circular(8)),
                  child: Column(
                    children: [
                      Row(children: [
                        Expanded(child: Text('Série', style: _headerStyle)),
                        Expanded(child: Text('Carga', style: _headerStyle)),
                        Expanded(child: Text('Reps', style: _headerStyle)),
                      ]),
                      Divider(color: AppColors.divider, height: 8),
                      ...ex.series.asMap().entries.map((entry) {
                        final i = entry.key;
                        final s = entry.value;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(children: [
                            Expanded(child: Text('${i + 1}', style: _valorStyle)),
                            Expanded(child: Text('${s.cargas}kg', style: _valorStyle)),
                            Expanded(child: Text('${s.repeticoes}', style: _valorStyle)),
                          ]),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}

final _headerStyle = TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600);
TextStyle get _valorStyle => TextStyle(fontSize: 14, color: AppColors.textPrimary, fontWeight: FontWeight.w500);
