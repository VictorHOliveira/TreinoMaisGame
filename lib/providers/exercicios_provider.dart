import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:treino_mais/app/theme.dart';
import 'package:treino_mais/models/treino.dart';
import 'package:treino_mais/services/storage_service.dart';
import 'package:treino_mais/services/cloud_sync.dart';

final exerciciosProvider = StateNotifierProvider<ExerciciosNotifier, List<Exercicio>>((ref) {
  return ExerciciosNotifier();
});

final exerciciosFiltroProvider = StateProvider<String>((ref) => '');

final exerciciosBuscaProvider = StateProvider<String>((ref) => '');

class ExerciciosNotifier extends StateNotifier<List<Exercicio>> {
  ExerciciosNotifier() : super([]) {
    _carregar();
  }

  List<Exercicio> _builtIn = [];

  Future<void> _carregar() async {
    final jsonStr = await rootBundle.loadString('assets/exercicios.json');
    final List<dynamic> jsonList = json.decode(jsonStr);
    _builtIn = jsonList.map((j) => Exercicio.fromJson(j)).toList();

    final customJson = StorageService().getExerciciosCustom();
    final custom = customJson.map((j) => Exercicio.fromJson(j)).toList();

    state = [..._builtIn, ...custom];
  }

  Exercicio? obterPorId(String id) {
    try {
      return state.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  Exercicio? obterPorNome(String nome) {
    try {
      return state.firstWhere((e) => e.nome == nome);
    } catch (_) {
      return null;
    }
  }

  List<Exercicio> filtrar({String? musculo, String? busca}) {
    return state.where((e) {
      if (musculo != null && musculo.isNotEmpty && e.musculo != musculo) return false;
      if (busca != null && busca.isNotEmpty) {
        final lower = busca.toLowerCase();
        return e.nome.toLowerCase().contains(lower) ||
            e.musculo.toLowerCase().contains(lower);
      }
      return true;
    }).toList();
  }

  List<String> obterGruposMusculares() {
    return state.map((e) => e.musculo).toSet().toList()..sort();
  }

  static Color corGrupoMuscular(String musculo) {
    return AppColors.muscleColors[musculo] ?? AppColors.primaria;
  }

  Future<void> criarExercicioPersonalizado({
    required String nome,
    required String musculo,
    required String descricao,
    String? equipamento,
    String? imageUrl,
  }) async {
    final exercicio = Exercicio(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      nome: nome,
      musculo: musculo,
      icone: 'fitness',
      corGrupo: '#6C63FF',
      descricao: descricao,
      equipamento: equipamento,
      personalizado: true,
      imageUrl: imageUrl,
    );
    state = [...state, exercicio];
    await _salvarCustom();
  }

  Future<void> editarExercicioPersonalizado({
    required String id,
    required String nome,
    required String musculo,
    required String descricao,
    String? equipamento,
    String? imageUrl,
  }) async {
    state = [
      for (final e in state)
        if (e.id == id)
          Exercicio(
            id: e.id,
            nome: nome,
            musculo: musculo,
            icone: e.icone,
            corGrupo: e.corGrupo,
            descricao: descricao,
            equipamento: equipamento,
            personalizado: true,
            imageUrl: imageUrl,
          )
        else
          e,
    ];
    await _salvarCustom();
  }

  Future<void> deletarExercicioPersonalizado(String id) async {
    state = state.where((e) => e.id != id).toList();
    await _salvarCustom();
  }

  Future<void> _salvarCustom() async {
    final custom = state.where((e) => e.personalizado == true).toList();
    final data = custom.map((e) => e.toJson()).toList();
    await StorageService().saveExerciciosCustom(data);
    CloudSync().saveExerciciosCustom(data);
  }
}
