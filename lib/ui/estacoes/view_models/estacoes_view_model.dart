import 'package:flutter/material.dart';
import '../../../data/repositories/estacao_repository.dart';
import '../../../data/repositories/favoritos_repository.dart';
import '../../../domain/models/estacao.dart';

enum StatusTela { carregando, sucesso, erro }

class EstacoesViewModel extends ChangeNotifier {
  final EstacaoRepository _repository;

  EstacoesViewModel(this._repository);

  StatusTela status = StatusTela.carregando;
  String? mensagemErro;
  List<Estacao> _todasEstacoes = [];
  List<String> idsFavoritos = [];

  String buscaTexto = '';
  String? regiaoSelecionada;
  String? municipioSelecionado;
  String? tipoSelecionado;

  // Configurações Multi-critério de Ordenação:
  // null = desativado, false = decrescente (↓), true = crescente (↑)
  bool? ordenacaoGravidade = false; // Padrão: Mais graves primeiro (↓)
  bool? ordenacaoNome = true;       // Padrão: A - Z (↑)
  bool? ordenacaoNivel;             // Desativado por padrão
  bool? ordenacaoChuva;             // Desativado por padrão

  int get totalEstacoes => _todasEstacoes.length;

  bool eFavorito(String id) => idsFavoritos.contains(id);

  Future<void> alternarFavorito(String id) async {
    idsFavoritos = await FavoritosRepository.alternarFavorito(id);
    notifyListeners();
  }

  void alternarGravidade() {
    if (ordenacaoGravidade == null) {
      ordenacaoGravidade = false; // Ativa: Mais graves primeiro
    } else if (ordenacaoGravidade == false) {
      ordenacaoGravidade = true;  // Inverte: Mais leves primeiro
    } else {
      ordenacaoGravidade = null;  // Desativa
    }
    notifyListeners();
  }

  void alternarNome() {
    if (ordenacaoNome == null) {
      ordenacaoNome = true;  // Ativa: A - Z
    } else if (ordenacaoNome == true) {
      ordenacaoNome = false; // Inverte: Z - A
    } else {
      ordenacaoNome = null;  // Desativa
    }
    notifyListeners();
  }

  void alternarNivel() {
    if (ordenacaoNivel == null) {
      ordenacaoNivel = false; // Ativa: Maior nível primeiro
    } else if (ordenacaoNivel == false) {
      ordenacaoNivel = true;  // Inverte: Menor nível primeiro
    } else {
      ordenacaoNivel = null;  // Desativa
    }
    notifyListeners();
  }

  void alternarChuva() {
    if (ordenacaoChuva == null) {
      ordenacaoChuva = false; // Ativa: Maior chuva primeiro
    } else if (ordenacaoChuva == false) {
      ordenacaoChuva = true;  // Inverte: Menor chuva primeiro
    } else {
      ordenacaoChuva = null;  // Desativa
    }
    notifyListeners();
  }

  int _peso(SituacaoRio s) {
    switch (s) {
      case SituacaoRio.inundacao: return 4;
      case SituacaoRio.alerta: return 3;
      case SituacaoRio.atencao: return 2;
      case SituacaoRio.normal: return 1;
      case SituacaoRio.semLeitura: return 0;
    }
  }

  List<Estacao> get estacoesFiltradas {
    var lista = _todasEstacoes.where((estacao) {
      // 1. Busca no nome
      final termoBusca = buscaTexto.toLowerCase().replaceAll(' ', '');
      final nomeEstacao = estacao.nome.toLowerCase().replaceAll(' ', '');
      final combinaBusca = nomeEstacao.contains(termoBusca);

      // 2. Filtro por região
      final combinaRegiao = regiaoSelecionada == null ||
          regiaoSelecionada!.isEmpty ||
          estacao.regiao == regiaoSelecionada;

      // 3. Filtro por município
      final combinaMunicipio = municipioSelecionado == null ||
          municipioSelecionado!.isEmpty ||
          estacao.municipio == municipioSelecionado;

      // 4. Filtro por tipo
      final combinaTipo = tipoSelecionado == null ||
          tipoSelecionado!.isEmpty ||
          estacao.tipo == tipoSelecionado;

      return combinaBusca && combinaRegiao && combinaMunicipio && combinaTipo;
    }).toList();

    // Ordenação combinada em múltiplos níveis
    lista.sort((a, b) {
      // 1º Nível: Gravidade (se ativo)
      if (ordenacaoGravidade != null) {
        final comp = ordenacaoGravidade!
            ? _peso(a.situacao).compareTo(_peso(b.situacao))
            : _peso(b.situacao).compareTo(_peso(a.situacao));
        if (comp != 0) return comp;
      }

      // 2º Nível: Nível do Rio (se ativo)
      if (ordenacaoNivel != null) {
        final comp = ordenacaoNivel!
            ? a.nivelAtualMetros.compareTo(b.nivelAtualMetros)
            : b.nivelAtualMetros.compareTo(a.nivelAtualMetros);
        if (comp != 0) return comp;
      }

      // 3º Nível: Chuva Acumulada (se ativo)
      if (ordenacaoChuva != null) {
        final comp = ordenacaoChuva!
            ? a.chuva24hMm.compareTo(b.chuva24hMm)
            : b.chuva24hMm.compareTo(a.chuva24hMm);
        if (comp != 0) return comp;
      }

      // 4º Nível: Nome (se ativo ou como desempate)
      if (ordenacaoNome != null) {
        final comp = ordenacaoNome!
            ? a.nome.compareTo(b.nome)
            : b.nome.compareTo(a.nome);
        if (comp != 0) return comp;
      }

      return a.nome.compareTo(b.nome);
    });

    return lista;
  }

  List<String> get listaRegioes {
    final regioes = _todasEstacoes.map((e) => e.regiao).toSet().toList();
    regioes.sort();
    return regioes;
  }

  List<String> get listaMunicipios {
    final municipios = _todasEstacoes.map((e) => e.municipio).toSet().toList();
    municipios.sort();
    return municipios;
  }

  List<String> get listaTipos {
    final tipos = _todasEstacoes.where((e) => e.tipo != null).map((e) => e.tipo!).toSet().toList();
    tipos.sort();
    return tipos;
  }

  Future<void> carregarEstacoes() async {
    status = StatusTela.carregando;
    mensagemErro = null;
    notifyListeners();

    try {
      idsFavoritos = await FavoritosRepository.carregarFavoritos();
      _todasEstacoes = await _repository.buscarEstacoes();
      status = StatusTela.sucesso;
    } catch (e) {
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

  void atualizarMunicipio(String? municipio) {
    municipioSelecionado = municipio;
    notifyListeners();
  }

  void atualizarTipo(String? tipo) {
    tipoSelecionado = tipo;
    notifyListeners();
  }
}
