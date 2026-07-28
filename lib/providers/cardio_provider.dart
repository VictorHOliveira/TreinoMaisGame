import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:treino_mais/models/perfil.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';

const _uuid = Uuid();

final cardioProvider = StateNotifierProvider<CardioNotifier, List<CardioEntry>>((ref) {
  return CardioNotifier();
});

class CardioNotifier extends StateNotifier<List<CardioEntry>> {
  CardioNotifier() : super([]) {
    _carregar();
  }

  void _carregar() {
    final data = StorageService().getCardio();
    state = data.map((json) => CardioEntry.fromJson(json)).toList();
  }

  Future<void> adicionar({
    required TipoCardio tipo,
    required int duracaoMinutos,
    required int calorias,
    double? distanciaKm,
    String? tipoOutro,
    String? observacao,
  }) async {
    final entry = CardioEntry(
      id: _uuid.v4(),
      data: _hoje(),
      tipo: tipo,
      tipoOutro: tipoOutro,
      duracaoMinutos: duracaoMinutos,
      calorias: calorias,
      distanciaKm: distanciaKm,
      observacao: observacao,
      timestamp: DateTime.now().toIso8601String(),
    );
    state = [...state, entry];
    await _salvar();
  }

  Future<void> remover(String id) async {
    state = state.where((e) => e.id != id).toList();
    await _salvar();
  }

  List<CardioEntry> obterPorData(String data) {
    return state.where((e) => e.data == data).toList();
  }

  List<CardioEntry> obterPorSemana() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startStr = _formatar(startOfWeek);
    final endStr = _formatar(now);
    return state.where((e) => e.data.compareTo(startStr) >= 0 && e.data.compareTo(endStr) <= 0).toList();
  }

  int minutosHoje() {
    final today = _hoje();
    return state.where((e) => e.data == today).fold(0, (sum, e) => sum + e.duracaoMinutos);
  }

  int minutosSemana() {
    return obterPorSemana().fold(0, (sum, e) => sum + e.duracaoMinutos);
  }

  Future<void> _salvar() async {
    final data = state.map((e) => e.toJson()).toList();
    await StorageService().saveCardio(data);
    CloudSync().saveCardio(data);
  }

  String _hoje() => _formatar(DateTime.now());

  String _formatar(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}
