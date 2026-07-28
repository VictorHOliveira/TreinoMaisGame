import 'dart:developer';
import 'package:treino_mais/services/firestore_service.dart';
import 'package:treino_mais/services/storage_service.dart';

class CloudSync {
  static final CloudSync _instance = CloudSync._();
  CloudSync._();
  factory CloudSync() => _instance;

  static String? _uid;
  final _firestore = FirestoreService();
  final _hive = StorageService();

  String? get uid => _uid;
  bool get isReady => _uid != null;

  void setUid(String? uid) {
    _uid = uid;
  }

  void _fireAndForget(String label, Future<void> Function(String uid) fn) {
    final current = _uid;
    if (current == null) return;
    fn(current).catchError((e) {
      log('CloudSync[$label] error: $e');
    });
  }

  void saveTreinos(List<Map<String, dynamic>> treinos) =>
      _fireAndForget('treinos', (uid) => _firestore.saveTreinos(uid, treinos));

  void saveHistoricoEntry(Map<String, dynamic> entry) =>
      _fireAndForget('historico', (uid) => _firestore.saveHistorico(uid, entry));

  void saveHistoricoList(List<Map<String, dynamic>> entries) =>
      _fireAndForget('historicoList', (uid) => _firestore.saveHistoricoList(uid, entries));

  void savePerfil(Map<String, dynamic> perfil) =>
      _fireAndForget('perfil', (uid) => _firestore.savePerfil(uid, perfil));

  void saveGamificacao(Map<String, dynamic> data) =>
      _fireAndForget('gamificacao', (uid) => _firestore.saveGamificacao(uid, data));

  void saveRecordes(Map<String, dynamic> data) =>
      _fireAndForget('recordes', (uid) => _firestore.saveRecordes(uid, data));

  void saveMedidas(List<Map<String, dynamic>> medidas) =>
      _fireAndForget('medidas', (uid) => _firestore.saveMedidas(uid, medidas));

  void saveAgua(Map<String, dynamic> data) =>
      _fireAndForget('agua', (uid) => _firestore.saveAgua(uid, data));

  void saveAguaConfig(Map<String, dynamic> config) =>
      _fireAndForget('aguaConfig', (uid) async {
        await _firestore.saveData(uid, 'agua', 'config', config);
      });

  void saveCardio(List<Map<String, dynamic>> cardio) =>
      _fireAndForget('cardio', (uid) => _firestore.saveCardio(uid, cardio));

  void saveMissoes(Map<String, dynamic> data) =>
      _fireAndForget('missoes', (uid) => _firestore.saveMissoes(uid, data));

  void saveBatalha(Map<String, dynamic> data) =>
      _fireAndForget('batalha', (uid) => _firestore.saveBatalha(uid, data));

  void saveLoja(Map<String, dynamic> data) =>
      _fireAndForget('loja', (uid) => _firestore.saveLoja(uid, data));

  void savePowerUps(List<Map<String, dynamic>> powerUps) =>
      _fireAndForget('powerups', (uid) async {
        await _firestore.saveData(uid, 'loja', 'powerups', {'items': powerUps});
      });

  void saveExerciciosCustom(List<Map<String, dynamic>> exercicios) =>
      _fireAndForget('exercicios', (uid) async {
        await _firestore.saveData(uid, 'exercicios', 'custom', {'items': exercicios});
      });

  void saveTheme(String themeId) =>
      _fireAndForget('theme', (uid) async {
        await _firestore.saveData(uid, 'config', 'theme', {'id': themeId});
      });

  void saveSound(String soundId) =>
      _fireAndForget('sound', (uid) async {
        await _firestore.saveData(uid, 'config', 'sound', {'id': soundId});
      });

  Future<void> loadAll() async {
    final uid = _uid;
    if (uid == null) return;

    try {
      final userDoc = await _firestore.getUserDoc(uid);

      final treinos = await _firestore.getTreinos(uid);
      if (treinos.isNotEmpty) await _hive.saveTreinos(treinos);

      final historicoData = userDoc?['historico'];
      if (historicoData is List && historicoData.isNotEmpty) {
        await _hive.saveHistorico(historicoData.cast<Map<String, dynamic>>());
      }

      final perfilData = userDoc?['perfil'];
      if (perfilData != null) await _hive.savePerfil(perfilData as Map<String, dynamic>);

      final gamificacaoData = userDoc?['gamificacao'];
      if (gamificacaoData != null) await _hive.saveGamificacao(gamificacaoData as Map<String, dynamic>);

      final recordesData = userDoc?['recordes'];
      if (recordesData != null) await _hive.saveRecordes(recordesData as Map<String, dynamic>);

      final medidasData = userDoc?['medidas'];
      if (medidasData is List && medidasData.isNotEmpty) {
        await _hive.saveMedidas(medidasData.cast<Map<String, dynamic>>());
      }

      final aguaData = userDoc?['agua'];
      if (aguaData != null) await _hive.saveAgua(aguaData as Map<String, dynamic>);

      final cardioData = userDoc?['cardio'];
      if (cardioData is List && cardioData.isNotEmpty) {
        await _hive.saveCardio(cardioData.cast<Map<String, dynamic>>());
      }

      final missoesData = userDoc?['missoes'];
      if (missoesData != null) await _hive.saveMissoes(missoesData as Map<String, dynamic>);

      final batalhaData = userDoc?['batalha'];
      if (batalhaData != null) await _hive.saveBatalha(batalhaData as Map<String, dynamic>);

      final lojaData = userDoc?['loja'];
      if (lojaData != null) await _hive.saveLoja(lojaData as Map<String, dynamic>);

      final exerciciosCustomData = await _firestore.getData(uid, 'exercicios', 'custom');
      if (exerciciosCustomData != null) {
        final list = (exerciciosCustomData['items'] as List?)?.cast<Map<String, dynamic>>() ?? [];
        if (list.isNotEmpty) await _hive.saveExerciciosCustom(list);
      }

      final themeData = await _firestore.getData(uid, 'config', 'theme');
      if (themeData != null && themeData['id'] != null) {
        await _hive.saveTheme(themeData['id'] as String);
      }

      final soundData = await _firestore.getData(uid, 'config', 'sound');
      if (soundData != null && soundData['id'] != null) {
        await _hive.saveSound(soundData['id'] as String);
      }

      log('CloudSync: loadAll complete for $uid');
    } catch (e) {
      log('CloudSync: loadAll error: $e');
    }
  }

  Future<void> clearAll() async {
    final uid = _uid;
    if (uid == null) return;

    try {
      await _firestore.clearAllUserData(uid);
      log('CloudSync: clearAll complete for $uid');
    } catch (e) {
      log('CloudSync: clearAll error: $e');
    }
  }
}
