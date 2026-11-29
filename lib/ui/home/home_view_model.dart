import 'package:flutter/foundation.dart';

import '../../../data/repositories/estacao_repository.dart';
import '../../../data/repositories/favoritos_repository.dart';
import '../../../domain/models/estacao.dart';

class HomeViewModel extends ChangeNotifier {
  final EstacaoRepository _repository = EstacaoRepository();

  bool carregando = true;
  String? mensagemErro;
  List<Estacao> todasEstacoes = [];
  List<String> idsFavoritos = [];

  HomeViewModel() {
    carregarDados();
  }

  Future<void> carregarDados() async {
    carregando = true;
    mensagemErro = null;
    notifyListeners();

    try {
      idsFavoritos = await FavoritosRepository.carregarFavoritos();
      todasEstacoes = await _repository.buscarEstacoes();
      carregando = false;
    } catch (error, stackTrace) {
      debugPrint('Falha ao carregar os dados da tela inicial: $error');
      debugPrintStack(stackTrace: stackTrace);
      mensagemErro = 'Não foi possível carregar os dados.\n$error';
      carregando = false;
    }
    notifyListeners();
  }

  bool eFavorito(String id) => idsFavoritos.contains(id);

  Future<void> alternarFavorito(String id) async {
    idsFavoritos = await FavoritosRepository.alternarFavorito(id);
    notifyListeners();
  }

  int get totalInundacao => todasEstacoes.where((e) => e.situacao == SituacaoRio.inundacao).length;
  int get totalAlerta => todasEstacoes.where((e) => e.situacao == SituacaoRio.alerta).length;
  int get totalAtencao => todasEstacoes.where((e) => e.situacao == SituacaoRio.atencao).length;
  int get totalNormal => todasEstacoes.where((e) => e.situacao == SituacaoRio.normal).length;
  int get totalSemLeitura => todasEstacoes.where((e) => e.situacao == SituacaoRio.semLeitura).length;

  List<Estacao> get estacoesCriticas {
    final criticas = todasEstacoes.where((e) =>
      e.situacao == SituacaoRio.inundacao ||
      e.situacao == SituacaoRio.alerta ||
      e.situacao == SituacaoRio.atencao
    ).toList();

    criticas.sort((a, b) {
      int peso(SituacaoRio s) {
        switch (s) {
          case SituacaoRio.inundacao: return 3;
          case SituacaoRio.alerta: return 2;
          case SituacaoRio.atencao: return 1;
          default: return 0;
        }
      }
      return peso(b.situacao).compareTo(peso(a.situacao));
    });

    return criticas;
  }
}
