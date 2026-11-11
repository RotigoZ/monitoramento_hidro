import 'package:flutter/material.dart';
import '../../../data/repositories/estacao_repository.dart';
import '../../../domain/models/estacao.dart';

enum StatusTela { carregando, sucesso, erro }

class EstacoesViewModel extends ChangeNotifier {
  final EstacaoRepository _repository;

  EstacoesViewModel(this._repository);

  StatusTela status = StatusTela.carregando;
  String? mensagemErro;
  List<Estacao> _todasEstacoes = [];

  String buscaTexto = '';
  String? regiaoSelecionada;

  List<Estacao> get estacoesFiltradas {
    return _todasEstacoes.where((estacao) {
      // Regra 1: Busca no nome (ignorando maiúsculas e espaços)
      final termoBusca = buscaTexto.toLowerCase().replaceAll(' ', '');
      final nomeEstacao = estacao.nome.toLowerCase().replaceAll(' ', '');
      final combinaBusca = nomeEstacao.contains(termoBusca);

      // Regra 2: Filtro por região (se alguma estiver selecionada)
      final combinaRegiao = regiaoSelecionada == null ||
          regiaoSelecionada!.isEmpty ||
          estacao.regiao == regiaoSelecionada;

      return combinaBusca && combinaRegiao;
    }).toList();
  }

  List<String> get listaRegioes {
    final regioes = _todasEstacoes.map((e) => e.regiao).toSet().toList();
    regioes.sort();
    return regioes;
  }

  Future<void> carregarEstacoes() async {
    status = StatusTela.carregando;
    mensagemErro = null;
    notifyListeners();

    try {
      _todasEstacoes = await _repository.buscarEstacoes();
      status = StatusTela.sucesso;
    } catch (e) {
      print('DEBUG ERRO: $e');
      mensagemErro = 'Não foi possível carregar as estações.';
      status = StatusTela.erro;
    }
    notifyListeners();
  }

  void atualizarBusca(String texto) {
    buscaTexto = texto;
    notifyListeners();
  }

  void atualizarRegiao(String? regiao) {
    regiaoSelecionada = regiao;
    notifyListeners();
  }
}