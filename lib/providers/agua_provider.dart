import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:treino_mais/models/perfil.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';

final aguaConfigProvider = StateProvider<ConfigAgua>((ref) {
  final saved = StorageService().getAguaConfig();
  if (saved != null) return ConfigAgua.fromJson(saved);
  return const ConfigAgua();
});

final aguaDiariaProvider = StateNotifierProvider<AguaNotifier, RegistroAguaDiario>((ref) {
  return AguaNotifier();
});

class AguaNotifier extends StateNotifier<RegistroAguaDiario> {
  AguaNotifier() : super(RegistroAguaDiario(data: '', copos: [])) {
    _carregarHoje();
  }

  void _carregarHoje() {
    final today = _hoje();
    final data = StorageService().getAgua();
    if (data != null) {
      final registro = RegistroAguaDiario.fromJson(data);
      if (registro.data == today) {
        state = registro;
        return;
      }
      if (registro.copos.isNotEmpty) {
        StorageService().saveAguaHistoricoDia(registro.data, registro.copos.length);
      }
    }
    state = RegistroAguaDiario(data: today, copos: []);
  }

  Future<void> adicionarCopo(int ml) async {
    final copo = CopoAgua(
      timestamp: DateTime.now().toIso8601String(),
      ml: ml,
    );
    state = RegistroAguaDiario(
      data: state.data,
      copos: [...state.copos, copo],
    );
    await _salvar();
  }

  Future<void> removerUltimo() async {
    if (state.copos.isEmpty) return;
    state = RegistroAguaDiario(
      data: state.data,
      copos: state.copos.sublist(0, state.copos.length - 1),
    );
    await _salvar();
  }

  int get totalMl => state.totalMl;
  int get totalCopos => state.copos.length;

  int coposNaSemana() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startStr = _formatar(startOfWeek);
    final today = _hoje();

    int total = 0;
    final historico = StorageService().getAguaHistorico();
    for (final entry in historico.entries) {
      if (entry.key.compareTo(startStr) >= 0 && entry.key.compareTo(today) < 0) {
        total += entry.value;
      }
    }
    total += totalCopos;
    return total;
  }

  double progressoMeta(int metaMl) {
    if (metaMl <= 0) return 0;
    return (totalMl / metaMl).clamp(0.0, 1.0);
  }

  Future<void> _salvar() async {
    final data = state.toJson();
    await StorageService().saveAgua(data);
    CloudSync().saveAgua(data);
  }

  String _hoje() => _formatar(DateTime.now());

  String _formatar(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}
