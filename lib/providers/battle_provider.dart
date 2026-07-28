import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:treino_mais/models/gamification.dart';
import 'package:treino_mais/models/battle.dart';
import 'package:treino_mais/engine/battle_engine.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';

final progressaoProvider = StateNotifierProvider<ProgressaoNotifier, ProgressaoJornada>((ref) {
  return ProgressaoNotifier();
});

class ProgressaoNotifier extends StateNotifier<ProgressaoJornada> {
  ProgressaoNotifier() : super(const ProgressaoJornada()) {
    _carregar();
  }

  void _carregar() {
    final data = StorageService().getBatalha();
    if (data != null) {
      state = ProgressaoJornada.fromJson(data);
    }
  }

  ({Personagem personagem, ResultadoBatalha resultado}) executarBatalha(
    Personagem personagem,
  ) {
    final biomaAtual = obterBiomaAtual(state);

    final resultado = simularBatalha(
      inicializarHp(personagem),
      biomaAtual,
      state.missoesCompletas,
      biomaAtual.totalMissoes,
    );

    final result = aplicarRecompensasBatalha(resultado, personagem, state);
    state = result.progressao;
    _salvar();
    _salvarPersonagem(result.personagem);

    return (personagem: result.personagem, resultado: resultado);
  }

  Future<void> _salvar() async {
    final data = state.toJson();
    await StorageService().saveBatalha(data);
    CloudSync().saveBatalha(data);
  }

  Future<void> _salvarPersonagem(Personagem p) async {
    final data = p.toJson();
    await StorageService().saveGamificacao(data);
    CloudSync().saveGamificacao(data);
  }
}
