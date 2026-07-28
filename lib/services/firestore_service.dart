import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  Future<Map<String, dynamic>?> getUserDoc(String uid) async {
    final snap = await _userDoc(uid).get();
    return snap.data();
  }

  // Generic CRUD
  Future<void> saveData(String uid, String collection, String docId, Map<String, dynamic> data) async {
    await _userDoc(uid).collection(collection).doc(docId).set(data, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getData(String uid, String collection, String docId) async {
    final snap = await _userDoc(uid).collection(collection).doc(docId).get();
    return snap.data();
  }

  Future<void> deleteData(String uid, String collection, String docId) async {
    await _userDoc(uid).collection(collection).doc(docId).delete();
  }

  Future<List<Map<String, dynamic>>> getAllData(String uid, String collection) async {
    final snap = await _userDoc(uid).collection(collection).get();
    return snap.docs.map((d) => d.data()).toList();
  }

  // Typed helpers
  Future<void> saveTreinos(String uid, List<Map<String, dynamic>> treinos) async {
    final batch = _db.batch();
    final col = _userDoc(uid).collection('treinos');
    final existing = await col.get();
    for (final doc in existing.docs) {
      batch.delete(doc.reference);
    }
    for (final treino in treinos) {
      batch.set(col.doc(treino['id']), treino);
    }
    await batch.commit();
  }

  Future<List<Map<String, dynamic>>> getTreinos(String uid) async =>
      getAllData(uid, 'treinos');

  Future<void> saveHistorico(String uid, Map<String, dynamic> entry) async {
    await _userDoc(uid).collection('historico').doc(entry['dataExecucao']).set(entry);
  }

  Future<void> saveHistoricoList(String uid, List<Map<String, dynamic>> entries) async {
    await _userDoc(uid).set({'historico': entries}, SetOptions(merge: true));
  }

  Future<List<Map<String, dynamic>>> getHistorico(String uid) async =>
      getAllData(uid, 'historico');

  Future<void> savePerfil(String uid, Map<String, dynamic> perfil) async {
    await _userDoc(uid).set({'perfil': perfil}, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getPerfil(String uid) async {
    final snap = await _userDoc(uid).get();
    return snap.data()?['perfil'] as Map<String, dynamic>?;
  }

  Future<void> saveGamificacao(String uid, Map<String, dynamic> data) async {
    await _userDoc(uid).set({'gamificacao': data}, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getGamificacao(String uid) async {
    final snap = await _userDoc(uid).get();
    return snap.data()?['gamificacao'] as Map<String, dynamic>?;
  }

  Future<void> saveRecordes(String uid, Map<String, dynamic> recordes) async {
    await _userDoc(uid).set({'recordes': recordes}, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> getRecordes(String uid) async {
    final snap = await _userDoc(uid).get();
    return snap.data()?['recordes'] as Map<String, dynamic>?;
  }

  Future<void> saveMedidas(String uid, List<Map<String, dynamic>> medidas) async {
    await _userDoc(uid).set({'medidas': medidas}, SetOptions(merge: true));
  }

  Future<void> saveAgua(String uid, Map<String, dynamic> data) async {
    await _userDoc(uid).set({'agua': data}, SetOptions(merge: true));
  }

  Future<void> saveCardio(String uid, List<Map<String, dynamic>> cardio) async {
    await _userDoc(uid).set({'cardio': cardio}, SetOptions(merge: true));
  }

  Future<void> saveMissoes(String uid, Map<String, dynamic> data) async {
    await _userDoc(uid).set({'missoes': data}, SetOptions(merge: true));
  }

  Future<void> saveBatalha(String uid, Map<String, dynamic> data) async {
    await _userDoc(uid).set({'batalha': data}, SetOptions(merge: true));
  }

  Future<void> saveLoja(String uid, Map<String, dynamic> data) async {
    await _userDoc(uid).set({'loja': data}, SetOptions(merge: true));
  }

  Future<void> clearAllUserData(String uid) async {
    final batch = _db.batch();

    final treinosSnap = await _userDoc(uid).collection('treinos').get();
    for (final doc in treinosSnap.docs) {
      batch.delete(doc.reference);
    }

    final historicoSnap = await _userDoc(uid).collection('historico').get();
    for (final doc in historicoSnap.docs) {
      batch.delete(doc.reference);
    }

    batch.update(_userDoc(uid), {
      'perfil': FieldValue.delete(),
      'gamificacao': FieldValue.delete(),
      'recordes': FieldValue.delete(),
      'medidas': FieldValue.delete(),
      'agua': FieldValue.delete(),
      'cardio': FieldValue.delete(),
      'missoes': FieldValue.delete(),
      'batalha': FieldValue.delete(),
      'loja': FieldValue.delete(),
    });

    await batch.commit();
  }
}
