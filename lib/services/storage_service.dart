import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static const String _treinosBox = 'treinos';
  static const String _historicoBox = 'historico';
  static const String _perfilBox = 'perfil';
  static const String _recordesBox = 'recordes';
  static const String _medidasBox = 'medidas';
  static const String _aguaBox = 'agua';
  static const String _cardioBox = 'cardio';
  static const String _gamificacaoBox = 'gamificacao';
  static const String _missoesBox = 'missoes';
  static const String _lojaBox = 'loja';
  static const String _batalhaBox = 'batalha';
  static const String _exerciciosBox = 'exercicios';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_treinosBox);
    await Hive.openBox(_historicoBox);
    await Hive.openBox(_perfilBox);
    await Hive.openBox(_recordesBox);
    await Hive.openBox(_medidasBox);
    await Hive.openBox(_aguaBox);
    await Hive.openBox(_cardioBox);
    await Hive.openBox(_gamificacaoBox);
    await Hive.openBox(_missoesBox);
    await Hive.openBox(_lojaBox);
    await Hive.openBox(_batalhaBox);
    await Hive.openBox(_exerciciosBox);
  }

  Box _box(String name) => Hive.box(name);

  // Generic operations
  Future<void> save(String boxName, String key, Map<String, dynamic> data) async {
    await _box(boxName).put(key, jsonEncode(data));
  }

  Map<String, dynamic>? get(String boxName, String key) {
    final raw = _box(boxName).get(key);
    if (raw == null) return null;
    return jsonDecode(raw as String) as Map<String, dynamic>;
  }

  Future<void> delete(String boxName, String key) async {
    await _box(boxName).delete(key);
  }

  List<Map<String, dynamic>> getAll(String boxName) {
    return _box(boxName).values
        .map((e) => jsonDecode(e as String) as Map<String, dynamic>)
        .toList();
  }

  Future<void> saveList(String boxName, String key, List<Map<String, dynamic>> data) async {
    await _box(boxName).put(key, jsonEncode(data));
  }

  List<Map<String, dynamic>> getList(String boxName, String key) {
    final raw = _box(boxName).get(key);
    if (raw == null) return [];
    return (jsonDecode(raw as String) as List)
        .map((e) => e as Map<String, dynamic>)
        .toList();
  }

  // Typed helpers
  Future<void> saveTreinos(List<Map<String, dynamic>> treinos) =>
      saveList(_treinosBox, 'all', treinos);
  List<Map<String, dynamic>> getTreinos() => getList(_treinosBox, 'all');

  Future<void> saveHistorico(List<Map<String, dynamic>> historico) =>
      saveList(_historicoBox, 'all', historico);
  List<Map<String, dynamic>> getHistorico() => getList(_historicoBox, 'all');

  Future<void> savePerfil(Map<String, dynamic> perfil) =>
      save(_perfilBox, 'current', perfil);
  Map<String, dynamic>? getPerfil() => get(_perfilBox, 'current');

  Future<void> saveRecordes(Map<String, dynamic> recordes) =>
      save(_recordesBox, 'all', recordes);
  Map<String, dynamic>? getRecordes() => get(_recordesBox, 'all');

  Future<void> saveMedidas(List<Map<String, dynamic>> medidas) =>
      saveList(_medidasBox, 'all', medidas);
  List<Map<String, dynamic>> getMedidas() => getList(_medidasBox, 'all');

  Future<void> saveAgua(Map<String, dynamic> agua) =>
      save(_aguaBox, 'current', agua);
  Map<String, dynamic>? getAgua() => get(_aguaBox, 'current');

  Future<void> saveAguaConfig(Map<String, dynamic> config) =>
      save(_aguaBox, 'config', config);
  Map<String, dynamic>? getAguaConfig() => get(_aguaBox, 'config');

  Future<void> saveAguaHistoricoDia(String data, int copos) async {
    final key = 'historico';
    final existing = _box(_aguaBox).get(key);
    Map<String, dynamic> map = {};
    if (existing != null) {
      map = Map<String, dynamic>.from(jsonDecode(existing as String));
    }
    map[data] = copos;
    await _box(_aguaBox).put(key, jsonEncode(map));
  }

  Map<String, int> getAguaHistorico() {
    final raw = _box(_aguaBox).get('historico');
    if (raw == null) return {};
    final decoded = jsonDecode(raw as String);
    return Map<String, int>.from(
      (decoded as Map).map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
    );
  }

  Future<void> saveCardio(List<Map<String, dynamic>> cardio) =>
      saveList(_cardioBox, 'all', cardio);
  List<Map<String, dynamic>> getCardio() => getList(_cardioBox, 'all');

  Future<void> saveGamificacao(Map<String, dynamic> data) =>
      save(_gamificacaoBox, 'personagem', data);
  Map<String, dynamic>? getGamificacao() => get(_gamificacaoBox, 'personagem');

  Future<void> saveMissoes(Map<String, dynamic> data) =>
      save(_missoesBox, 'estado', data);
  Map<String, dynamic>? getMissoes() => get(_missoesBox, 'estado');

  Future<void> saveLoja(Map<String, dynamic> data) =>
      save(_lojaBox, 'inventario', data);
  Map<String, dynamic>? getLoja() => get(_lojaBox, 'inventario');

  Future<void> savePowerUps(List<Map<String, dynamic>> powerUps) =>
      saveList(_lojaBox, 'powerups', powerUps);
  List<Map<String, dynamic>> getPowerUps() => getList(_lojaBox, 'powerups');

  Future<void> saveBatalha(Map<String, dynamic> data) =>
      save(_batalhaBox, 'progressao', data);
  Map<String, dynamic>? getBatalha() => get(_batalhaBox, 'progressao');

  Future<void> saveExerciciosCustom(List<Map<String, dynamic>> exercicios) =>
      saveList(_exerciciosBox, 'custom', exercicios);
  List<Map<String, dynamic>> getExerciciosCustom() => getList(_exerciciosBox, 'custom');

  Future<void> saveTheme(String themeId) =>
      save(_perfilBox, 'theme', {'id': themeId});
  String? getTheme() => get(_perfilBox, 'theme')?['id'] as String?;

  Future<void> saveSound(String soundId) =>
      save(_perfilBox, 'sound', {'id': soundId});
  String? getSound() => get(_perfilBox, 'sound')?['id'] as String?;

  Future<void> saveGamificacaoAtiva(bool ativa) =>
      save(_perfilBox, 'gamificacao_ativa', {'ativa': ativa});
  bool getGamificacaoAtiva() =>
      get(_perfilBox, 'gamificacao_ativa')?['ativa'] as bool? ?? true;

  Future<void> saveGraficosFiltros(Map<String, dynamic> data) =>
      save(_perfilBox, 'graficos_filtros', data);
  Map<String, dynamic>? getGraficosFiltros() =>
      get(_perfilBox, 'graficos_filtros');

  Future<void> limparTudo() async {
    for (final boxName in [
      _treinosBox, _historicoBox, _perfilBox, _recordesBox,
      _medidasBox, _aguaBox, _cardioBox, _gamificacaoBox,
      _missoesBox, _lojaBox, _batalhaBox, _exerciciosBox,
    ]) {
      await _box(boxName).clear();
    }
  }
}
