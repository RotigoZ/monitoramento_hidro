import 'package:flutter/material.dart';

import '../../../data/repositories/estacao_repository.dart';
import '../../../data/repositories/favoritos_repository.dart';
import '../../../domain/models/estacao.dart';
import '../detalhes/detalhes_screen.dart';
import '../estacoes/widgets/card_estacao.dart';

class FavoritasScreen extends StatefulWidget {
  const FavoritasScreen({super.key});

  @override
  State<FavoritasScreen> createState() => _FavoritasScreenState();
}

class _FavoritasScreenState extends State<FavoritasScreen> {
  final EstacaoRepository _repository = EstacaoRepository();
  bool carregando = true;
  List<Estacao> todasEstacoes = [];
  List<String> idsFavoritos = [];
  String? mensagemErro;
  String? avisoNuvem;

  @override
  void initState() {
    super.initState();
    carregarFavoritos();
  }

  Future<void> carregarFavoritos() async {
    if (mounted) {
      setState(() {
        carregando = true;
        mensagemErro = null;
      });
    }
    try {
      idsFavoritos = await FavoritosRepository.carregarFavoritos();
      avisoNuvem = FavoritosRepository.ultimoErroNuvem;
      todasEstacoes = await _repository.buscarEstacoes();
    } catch (error) {
      mensagemErro = 'Não foi possível carregar as estações favoritas. Verifique a conexão e tente novamente.';
      debugPrint('Falha ao carregar a tela de favoritas: $error');
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  List<Estacao> get estacoesFavoritas {
    return todasEstacoes.where((e) => idsFavoritos.contains(e.id)).toList();
  }

  @override
  Widget build(BuildContext context) {
    const surfaceDark = Color(0xFF191e27);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favoritas',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: surfaceDark,
        elevation: 0,
        centerTitle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: RefreshIndicator(onRefresh: carregarFavoritos, child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (carregando) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF2ca87a)),
      );
    }

    final favoritas = estacoesFavoritas;

    if (mensagemErro != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          if (avisoNuvem != null) _avisoPersistencia(),
          const SizedBox(height: 40),
          Text(
            mensagemErro!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton(
              onPressed: carregarFavoritos,
              child: const Text('Tentar novamente'),
            ),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      children: [
        if (avisoNuvem != null) _avisoPersistencia(),
        if (favoritas.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32.0),
            child: Column(
              children: [
                Icon(
                  Icons.star_outline_rounded,
                  size: 56,
                  color: Color(0xFF858f9c),
                ),
                SizedBox(height: 16),
                Text(
                  'Nenhuma estação favoritada ainda',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Toque na estrela dos cartões ou da tela de detalhes para salvar suas estações aqui.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF858f9c),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          )
        else
          ...favoritas.map(
            (estacao) => CardEstacao(
              estacao: estacao,
              isFavorito: true,
              onFavoritoToggle: () async {
                await FavoritosRepository.alternarFavorito(estacao.id);
                await carregarFavoritos();
              },
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetalhesScreen(estacao: estacao),
                  ),
                );
                await carregarFavoritos();
              },
            ),
          ),
      ],
    );
  }

  Widget _avisoPersistencia() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        color: Colors.amber.withValues(alpha: 0.12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.cloud_off_outlined, color: Colors.amber),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  avisoNuvem!,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
