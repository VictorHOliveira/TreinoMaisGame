import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:treino_mais/models/gamification.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/engine/gamification_engine.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';

final gamificacaoProvider = StateNotifierProvider<GamificacaoNotifier, Personagem>((ref) {
  return GamificacaoNotifier();
});

class GamificacaoNotifier extends StateNotifier<Personagem> {
  GamificacaoNotifier() : super(Personagem.criarPadrao('default')) {
    _carregar();
  }

  int get xpTotal => state.xp;
  int get level => state.nivel;
  bool get levelUp => false;

  void _carregar() {
    final data = StorageService().getGamificacao();
    if (data != null) {
      state = Personagem.fromJson(data);
    }
  }

  ResultadoTreino processarTreinoComResultado(
    List<TreinoExercicioExecucao> exercicios,
    double pesoUsuario,
    int coposAguaHoje,
  ) {
    final resultado = processarTreinoEngine(state, exercicios, pesoUsuario, coposAguaHoje);
    state = atualizarPersonagemAposTreino(state, resultado);
    _salvar();
    return resultado;
  }

  Future<void> processarTreinoSimples(int duracao, int numExercicios) async {
    processarTreinoComResultado([], 70.0, 0);
    await _salvar();
  }

  Future<void> atualizarStreak() async {
    final hoje = DateTime.now().toIso8601String().split('T')[0];
    if (state.ultimoDiaTreino == hoje) return;

    final ultimo = state.ultimoDiaTreino != null
        ? DateTime.parse('${state.ultimoDiaTreino}T12:00:00')
        : null;
    final hojeDate = DateTime.parse('${hoje}T12:00:00');

    int streakNovo = state.streak;
    if (ultimo != null) {
      final diffDias = hojeDate.difference(ultimo).inDays;
      if (diffDias > 1) {
        streakNovo = 0;
      }
    }

    state = state.copyWith(streak: streakNovo);
    await _salvar();
  }

  bool distribuirPonto(String atributo) {
    final result = distribuirAtributo(state.atributos, atributo);
    if (result == null) return false;
    state = state.copyWith(atributos: result);
    _salvar();
    return true;
  }

  Future<void> adicionarMoedas(int amount) async {
    state = state.copyWith(moedas: state.moedas + amount);
    await _salvar();
  }

  Future<void> adicionarXp(int amount) async {
    int xpRestante = state.xp + amount;
    int nivelNovo = state.nivel;
    int xpProximoNivel = state.xpProximoNivel;

    while (xpRestante >= xpProximoNivel) {
      xpRestante -= xpProximoNivel;
      nivelNovo++;
      xpProximoNivel = Personagem.calcularXpProximoNivel(nivelNovo);
    }

    state = state.copyWith(
      xp: xpRestante,
      nivel: nivelNovo,
      xpProximoNivel: xpProximoNivel,
    );
    await _salvar();
  }

  Future<void> _salvar() async {
    final data = state.toJson();
    await StorageService().saveGamificacao(data);
    CloudSync().saveGamificacao(data);
  }
}
