import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:treino_mais/models/gamification.dart';
import 'package:treino_mais/models/store.dart';
import 'package:treino_mais/engine/store_engine.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';

final inventarioProvider = StateNotifierProvider<InventarioNotifier, Inventario>((ref) {
  return InventarioNotifier();
});

final powerUpsAtivosProvider = StateNotifierProvider<PowerUpsNotifier, List<PowerUpAtivo>>((ref) {
  return PowerUpsNotifier();
});

class InventarioNotifier extends StateNotifier<Inventario> {
  InventarioNotifier() : super(const Inventario()) {
    _carregar();
  }

  void _carregar() {
    final data = StorageService().getLoja();
    if (data != null) {
      state = Inventario.fromJson(data);
    }
  }

  ResultadoCompra comprar(String itemId, Personagem personagem) {
    final resultado = comprarItem(itemId, personagem, state);
    if (resultado.sucesso) {
      state = resultado.inventario;
      _salvar();
    }
    return resultado;
  }

  bool itemPossuido(String itemId) {
    return state.itensComprados.any((i) => i.itemId == itemId);
  }

  Future<void> _salvar() async {
    final data = state.toJson();
    await StorageService().saveLoja(data);
    CloudSync().saveLoja(data);
  }
}

class PowerUpsNotifier extends StateNotifier<List<PowerUpAtivo>> {
  PowerUpsNotifier() : super([]) {
    _carregar();
  }

  void _carregar() {
    final data = StorageService().getPowerUps();
    state = data.map((json) => PowerUpAtivo.fromJson(json)).toList();
    _limparExpirados();
  }

  Future<void> ativar(String itemId) async {
    state = ativarPowerUp(itemId, state);
    await _salvar();
  }

  void _limparExpirados() {
    state = limparPowerUpsExpirados(state);
  }

  bool temAtivo(String tipo) => temPowerUpAtivo(tipo, state);

  Future<void> _salvar() async {
    final data = state.map((p) => p.toJson()).toList();
    await StorageService().savePowerUps(data);
    CloudSync().savePowerUps(data);
  }
}
