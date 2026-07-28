import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';

const _uuid = Uuid();

final treinosProvider = StateNotifierProvider<TreinosNotifier, List<Treino>>((ref) {
  return TreinosNotifier();
});

final historicoProvider = StateNotifierProvider<HistoricoNotifier, List<TreinoCompleto>>((ref) {
  return HistoricoNotifier();
});

class TreinosNotifier extends StateNotifier<List<Treino>> {
  TreinosNotifier() : super([]) {
    _carregar();
  }

  void _carregar() {
    final data = StorageService().getTreinos();
    state = data.map((json) => Treino.fromJson(json)).toList();
  }

  Future<void> criarTreino(String nome, String descricao, List<String>? diaSemana) async {
    final treino = Treino(
      id: _uuid.v4(),
      nome: nome,
      descricao: descricao,
      diaSemana: diaSemana,
      exercicios: [],
      criadoEm: DateTime.now().toIso8601String(),
    );
    state = [...state, treino];
    await _salvar();
  }

  Future<void> atualizarTreino(Treino treino) async {
    state = state.map((t) => t.id == treino.id ? treino : t).toList();
    await _salvar();
  }

  Future<void> adicionarTreino(Treino treino) async {
    final exists = state.any((t) => t.id == treino.id);
    if (exists) {
      await atualizarTreino(treino);
    } else {
      state = [...state, treino];
      await _salvar();
    }
  }

  Future<void> removerTreino(String id) async {
    state = state.where((t) => t.id != id).toList();
    await _salvar();
  }

  Future<void> adicionarExercicio(String treinoId, ExercicioTreino exercicio) async {
    state = state.map((t) {
      if (t.id != treinoId) return t;
      return Treino(
        id: t.id,
        nome: t.nome,
        descricao: t.descricao,
        diaSemana: t.diaSemana,
        exercicios: [...t.exercicios, exercicio],
        criadoEm: t.criadoEm,
      );
    }).toList();
    await _salvar();
  }

  Future<void> removerExercicio(String treinoId, String exercicioId) async {
    state = state.map((t) {
      if (t.id != treinoId) return t;
      return Treino(
        id: t.id,
        nome: t.nome,
        descricao: t.descricao,
        diaSemana: t.diaSemana,
        exercicios: t.exercicios.where((e) => e.exercicioId != exercicioId).toList(),
        criadoEm: t.criadoEm,
      );
    }).toList();
    await _salvar();
  }

  Treino? obterPorId(String id) {
    try {
      return state.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> _salvar() async {
    final data = state.map((t) => t.toJson()).toList();
    await StorageService().saveTreinos(data);
    CloudSync().saveTreinos(data);
  }
}

class HistoricoNotifier extends StateNotifier<List<TreinoCompleto>> {
  HistoricoNotifier() : super([]) {
    _carregar();
  }

  void _carregar() {
    final data = StorageService().getHistorico();
    state = data.map((json) => TreinoCompleto.fromJson(json)).toList();
  }

  List<TreinoCompleto> carregarLocal() => state;

  Future<void> adicionarTreino(TreinoCompleto treino) async {
    state = [...state, treino];
    await _salvar();
  }

  Future<void> removerTreino(int index) async {
    state = [
      for (int i = 0; i < state.length; i++)
        if (i != index) state[i],
    ];
    await _salvar();
  }

  Future<void> salvar({
    required Treino? treino,
    required int duracao,
    required List<Map<String, dynamic>> exercicios,
  }) async {
    if (treino == null) return;
    final completo = TreinoCompleto(
      treino: treino,
      dataExecucao: DateTime.now().toIso8601String(),
      duracao: duracao,
      exercicios: exercicios
          .map((ex) => TreinoExercicioExecucao(
                exercicioId: ex['exercicioId'] as String,
                series: (ex['series'] as List)
                    .map((s) => SerieResultado(
                          cargas: (s['cargas'] as num).toDouble(),
                          repeticoes: s['repeticoes'] as int,
                        ))
                    .toList(),
              ))
          .toList(),
    );
    await adicionarTreino(completo);
  }

  List<TreinoCompleto> obterPorData(String data) {
    return state.where((t) => t.dataExecucao.startsWith(data)).toList();
  }

  List<String> obterDatasComTreino() {
    return state.map((t) => t.dataExecucao.split('T')[0]).toSet().toList();
  }

  int volumeTotalSemana(String segunda, String domingo) {
    return state
        .where((t) {
          final data = t.dataExecucao.split('T')[0];
          return data.compareTo(segunda) >= 0 && data.compareTo(domingo) <= 0;
        })
        .fold(0, (sum, t) {
      int vol = 0;
      for (final ex in t.exercicios) {
        for (final s in ex.series) {
          vol += (s.cargas * s.repeticoes).round();
        }
      }
      return sum + vol;
    });
  }

  Future<void> _salvar() async {
    final data = state.map((t) => t.toJson()).toList();
    await StorageService().saveHistorico(data);
    CloudSync().saveHistoricoList(data);
  }
}
