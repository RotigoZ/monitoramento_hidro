import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritosRepository {
  static const String _key = 'favoritos_estacoes';
  static String? _deviceIdCache;
  static String? ultimoErroNuvem;

  static bool get firestoreInicializado => Firebase.apps.isNotEmpty;

  static Future<String> _getDeviceId() async {
    if (_deviceIdCache != null) return _deviceIdCache!;
    final prefs = await SharedPreferences.getInstance();
    var id = prefs.getString('device_unique_id');
    if (id == null) {
      id =
          'dispositivo_${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecond % 10000}';
      await prefs.setString('device_unique_id', id);
    }
    _deviceIdCache = id;
    return id;
  }

  static Future<List<String>> carregarFavoritos() async {
    final docId = await _getDeviceId();

    if (firestoreInicializado) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('favoritos')
            .doc(docId)
            .get();
        if (doc.exists && doc.data() != null) {
          final listaNuvem = List<String>.from(doc.data()!['estacoes'] ?? []);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setStringList(_key, listaNuvem);
          ultimoErroNuvem = null;
          return listaNuvem;
        }
        ultimoErroNuvem = null;
      } catch (error, stackTrace) {
        ultimoErroNuvem = 'Não foi possível sincronizar favoritos com a nuvem.';
        debugPrint('Falha ao carregar favoritos do Firestore: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    } else {
      ultimoErroNuvem = 'Firebase não configurado; favoritos estão salvos apenas neste dispositivo.';
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_key) ?? [];
    } catch (error, stackTrace) {
      debugPrint('Falha ao carregar favoritos locais: $error');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  static Future<List<String>> alternarFavorito(String id) async {
    final docId = await _getDeviceId();
    final prefs = await SharedPreferences.getInstance();
    final favoritos = prefs.getStringList(_key) ?? [];
    if (favoritos.contains(id)) {
      favoritos.remove(id);
    } else {
      favoritos.add(id);
    }
    await prefs.setStringList(_key, favoritos);

    if (!firestoreInicializado) {
      ultimoErroNuvem = 'Firebase não configurado; favoritos estão salvos apenas neste dispositivo.';
      return favoritos;
    }

    try {
      await FirebaseFirestore.instance.collection('favoritos').doc(docId).set({
        'estacoes': favoritos,
        'ultima_sincronizacao': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      ultimoErroNuvem = null;
    } catch (error, stackTrace) {
      ultimoErroNuvem = 'Não foi possível sincronizar favoritos com a nuvem.';
      debugPrint('Falha ao gravar favoritos no Firestore: $error');
      debugPrintStack(stackTrace: stackTrace);
    }

    return favoritos;
  }
}
