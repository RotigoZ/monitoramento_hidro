import 'package:shared_preferences/shared_preferences.dart';

class FavoritosRepository {
  static const String _key = 'favoritos_estacoes';

  static Future<List<String>> carregarFavoritos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_key) ?? [];
    } catch (_) {
      return [];
    }
  }

  static Future<bool> isFavorito(String id) async {
    final favoritos = await carregarFavoritos();
    return favoritos.contains(id);
  }

  static Future<List<String>> alternarFavorito(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritos = prefs.getStringList(_key) ?? [];
      if (favoritos.contains(id)) {
        favoritos.remove(id);
      } else {
        favoritos.add(id);
      }
      await prefs.setStringList(_key, favoritos);
      return favoritos;
    } catch (_) {
      return [];
    }
  }
}
