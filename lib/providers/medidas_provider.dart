import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:treino_mais/models/perfil.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';

final medidasProvider = StateNotifierProvider<MedidasNotifier, List<MedidaCorporal>>((ref) {
  return MedidasNotifier();
});

final perfilProvider = StateNotifierProvider<PerfilNotifier, PerfilUsuario>((ref) {
  return PerfilNotifier();
});

class MedidasNotifier extends StateNotifier<List<MedidaCorporal>> {
  MedidasNotifier() : super([]) {
    _carregar();
  }

  void _carregar() {
    final data = StorageService().getMedidas();
    state = data.map((json) => MedidaCorporal.fromJson(json)).toList();
  }

  Future<void> adicionar(MedidaCorporal medida) async {
    state = [...state, medida];
    await _salvar();
  }

  Future<void> remover(String id) async {
    state = state.where((m) => m.id != id).toList();
    await _salvar();
  }

  MedidaCorporal? get ultima {
    if (state.isEmpty) return null;
    final sorted = [...state]..sort((a, b) => b.data.compareTo(a.data));
    return sorted.first;
  }

  List<MedidaCorporal> get ordenadoPorData {
    final sorted = [...state]..sort((a, b) => a.data.compareTo(b.data));
    return sorted;
  }

  Future<void> _salvar() async {
    final data = state.map((m) => m.toJson()).toList();
    await StorageService().saveMedidas(data);
    CloudSync().saveMedidas(data);
  }
}

class PerfilNotifier extends StateNotifier<PerfilUsuario> {
  PerfilNotifier() : super(const PerfilUsuario(nome: '', idade: '', altura: '', nivel: 'iniciante', objetivo: [], diasPorSemana: '3')) {
    _carregar();
  }

  void _carregar() {
    final data = StorageService().getPerfil();
    if (data != null) {
      state = PerfilUsuario.fromJson(data);
    }
  }

  Future<void> atualizar(PerfilUsuario perfil) async {
    state = perfil;
    await _salvar();
  }

  Future<void> _salvar() async {
    final data = state.toJson();
    await StorageService().savePerfil(data);
    CloudSync().savePerfil(data);
  }
}
