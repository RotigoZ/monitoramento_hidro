import 'package:flutter/material.dart';
import '../../../data/repositories/estacao_repository.dart';
import '../view_models/estacoes_view_model.dart';
import 'card_estacao.dart';

class EstacoesScreen extends StatefulWidget {
  const EstacoesScreen({super.key});

  @override
  State<EstacoesScreen> createState() => _EstacoesScreenState();
}

class _EstacoesScreenState extends State<EstacoesScreen> {
  late final EstacoesViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = EstacoesViewModel(EstacaoRepository());
    viewModel.carregarEstacoes();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Estações'),
          ),
          body: Column(
            children: [
              // 1. Campo de Busca
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  onChanged: viewModel.atualizarBusca,
                  decoration: const InputDecoration(
                    hintText: 'Buscar estação...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),

              // 2. Filtro de Região
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: DropdownButtonFormField<String>(
                  value: viewModel.regiaoSelecionada,
                  hint: const Text('Região'),
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Todas as regiões'),
                    ),
                    ...viewModel.listaRegioes.map((regiao) => DropdownMenuItem(
                      value: regiao,
                      child: Text(regiao),
                    )),
                  ],
                  onChanged: viewModel.atualizarRegiao,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // 3. Conteúdo (Estados: Carregando, Erro, Vazio ou Lista)
              Expanded(
                child: _buildConteudo(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConteudo() {
    // Estado CARREGANDO
    if (viewModel.status == StatusTela.carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    // Estado ERRO
    if (viewModel.status == StatusTela.erro) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(viewModel.mensagemErro ?? 'Erro inesperado'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: viewModel.carregarEstacoes,
              child: const Text('Tentar de novo'),
            ),
          ],
        ),
      );
    }

    final lista = viewModel.estacoesFiltradas;

    // Estado VAZIO
    if (lista.isEmpty) {
      return const Center(
        child: Text('Nenhuma estação encontrada.'),
      );
    }

    // Estado SUCESSO (Lista de estações)
    return ListView.builder(
      itemCount: lista.length,
      itemBuilder: (context, index) {
        final estacao = lista[index];
        return CardEstacao(
          estacao: estacao,
          onTap: () {
            // Abrir tela de detalhes passando a estação
          },
        );
      },
    );
  }
}