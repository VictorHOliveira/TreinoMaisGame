import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/providers/treinos_provider.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';
import 'package:treino_mais/providers/gamification_provider.dart';
import 'package:treino_mais/providers/theme_provider.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/sound_service.dart';

class ExecutarTreinoScreen extends ConsumerStatefulWidget {
  final String treinoId;
  const ExecutarTreinoScreen({super.key, required this.treinoId});

  @override
  ConsumerState<ExecutarTreinoScreen> createState() => _ExecutarTreinoScreenState();
}

class _ExecutarTreinoScreenState extends ConsumerState<ExecutarTreinoScreen> {
  int _tempo = 0;
  Timer? _timer;
  Timer? _descansoTimer;
  Timer? _autoSaveTimer;
  List<_ExercicioExecucao> _exercicios = [];
  bool _inicializado = false;

  @override
  void initState() {
    super.initState();
    final savedSound = StorageService().getSound();
    if (savedSound != null) SoundService().setSound(savedSound);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _tempo++);
    });
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _salvarEmAndamento();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inicializado) return;
    _inicializado = true;
    _carregarEstado();
  }

  Future<void> _carregarEstado() async {
    final salvo = await _carregarEmAndamento();
    if (salvo) return;

    final treinos = ref.read(treinosProvider);
    final exercicios = ref.read(exerciciosProvider);
    final historico = ref.read(historicoProvider.notifier).carregarLocal();
    final treino = treinos.where((t) => t.id == widget.treinoId).firstOrNull;
    if (treino == null) return;

    final anteriorMap = <String, List<Serie>>{};
    final ordenado = [...historico]..sort(
        (a, b) => b.dataExecucao.compareTo(a.dataExecucao),
      );
    for (final h in ordenado) {
      for (final ex in h.exercicios) {
        if (!anteriorMap.containsKey(ex.exercicioId)) {
          anteriorMap[ex.exercicioId] = ex.series
              .map((s) => Serie(
                    id: '',
                    numero: 0,
                    cargas: s.cargas,
                    repeticoes: s.repeticoes,
                  ))
              .toList();
        }
      }
    }

    setState(() {
      _exercicios = treino.exercicios.map((ex) {
        final info = exercicios.where((e) => e.id == ex.exercicioId).firstOrNull;
        return _ExercicioExecucao(
          exercicioId: ex.exercicioId,
          nome: info?.nome ?? 'Exercício',
          musculo: info?.musculo ?? '',
          descanso: ex.descanso,
          descansoRestante: 0,
          modoContagem: 'peso_reps',
          anterior: anteriorMap[ex.exercicioId] ?? [],
          series: ex.series
              .map((s) => _SerieExecucao(
                    cargas: s.cargas,
                    repeticoes: s.repeticoes,
                    tempo: 0,
                    concluida: false,
                  ))
              .toList(),
        );
      }).toList();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _descansoTimer?.cancel();
    _autoSaveTimer?.cancel();
    super.dispose();
  }

  String _formatarDuracao(int segundos) {
    final h = segundos ~/ 3600;
    final m = (segundos % 3600) ~/ 60;
    final s = segundos % 60;
    if (h > 0) return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void _recriarExercicio(int exIndex, {
    String? exercicioId,
    String? nome,
    String? musculo,
    int? descanso,
    int? descansoRestante,
    String? modoContagem,
    List<Serie>? anterior,
    List<_SerieExecucao>? series,
  }) {
    final ex = _exercicios[exIndex];
    _exercicios[exIndex] = _ExercicioExecucao(
      exercicioId: exercicioId ?? ex.exercicioId,
      nome: nome ?? ex.nome,
      musculo: musculo ?? ex.musculo,
      descanso: descanso ?? ex.descanso,
      descansoRestante: descansoRestante ?? ex.descansoRestante,
      modoContagem: modoContagem ?? ex.modoContagem,
      anterior: anterior ?? ex.anterior,
      series: series ?? ex.series,
    );
  }

  void _recriarSerie(int exIndex, int serIndex, {
    double? cargas,
    int? repeticoes,
    int? tempo,
    bool? concluida,
  }) {
    final ex = _exercicios[exIndex];
    final old = ex.series[serIndex];
    final novasSeries = List<_SerieExecucao>.from(ex.series);
    novasSeries[serIndex] = _SerieExecucao(
      cargas: cargas ?? old.cargas,
      repeticoes: repeticoes ?? old.repeticoes,
      tempo: tempo ?? old.tempo,
      concluida: concluida ?? old.concluida,
    );
    _exercicios[exIndex] = _ExercicioExecucao(
      exercicioId: ex.exercicioId,
      nome: ex.nome,
      musculo: ex.musculo,
      descanso: ex.descanso,
      descansoRestante: ex.descansoRestante,
      modoContagem: ex.modoContagem,
      anterior: ex.anterior,
      series: novasSeries,
    );
  }

  void _marcarConcluida(int exIndex, int serIndex) {
    final serieAntiga = _exercicios[exIndex].series[serIndex];
    final agoraConcluida = !serieAntiga.concluida;

    setState(() {
      _recriarSerie(exIndex, serIndex, concluida: agoraConcluida);
      final ex = _exercicios[exIndex];
      _recriarExercicio(exIndex, descansoRestante: agoraConcluida ? ex.descanso : 0);
    });

    if (agoraConcluida) {
      _descansoTimer?.cancel();
      _descansoTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) { timer.cancel(); return; }
        setState(() {
          final ex = _exercicios[exIndex];
          if (ex.descansoRestante > 1) {
            _recriarExercicio(exIndex, descansoRestante: ex.descansoRestante - 1);
          } else {
            _recriarExercicio(exIndex, descansoRestante: 0);
            timer.cancel();
            HapticFeedback.heavyImpact();
            SoundService().playRestComplete();
          }
        });
      });
    } else {
      _descansoTimer?.cancel();
    }
  }

  void _atualizarSerie(int exIndex, int serIndex, String campo, String valor) {
    final parsed = double.tryParse(valor.replaceAll(',', '.')) ?? 0;
    setState(() {
      final ex = _exercicios[exIndex];
      final serie = ex.series[serIndex];
      switch (campo) {
        case 'cargas':
          _recriarSerie(exIndex, serIndex, cargas: parsed);
          break;
        case 'repeticoes':
          _recriarSerie(exIndex, serIndex, repeticoes: parsed.toInt());
          break;
        case 'tempo':
          _recriarSerie(exIndex, serIndex, tempo: parsed.toInt());
          break;
      }
    });
  }

  void _excluirExercicio(int exIndex) {
    setState(() {
      _exercicios.removeAt(exIndex);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Exercício removido')),
    );
  }

  Future<void> _substituirExercicio(int exIndex) async {
    final result = await context.push<List<String>>('/selecionar-exercicio');
    if (result == null || result.isEmpty || !mounted) return;

    final exercicios = ref.read(exerciciosProvider);
    final id = result.first;
    final info = exercicios.where((e) => e.id == id).firstOrNull;
    final exAntigo = _exercicios[exIndex];
    final numSeries = exAntigo.series.length;

    final historico = ref.read(historicoProvider.notifier).carregarLocal();
    final anteriorMap = <String, List<Serie>>{};
    final ordenado = [...historico]..sort((a, b) => b.dataExecucao.compareTo(a.dataExecucao));
    for (final h in ordenado) {
      for (final ex in h.exercicios) {
        if (!anteriorMap.containsKey(ex.exercicioId)) {
          anteriorMap[ex.exercicioId] = ex.series
              .map((s) => Serie(id: '', numero: 0, cargas: s.cargas, repeticoes: s.repeticoes))
              .toList();
        }
      }
    }

    setState(() {
      _exercicios[exIndex] = _ExercicioExecucao(
        exercicioId: id,
        nome: info?.nome ?? 'Exercício',
        musculo: info?.musculo ?? '',
        descanso: exAntigo.descanso,
        descansoRestante: 0,
        modoContagem: exAntigo.modoContagem,
        anterior: anteriorMap[id] ?? [],
        series: List.generate(
          numSeries,
          (_) => _SerieExecucao(cargas: 0, repeticoes: 12, tempo: 0, concluida: false),
        ),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Substituído por ${info?.nome ?? 'Exercício'}')),
    );
  }

  void _mudarModoContagem(int exIndex) {
    final ex = _exercicios[exIndex];
    final modos = [
      ('peso_reps', 'Peso x Reps', Icons.fitness_center),
      ('reps', 'Reps', Icons.repeat),
      ('tempo', 'Tempo', Icons.timer),
    ];
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Modo de contagem'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: modos.map((m) {
            final isSelected = ex.modoContagem == m.$1;
            return ListTile(
              leading: Icon(m.$3, color: isSelected ? AppColors.primaria : AppColors.textSecondary),
              title: Text(m.$2, style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.primaria : AppColors.textPrimary,
              )),
              trailing: isSelected ? Icon(Icons.check_circle, color: AppColors.primaria) : null,
              onTap: () {
                Navigator.pop(ctx);
                if (m.$1 == ex.modoContagem) return;
                setState(() {
                  _recriarExercicio(exIndex,
                    modoContagem: m.$1,
                    series: ex.series.map((s) => _SerieExecucao(
                      cargas: 0,
                      repeticoes: 12,
                      tempo: 0,
                      concluida: false,
                    )).toList(),
                  );
                });
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  void _atualizarSerieTempo(int exIndex, int serIndex, String campo, String valor) {
    final parsed = int.tryParse(valor) ?? 0;
    setState(() {
      final serie = _exercicios[exIndex].series[serIndex];
      int totalSegundos = serie.tempo;
      if (campo == 'min') {
        totalSegundos = parsed * 60 + (serie.tempo % 60);
      } else {
        totalSegundos = (serie.tempo ~/ 60) * 60 + parsed;
      }
      _recriarSerie(exIndex, serIndex, tempo: totalSegundos);
    });
  }

  void _adicionarSerie(int exIndex) {
    setState(() {
      final ex = _exercicios[exIndex];
      final novasSeries = List<_SerieExecucao>.from(ex.series)
        ..add(const _SerieExecucao(cargas: 0, repeticoes: 12, tempo: 0, concluida: false));
      _recriarExercicio(exIndex, series: novasSeries);
    });
  }

  void _removerSerie(int exIndex) {
    final ex = _exercicios[exIndex];
    if (ex.series.length <= 1) return;
    setState(() {
      final novasSeries = List<_SerieExecucao>.from(ex.series)..removeLast();
      _recriarExercicio(exIndex, series: novasSeries);
    });
  }

  Future<void> _abrirEditarDescanso(int exIndex) async {
    final controller = TextEditingController(text: _exercicios[exIndex].descanso.toString());
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Tempo de Descanso'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(suffixText: 'segundos'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(controller.text)),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    if (result == null || result < 0 || !mounted) return;
    setState(() {
      _recriarExercicio(exIndex, descanso: result);
    });
  }

  Future<bool> _tentarVoltar() async {
    await _salvarEmAndamento();
    return true;
  }

  Future<void> _salvarEmAndamento() async {
    if (_exercicios.isEmpty) return;
    final dados = {
      'treinoId': widget.treinoId,
      'tempo': _tempo,
      'exercicios': _exercicios.map((ex) => {
        'exercicioId': ex.exercicioId,
        'nome': ex.nome,
        'musculo': ex.musculo,
        'descanso': ex.descanso,
        'modoContagem': ex.modoContagem,
        'series': ex.series.map((s) => {
          'cargas': s.cargas,
          'repeticoes': s.repeticoes,
          'tempo': s.tempo,
          'concluida': s.concluida,
        }).toList(),
      }).toList(),
      'salvoEm': DateTime.now().toIso8601String(),
    };
    await StorageService().save('treinos', 'em_andamento', dados);
  }

  Future<bool> _carregarEmAndamento() async {
    final dados = StorageService().get('treinos', 'em_andamento');
    if (dados == null || dados['treinoId'] != widget.treinoId) return false;

    final salvos = dados['exercicios'] as List?;
    if (salvos == null || salvos.isEmpty) return false;

    setState(() {
      _tempo = dados['tempo'] as int? ?? 0;
      _exercicios = salvos.map((ex) {
        final series = (ex['series'] as List).map((s) => _SerieExecucao(
          cargas: (s['cargas'] as num).toDouble(),
          repeticoes: s['repeticoes'] as int,
          tempo: s['tempo'] as int? ?? 0,
          concluida: s['concluida'] as bool? ?? false,
        )).toList();
        return _ExercicioExecucao(
          exercicioId: ex['exercicioId'] as String,
          nome: ex['nome'] as String? ?? 'Exercício',
          musculo: ex['musculo'] as String? ?? '',
          descanso: ex['descanso'] as int? ?? 60,
          descansoRestante: 0,
          modoContagem: ex['modoContagem'] as String? ?? 'peso_reps',
          anterior: [],
          series: series,
        );
      }).toList();
    });

    await StorageService().delete('treinos', 'em_andamento');
    return true;
  }

  Future<void> _limparEmAndamento() async {
    await StorageService().delete('treinos', 'em_andamento');
  }

  Future<void> _finalizarTreino() async {
    final temAlgumaSerieFeita = _exercicios.any(
      (ex) => ex.series.any((s) {
        if (!s.concluida) return false;
        return s.cargas > 0 || s.repeticoes > 0 || s.tempo > 0;
      }),
    );
    if (!temAlgumaSerieFeita) {
      final descartar = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text('Treino sem dados'),
          content: const Text('Você não preencheu nenhuma série. Este treino será descartado.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Voltar ao treino')),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Descartar', style: TextStyle(color: AppColors.erro)),
            ),
          ],
        ),
      );
      if (descartar == true) {
        await _limparEmAndamento();
        if (mounted) context.go('/');
      }
      return;
    }

    final salvar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Finalizar Treino'),
        content: const Text('Deseja salvar este treino no histórico?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salvar', style: TextStyle(color: AppColors.sucesso)),
          ),
        ],
      ),
    );

    if (salvar != true || !mounted) return;

    final treinos = ref.read(treinosProvider);
    final treino = treinos.where((t) => t.id == widget.treinoId).firstOrNull;

    await ref.read(historicoProvider.notifier).salvar(
          treino: treino,
          duracao: _tempo,
          exercicios: _exercicios
              .map((ex) => {
                    'exercicioId': ex.exercicioId,
                    'series': ex.series
                        .map((s) => {'cargas': s.cargas, 'repeticoes': s.repeticoes})
                        .toList(),
                  })
              .toList(),
        );

    if (ref.read(gamificacaoAtivaProvider)) {
      await ref.read(gamificacaoProvider.notifier).processarTreinoSimples(_tempo, _exercicios.length);
    }
    await _limparEmAndamento();

    if (mounted) {
      context.go('/resumo-treino', extra: {
        'treinoNome': treino?.nome ?? 'Treino',
        'duracao': _tempo,
      });
    }
  }

  String _labelAnterior(_ExercicioExecucao ex, Serie? anterior) {
    if (anterior == null) return '- / -';
    switch (ex.modoContagem) {
      case 'reps':
        return '${anterior.repeticoes}';
      case 'tempo':
        final m = anterior.repeticoes ~/ 60;
        final s = anterior.repeticoes % 60;
        return '$m:${s.toString().padLeft(2, '0')}';
      default:
        return '${anterior.cargas.toStringAsFixed(0)}kg/${anterior.repeticoes}';
    }
  }

  Widget _buildSubHeader(_ExercicioExecucao ex) {
    switch (ex.modoContagem) {
      case 'reps':
        return Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2, right: 2),
          child: Row(
            children: [
              const SizedBox(width: 34),
              SizedBox(width: 90, child: Text('Anterior', style: TextStyle(fontSize: 11, color: AppColors.textSecondary))),
              const Spacer(),
              SizedBox(width: 70, child: Text('Reps', style: TextStyle(fontSize: 11, color: AppColors.textSecondary), textAlign: TextAlign.center)),
              const SizedBox(width: 36),
            ],
          ),
        );
      case 'tempo':
        return Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2, right: 2),
          child: Row(
            children: [
              const SizedBox(width: 34),
              SizedBox(width: 90, child: Text('Anterior', style: TextStyle(fontSize: 11, color: AppColors.textSecondary))),
              const Spacer(),
              SizedBox(width: 50, child: Text('Min', style: TextStyle(fontSize: 11, color: AppColors.textSecondary), textAlign: TextAlign.center)),
              const SizedBox(width: 8),
              SizedBox(width: 50, child: Text('Seg', style: TextStyle(fontSize: 11, color: AppColors.textSecondary), textAlign: TextAlign.center)),
              const SizedBox(width: 36),
            ],
          ),
        );
      default:
        return Padding(
          padding: const EdgeInsets.only(bottom: 6, left: 2, right: 2),
          child: Row(
            children: [
              const SizedBox(width: 34),
              SizedBox(width: 90, child: Text('Anterior', style: TextStyle(fontSize: 11, color: AppColors.textSecondary))),
              const Spacer(),
              SizedBox(width: 70, child: Text('Kg', style: TextStyle(fontSize: 11, color: AppColors.textSecondary), textAlign: TextAlign.center)),
              const SizedBox(width: 8),
              SizedBox(width: 60, child: Text('Reps', style: TextStyle(fontSize: 11, color: AppColors.textSecondary), textAlign: TextAlign.center)),
              const SizedBox(width: 36),
            ],
          ),
        );
    }
  }

  List<Widget> _buildInputsSerie(_ExercicioExecucao ex, int exIndex, int serIndex, _SerieExecucao serie) {
    switch (ex.modoContagem) {
      case 'reps':
        return [
          const Spacer(),
          SizedBox(
            width: 70,
            child: TextField(
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                hintText: '12',
                border: InputBorder.none,
              ),
              onChanged: (v) => _atualizarSerie(exIndex, serIndex, 'repeticoes', v),
            ),
          ),
          const SizedBox(width: 8),
        ];
      case 'tempo':
        final min = serie.tempo ~/ 60;
        final seg = serie.tempo % 60;
        return [
          const Spacer(),
          SizedBox(
            width: 50,
            child: TextField(
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                hintText: '0',
                border: InputBorder.none,
              ),
              onChanged: (v) => _atualizarSerieTempo(exIndex, serIndex, 'min', v),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 50,
            child: TextField(
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                hintText: '0',
                border: InputBorder.none,
              ),
              onChanged: (v) => _atualizarSerieTempo(exIndex, serIndex, 'seg', v),
            ),
          ),
          const SizedBox(width: 8),
        ];
      default:
        return [
          const Spacer(),
          SizedBox(
            width: 70,
            child: TextField(
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                hintText: '0',
                suffixText: 'kg',
                suffixStyle: TextStyle(fontSize: 10, color: Colors.grey),
                border: InputBorder.none,
              ),
              onChanged: (v) => _atualizarSerie(exIndex, serIndex, 'cargas', v),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 60,
            child: TextField(
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                hintText: '12',
                border: InputBorder.none,
              ),
              onChanged: (v) => _atualizarSerie(exIndex, serIndex, 'repeticoes', v),
            ),
          ),
          const SizedBox(width: 8),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final podeSair = await _tentarVoltar();
        if (podeSair && context.mounted) context.go('/');
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () async {
              final podeSair = await _tentarVoltar();
              if (podeSair && context.mounted) context.go('/');
            },
          ),
          title: Text(_formatarDuracao(_tempo), style: const TextStyle(fontFamily: 'monospace', fontSize: 20)),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              tooltip: 'Adicionar exercício',
              onPressed: _adicionarExerciciosDuranteTreino,
            ),
          ],
        ),
        body: _exercicios.isEmpty
            ? const Center(
                child: Text('Treino não encontrado', style: TextStyle(color: Colors.grey)),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                itemCount: _exercicios.length,
                itemBuilder: (context, exIndex) {
                  final ex = _exercicios[exIndex];
                  final cor = AppColors.muscleColors[ex.musculo] ?? AppColors.primaria;
                  final modoLabel = switch (ex.modoContagem) {
                    'reps' => 'Reps',
                    'tempo' => 'Tempo',
                    _ => 'Peso',
                  };
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(14),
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
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: cor.withAlpha(30),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(ex.musculo,
                                  style: TextStyle(fontSize: 11, color: cor, fontWeight: FontWeight.w600)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(ex.nome,
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                  Text(modoLabel, style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _abrirEditarDescanso(exIndex),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2A2A4A),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text('${ex.descanso}s',
                                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              ),
                            ),
                            const SizedBox(width: 4),
                            PopupMenuButton<String>(
                              icon: Icon(Icons.more_vert, size: 20, color: AppColors.textSecondary),
                              color: AppColors.card,
                              onSelected: (value) {
                                if (value == 'excluir') _excluirExercicio(exIndex);
                                else if (value == 'substituir') _substituirExercicio(exIndex);
                                else if (value == 'contagem') _mudarModoContagem(exIndex);
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'contagem',
                                  child: Row(children: [
                                    Icon(Icons.speed, size: 18),
                                    SizedBox(width: 8),
                                    Text('Modo de contagem'),
                                  ]),
                                ),
                                const PopupMenuItem(
                                  value: 'substituir',
                                  child: Row(children: [
                                    Icon(Icons.swap_horiz, size: 18),
                                    SizedBox(width: 8),
                                    Text('Substituir exercício'),
                                  ]),
                                ),
                                PopupMenuItem(
                                  value: 'excluir',
                                  child: Row(children: [
                                    Icon(Icons.delete_outline, size: 18, color: AppColors.erro),
                                    const SizedBox(width: 8),
                                    Text('Excluir', style: TextStyle(color: AppColors.erro)),
                                  ]),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (ex.descansoRestante > 0)
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primaria.withAlpha(20),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.hourglass_bottom, size: 14, color: AppColors.primaria),
                                const SizedBox(width: 6),
                                Text('Descanso: ${ex.descansoRestante}s',
                                    style: TextStyle(
                                        fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primaria)),
                              ],
                            ),
                          ),
                        const SizedBox(height: 8),
                        _buildSubHeader(ex),
                        ...ex.series.asMap().entries.map((entry) {
                          final serIndex = entry.key;
                          final serie = entry.value;
                          final corSerie = serie.concluida ? AppColors.sucesso : AppColors.primaria;
                          final anterior = ex.anterior.length > serIndex ? ex.anterior[serIndex] : null;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            decoration: BoxDecoration(
                              color: serie.concluida ? AppColors.sucesso.withAlpha(15) : const Color(0xFF1E1E3A),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: serie.concluida ? AppColors.sucesso : AppColors.divider, width: 1),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 32,
                                  child: Text('${serIndex + 1}º',
                                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: corSerie)),
                                ),
                                SizedBox(
                                  width: 90,
                                  child: Text(
                                    _labelAnterior(ex, anterior),
                                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                                  ),
                                ),
                                ..._buildInputsSerie(ex, exIndex, serIndex, serie),
                                GestureDetector(
                                  onTap: () => _marcarConcluida(exIndex, serIndex),
                                  child: serie.concluida
                                      ? const Icon(Icons.check_circle, color: AppColors.sucesso, size: 28)
                                      : Container(
                                          width: 28,
                                          height: 28,
                                          decoration: BoxDecoration(
                                            border: Border.all(color: const Color(0xFF555555)),
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          );
                        }),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _circleButton(Icons.remove, () => _removerSerie(exIndex)),
                            const SizedBox(width: 12),
                            _circleButton(Icons.add, () => _adicionarSerie(exIndex)),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
        bottomSheet: Container(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
          color: AppColors.fundo,
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _finalizarTreino,
              icon: const Icon(Icons.stop_circle),
              label: const Text('Finalizar Treino'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.erro,
                padding: const EdgeInsets.all(18),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _adicionarExerciciosDuranteTreino() async {
    final exercicios = ref.read(exerciciosProvider);
    final result = await context.push<List<String>>('/selecionar-exercicio');
    if (result == null || result.isEmpty || !mounted) return;

    final historico = ref.read(historicoProvider.notifier).carregarLocal();
    final anteriorMap = <String, List<Serie>>{};
    final ordenado = [...historico]..sort((a, b) => b.dataExecucao.compareTo(a.dataExecucao));
    for (final h in ordenado) {
      for (final ex in h.exercicios) {
        if (!anteriorMap.containsKey(ex.exercicioId)) {
          anteriorMap[ex.exercicioId] = ex.series
              .map((s) => Serie(id: '', numero: 0, cargas: s.cargas, repeticoes: s.repeticoes))
              .toList();
        }
      }
    }

    setState(() {
      for (final id in result) {
        final info = exercicios.where((e) => e.id == id).firstOrNull;
        _exercicios.add(_ExercicioExecucao(
          exercicioId: id,
          nome: info?.nome ?? 'Exercício',
          musculo: info?.musculo ?? '',
          descanso: 60,
          descansoRestante: 0,
          modoContagem: 'peso_reps',
          anterior: anteriorMap[id] ?? [],
          series: [const _SerieExecucao(cargas: 0, repeticoes: 12, tempo: 0, concluida: false)],
        ));
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${result.length} exercício(s) adicionado(s)')),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A4A),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(icon, size: 18, color: AppColors.textSecondary),
      ),
    );
  }
}

class _ExercicioExecucao {
  final String exercicioId;
  final String nome;
  final String musculo;
  final int descanso;
  final int descansoRestante;
  final String modoContagem;
  final List<Serie> anterior;
  final List<_SerieExecucao> series;

  const _ExercicioExecucao({
    required this.exercicioId,
    required this.nome,
    required this.musculo,
    required this.descanso,
    required this.descansoRestante,
    required this.modoContagem,
    required this.anterior,
    required this.series,
  });
}

class _SerieExecucao {
  final double cargas;
  final int repeticoes;
  final int tempo;
  final bool concluida;

  const _SerieExecucao({
    required this.cargas,
    required this.repeticoes,
    required this.tempo,
    required this.concluida,
  });
}
