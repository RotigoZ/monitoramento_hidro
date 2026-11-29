import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritosRepository {
  static const String _key = 'favoritos_estacoes';
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static String? _deviceIdCache;

  static Future<String> _getDeviceId() async {
    if (_deviceIdCache != null) return _deviceIdCache!;
    try {
      final prefs = await SharedPreferences.getInstance();
      String? id = prefs.getString('device_unique_id');
      if (id == null) {
        id = 'dispositivo_${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecond % 10000}';
        await prefs.setString('device_unique_id', id);
      }
      _deviceIdCache = id;
      return id;
    } catch (_) {
      return 'dispositivo_padrao';
    }
  }

  static Future<List<String>> carregarFavoritos() async {
    final docId = await _getDeviceId();

    // 1. Tenta carregar os favoritos salvos na NUVEM (Firebase Firestore)
    try {
      final doc = await _firestore.collection('favoritos').doc(docId).get();
      if (doc.exists && doc.data() != null) {
        final listaNuvem = List<String>.from(doc.data()!['estacoes'] ?? []);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(_key, listaNuvem);
        return listaNuvem;
      }
    } catch (_) {}

    // 2. Fallback para cache local se offline
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_key) ?? [];
    } catch (_) {
      return [];
    }
  }

  static Future<List<String>> alternarFavorito(String id) async {
    final docId = await _getDeviceId();
    List<String> favoritos = [];

    try {
      final prefs = await SharedPreferences.getInstance();
      favoritos = prefs.getStringList(_key) ?? [];
      if (favoritos.contains(id)) {
        favoritos.remove(id);
      } else {
        favoritos.add(id);
      }
      await prefs.setStringList(_key, favoritos);
    } catch (_) {}

    // Sincroniza e grava a lista atualizada de favoritos na NUVEM (Firebase Firestore)
    try {
      await _firestore.collection('favoritos').doc(docId).set({
        'estacoes': favoritos,
        'ultima_sincronizacao': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}

    return favoritos;
  }
}
