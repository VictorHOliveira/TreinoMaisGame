import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/providers/treinos_provider.dart';
import 'package:treino_mais/providers/exercicios_provider.dart';

const _diasSemana = ['Segunda', 'Terça', 'Quarta', 'Quinta', 'Sexta', 'Sábado', 'Domingo'];

class CriarTreinoScreen extends ConsumerStatefulWidget {
  final String? editId;
  const CriarTreinoScreen({super.key, this.editId});

  @override
  ConsumerState<CriarTreinoScreen> createState() => _CriarTreinoScreenState();
}

class _CriarTreinoScreenState extends ConsumerState<CriarTreinoScreen> {
  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();
  List<String> _diaSemana = [];
  List<ExercicioTreino> _exercicios = [];
  bool _carregado = false;
  String? _criadoEmOriginal;
  int _descansoPadrao = 60;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_carregado && widget.editId != null) {
      final treinos = ref.read(treinosProvider);
      final treino = treinos.where((t) => t.id == widget.editId).firstOrNull;
      if (treino != null) {
        _nomeController.text = treino.nome;
        _descricaoController.text = treino.descricao;
        _diaSemana = treino.diaSemana ?? [];
        _exercicios = List.from(treino.exercicios);
        _criadoEmOriginal = treino.criadoEm;
        if (treino.exercicios.isNotEmpty) {
          _descansoPadrao = treino.exercicios.first.descanso;
        }
        _carregado = true;
      }
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  void _adicionarExercicio(String exercicioId) {
    setState(() {
      _exercicios.add(ExercicioTreino(
        exercicioId: exercicioId,
        series: [const Serie(id: 's1', numero: 1, cargas: 0, repeticoes: 12)],
        descanso: _descansoPadrao,
      ));
    });
  }

  void _removerExercicio(int index) {
    setState(() => _exercicios.removeAt(index));
  }

  void _adicionarSerie(int exIndex) {
    setState(() {
      final ex = _exercicios[exIndex];
      final novaSerie = Serie(
        id: 's${ex.series.length + 1}',
        numero: ex.series.length + 1,
        cargas: 0,
        repeticoes: 12,
      );
      _exercicios[exIndex] = ExercicioTreino(
        exercicioId: ex.exercicioId,
        series: [...ex.series, novaSerie],
        descanso: ex.descanso,
      );
    });
  }

  void _removerSerie(int exIndex) {
    setState(() {
      final ex = _exercicios[exIndex];
      if (ex.series.length <= 1) return;
      _exercicios[exIndex] = ExercicioTreino(
        exercicioId: ex.exercicioId,
        series: ex.series.sublist(0, ex.series.length - 1),
        descanso: ex.descanso,
      );
    });
  }

  void _atualizarDescansoExercicio(int exIndex, int segundos) {
    setState(() {
      final ex = _exercicios[exIndex];
      _exercicios[exIndex] = ExercicioTreino(
        exercicioId: ex.exercicioId,
        series: ex.series,
        descanso: segundos,
      );
    });
  }

  Future<void> _salvar() async {
    if (_nomeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Digite o nome do treino')),
      );
      return;
    }
    if (_exercicios.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicione pelo menos um exercício')),
      );
      return;
    }

    final notifier = ref.read(treinosProvider.notifier);

    if (widget.editId != null) {
      final treino = Treino(
        id: widget.editId!,
        nome: _nomeController.text.trim(),
        descricao: _descricaoController.text.trim(),
        diaSemana: _diaSemana.isEmpty ? null : _diaSemana,
        exercicios: _exercicios,
        criadoEm: _criadoEmOriginal ?? DateTime.now().toIso8601String(),
      );
      await notifier.atualizarTreino(treino);
    } else {
      await notifier.criarTreino(
        _nomeController.text.trim(),
        _descricaoController.text.trim(),
        _diaSemana.isEmpty ? null : _diaSemana,
      );
      final novoId = ref.read(treinosProvider).last.id;
      for (final ex in _exercicios) {
        await notifier.adicionarExercicio(novoId, ex);
      }
    }

    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final exercicios = ref.watch(exerciciosProvider);

    return Scaffold(
      appBar: AppBar(title: Text(widget.editId != null ? 'Editar Treino' : 'Criar Treino')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('NOME DO TREINO'),
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(hintText: 'Ex: Treino A - Peito e Tríceps'),
            ),
            const SizedBox(height: 16),
            _label('DESCRIÇÃO (OPCIONAL)'),
            TextField(
              controller: _descricaoController,
              decoration: const InputDecoration(hintText: 'Descreva o treino...'),
            ),
            const SizedBox(height: 16),
            _label('DIA DA SEMANA'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _diasSemana.map((dia) {
                final ativo = _diaSemana.contains(dia);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      ativo ? _diaSemana.remove(dia) : _diaSemana.add(dia);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: ativo ? AppColors.primaria : AppColors.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: ativo ? AppColors.primaria : AppColors.divider),
                    ),
                    child: Text(dia.substring(0, 3),
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: ativo ? Colors.white : AppColors.textSecondary)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _label('DESCANSO PADRÃO'),
            Row(
              children: [
                _circleButton(Icons.remove, () {
                  setState(() {
                    if (_descansoPadrao > 15) _descansoPadrao -= 15;
                  });
                }),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => _editarDescansoPadrao(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primaria),
                    ),
                    child: Text('$_descansoPadrao seg',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaria)),
                  ),
                ),
                const SizedBox(width: 12),
                _circleButton(Icons.add, () {
                  setState(() => _descansoPadrao += 15);
                }),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _label('EXERCÍCIOS (${_exercicios.length})'),
                ElevatedButton.icon(
                  onPressed: () async {
                    final result = await context.push<List<String>>('/selecionar-exercicio');
                    if (result != null && result.isNotEmpty) {
                      for (final id in result) {
                        _adicionarExercicio(id);
                      }
                    }
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Adicionar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaria,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._exercicios.asMap().entries.map((entry) {
              final idx = entry.key;
              final ex = entry.value;
              final info = exercicios.where((e) => e.id == ex.exercicioId).firstOrNull;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(info?.nome ?? ex.exercicioId,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              Text(info?.musculo ?? '',
                                  style: TextStyle(fontSize: 12, color: AppColors.primaria)),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => _removerExercicio(idx),
                          icon: const Icon(Icons.cancel, color: AppColors.erro, size: 24),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${ex.series.length} séries',
                            style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => _editarDescansoExercicio(idx),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2A2A4A),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text('${ex.descanso}s',
                                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _circleButton(Icons.remove, () => _removerSerie(idx)),
                            const SizedBox(width: 4),
                            _circleButton(Icons.add, () => _adicionarSerie(idx)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
        color: AppColors.fundo,
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _salvar,
            icon: const Icon(Icons.check_circle),
            label: Text(widget.editId != null ? 'Salvar Alterações' : 'Criar Treino'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.sucesso,
              padding: const EdgeInsets.all(18),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _editarDescansoPadrao() async {
    final controller = TextEditingController(text: _descansoPadrao.toString());
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Descanso Padrão'),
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
    if (result != null && result >= 0) {
      setState(() => _descansoPadrao = result);
    }
  }

  Future<void> _editarDescansoExercicio(int exIndex) async {
    final controller = TextEditingController(text: _exercicios[exIndex].descanso.toString());
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Descanso deste exercício'),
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
    if (result != null && result >= 0) {
      _atualizarDescansoExercicio(exIndex, result);
    }
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: TextStyle(
                fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textSecondary, letterSpacing: 1)),
      );

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A4A),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, size: 18, color: AppColors.textSecondary),
      ),
    );
  }
}
