import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/services/defesa_civil_api_service.dart';
import '../../domain/models/estacao.dart';

class DetalhesViewModel extends ChangeNotifier {
  final Estacao estacao;
  final DefesaCivilApiService _apiService = DefesaCivilApiService();

  bool isFavorito = false;
  String periodoSelecionado = '24h'; // '24h', '48h', '7 dias'
  bool carregandoHistorico = false;
  String? erroHistorico;
  Map<String, dynamic>? dadosHistoricoBrutos;

  DetalhesViewModel(this.estacao) {
    _carregarFavorito();
    _carregarHistorico();
  }

  Future<void> _carregarFavorito() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritos = prefs.getStringList('favoritos_estacoes') ?? [];
      isFavorito = favoritos.contains(estacao.id);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> alternarFavorito() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritos = prefs.getStringList('favoritos_estacoes') ?? [];

      if (isFavorito) {
        favoritos.remove(estacao.id);
        isFavorito = false;
      } else {
        favoritos.add(estacao.id);
        isFavorito = true;
      }

      await prefs.setStringList('favoritos_estacoes', favoritos);
      notifyListeners();
    } catch (_) {}
  }

  void mudarPeriodo(String periodo) {
    if (periodoSelecionado == periodo) return;
    periodoSelecionado = periodo;
    notifyListeners();
    _carregarHistorico(); // Executa chamada de rede ao trocar o período (requisito do PDF)
  }

  Future<void> _carregarHistorico() async {
    carregandoHistorico = true;
    erroHistorico = null;
    notifyListeners();

    try {
      // Chamada real de rede à API GraphQL ao abrir e ao trocar o período
      dadosHistoricoBrutos = await _apiService.buscarHistoricoEstacao(estacao.id, periodoSelecionado);
      carregandoHistorico = false;
    } catch (e) {
      erroHistorico = 'Não foi possível carregar o histórico.';
      carregandoHistorico = false;
    }
    notifyListeners();
  }
}
