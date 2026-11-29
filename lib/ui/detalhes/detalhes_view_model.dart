import 'package:flutter/foundation.dart';

import '../../data/repositories/favoritos_repository.dart';
import '../../data/services/defesa_civil_api_service.dart';
import '../../domain/models/estacao.dart';
import '../../domain/models/historico_ponto.dart';

class DetalhesViewModel extends ChangeNotifier {
  final Estacao estacao;
  final DefesaCivilApiService _apiService = DefesaCivilApiService();

  bool isFavorito = false;
  String periodoSelecionado = '24h'; // '24h', '48h', '7 dias'
  bool carregandoHistorico = false;
  String? erroHistorico;
  List<HistoricoPonto> pontosHistorico = [];
  int _requisicaoHistorico = 0;
  bool _disposed = false;

  DetalhesViewModel(this.estacao) {
    _carregarFavorito();
    _carregarHistorico();
  }

  Future<void> _carregarFavorito() async {
    try {
      final favoritos = await FavoritosRepository.carregarFavoritos();
      isFavorito = favoritos.contains(estacao.id);
      _notificarAlteracao();
    } catch (error) {
      debugPrint(
        'Não foi possível carregar o favorito da estação ${estacao.id}: $error',
      );
    }
  }

  Future<void> alternarFavorito() async {
    try {
      final novosFavoritos = await FavoritosRepository.alternarFavorito(
        estacao.id,
      );
      isFavorito = novosFavoritos.contains(estacao.id);
      _notificarAlteracao();
    } catch (error) {
      debugPrint(
        'Não foi possível atualizar o favorito da estação ${estacao.id}: $error',
      );
    }
  }

  void mudarPeriodo(String periodo) {
    if (periodoSelecionado == periodo) return;
    periodoSelecionado = periodo;
    _notificarAlteracao();
    _carregarHistorico(); // Executa chamada de rede ao trocar o período (requisito do PDF)
  }

  Future<void> recarregarHistorico() => _carregarHistorico();

  Future<void> _carregarHistorico() async {
    final requisicao = ++_requisicaoHistorico;
    carregandoHistorico = true;
    erroHistorico = null;
    _notificarAlteracao();

    try {
      final pontos = await _apiService.buscarHistoricoEstacao(
        estacao.id,
        periodoSelecionado,
      );
      if (requisicao != _requisicaoHistorico) return;
      pontosHistorico = pontos;
    } catch (error) {
      if (requisicao != _requisicaoHistorico) return;
      erroHistorico =
          'Não foi possível consultar o histórico desta estação. '
          'Detalhe técnico: $error';
      debugPrint(
        'Falha ao carregar o histórico da estação ${estacao.id}: $error',
      );
    } finally {
      if (requisicao == _requisicaoHistorico) {
        carregandoHistorico = false;
        _notificarAlteracao();
      }
    }
  }

  void _notificarAlteracao() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
