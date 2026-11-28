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

  @override
  void initState() {
    super.initState();
    carregarFavoritos();
  }

  Future<void> carregarFavoritos() async {
    setState(() => carregando = true);
    try {
      idsFavoritos = await FavoritosRepository.carregarFavoritos();
      todasEstacoes = await _repository.buscarEstacoes();
    } catch (_) {}
    setState(() => carregando = false);
  }

  List<Estacao> get estacoesFavoritas {
    return todasEstacoes.where((e) => idsFavoritos.contains(e.id)).toList();
  }

  @override
  Widget build(BuildContext context) {
    const surfaceDark = Color(0xFF191e27);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: surfaceDark,
        elevation: 0,
        centerTitle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: carregarFavoritos,
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (carregando) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF2ca87a)));
    }

    final favoritas = estacoesFavoritas;

    if (favoritas.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.star_outline_rounded, size: 56, color: Color(0xFF858f9c)),
              SizedBox(height: 16),
              Text(
                'Nenhuma estação favoritada ainda',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              SizedBox(height: 8),
              Text(
                'Toque na estrela dos cartões ou da tela de detalhes para salvar suas estações aqui.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF858f9c), fontSize: 13, height: 1.4),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 100),
      itemCount: favoritas.length,
      itemBuilder: (context, index) {
        final estacao = favoritas[index];
        return CardEstacao(
          estacao: estacao,
          isFavorito: true,
          onFavoritoToggle: () async {
            await FavoritosRepository.alternarFavorito(estacao.id);
            carregarFavoritos();
          },
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetalhesScreen(estacao: estacao),
              ),
            );
            carregarFavoritos();
          },
        );
      },
    );
  }
}
