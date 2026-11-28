import 'package:flutter/material.dart';
import '../../../data/repositories/estacao_repository.dart';
import '../../detalhes/detalhes_screen.dart';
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

  String _formatarTitulo(String texto) {
    if (texto.isEmpty) return texto;
    return texto.split(' ').map((palavra) {
      if (palavra.isEmpty) return '';
      if (['do', 'da', 'dos', 'das', 'e', 'de'].contains(palavra.toLowerCase())) {
        return palavra.toLowerCase();
      }
      return palavra[0].toUpperCase() + palavra.substring(1).toLowerCase();
    }).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    const surfaceDark = Color(0xFF191e27);
    const accentGreen = Color(0xFF2ca87a);
    const textGray = Color(0xFF858f9c);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Estações', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            backgroundColor: surfaceDark,
            elevation: 0,
            centerTitle: false,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
          ),
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    // 1. Campo de Busca
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                      child: TextField(
                        onChanged: viewModel.atualizarBusca,
                        decoration: InputDecoration(
                          hintText: 'Buscar estação por nome...',
                          hintStyle: const TextStyle(color: textGray),
                          prefixIcon: const Icon(Icons.search, color: accentGreen),
                          filled: true,
                          fillColor: surfaceDark.withValues(alpha: 0.7),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        ),
                      ),
                    ),

                    // 2. Filtros Avançados e Seletor Multi-critério de Ordenação
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: surfaceDark.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Theme(
                        data: Theme.of(context).copyWith(
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          hoverColor: Colors.transparent,
                        ),
                        child: ExpansionTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          backgroundColor: Colors.transparent,
                          collapsedBackgroundColor: Colors.transparent,
                          title: const Row(
                            children: [
                              Icon(Icons.filter_list_rounded, color: accentGreen, size: 20),
                              SizedBox(width: 8),
                              Text('Filtros e Ordenação', style: TextStyle(fontSize: 14, color: textGray, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          iconColor: accentGreen,
                          collapsedIconColor: textGray,
                          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          children: [
                            Theme(
                              data: Theme.of(context).copyWith(
                                canvasColor: surfaceDark,
                                splashColor: accentGreen.withValues(alpha: 0.2),
                                highlightColor: Colors.transparent,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Filtro por Região
                                  DropdownButtonFormField<String>(
                                    initialValue: viewModel.regiaoSelecionada,
                                    hint: const Text('Região', style: TextStyle(fontSize: 13, color: textGray)),
                                    isExpanded: true,
                                    dropdownColor: surfaceDark,
                                    borderRadius: BorderRadius.circular(20),
                                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: accentGreen),
                                    items: [
                                      const DropdownMenuItem(
                                        value: null,
                                        child: Row(
                                          children: [
                                            Icon(Icons.all_inclusive, size: 16, color: textGray),
                                            SizedBox(width: 8),
                                            Text('Todas regiões', style: TextStyle(fontSize: 13, color: Colors.white)),
                                          ],
                                        ),
                                      ),
                                      ...viewModel.listaRegioes.map((r) => DropdownMenuItem(
                                        value: r,
                                        child: Row(
                                          children: [
                                            const Icon(Icons.place_outlined, size: 16, color: accentGreen),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _formatarTitulo(r),
                                                style: const TextStyle(fontSize: 13, color: Colors.white),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )),
                                    ],
                                    onChanged: viewModel.atualizarRegiao,
                                    decoration: InputDecoration(
                                      prefixIcon: const Icon(Icons.map_outlined, color: accentGreen, size: 20),
                                      filled: true,
                                      fillColor: surfaceDark.withValues(alpha: 0.8),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Filtro por Município
                                  DropdownButtonFormField<String>(
                                    initialValue: viewModel.municipioSelecionado,
                                    hint: const Text('Município', style: TextStyle(fontSize: 13, color: textGray)),
                                    isExpanded: true,
                                    dropdownColor: surfaceDark,
                                    borderRadius: BorderRadius.circular(20),
                                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: accentGreen),
                                    items: [
                                      const DropdownMenuItem(
                                        value: null,
                                        child: Row(
                                          children: [
                                            Icon(Icons.all_inclusive, size: 16, color: textGray),
                                            SizedBox(width: 8),
                                            Text('Todos municípios', style: TextStyle(fontSize: 13, color: Colors.white)),
                                          ],
                                        ),
                                      ),
                                      ...viewModel.listaMunicipios.map((m) => DropdownMenuItem(
                                        value: m,
                                        child: Row(
                                          children: [
                                            const Icon(Icons.location_city_outlined, size: 16, color: accentGreen),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _formatarTitulo(m),
                                                style: const TextStyle(fontSize: 13, color: Colors.white),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )),
                                    ],
                                    onChanged: viewModel.atualizarMunicipio,
                                    decoration: InputDecoration(
                                      prefixIcon: const Icon(Icons.location_city, color: accentGreen, size: 20),
                                      filled: true,
                                      fillColor: surfaceDark.withValues(alpha: 0.8),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Filtro por Tipo de Estação
                                  DropdownButtonFormField<String>(
                                    initialValue: viewModel.tipoSelecionado,
                                    hint: const Text('Tipo', style: TextStyle(fontSize: 13, color: textGray)),
                                    isExpanded: true,
                                    dropdownColor: surfaceDark,
                                    borderRadius: BorderRadius.circular(20),
                                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: accentGreen),
                                    items: [
                                      const DropdownMenuItem(
                                        value: null,
                                        child: Row(
                                          children: [
                                            Icon(Icons.all_inclusive, size: 16, color: textGray),
                                            SizedBox(width: 8),
                                            Text('Todos os tipos', style: TextStyle(fontSize: 13, color: Colors.white)),
                                          ],
                                        ),
                                      ),
                                      ...viewModel.listaTipos.map((t) => DropdownMenuItem(
                                        value: t,
                                        child: Row(
                                          children: [
                                            const Icon(Icons.category_outlined, size: 16, color: accentGreen),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _formatarTitulo(t),
                                                style: const TextStyle(fontSize: 13, color: Colors.white),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      )),
                                    ],
                                    onChanged: viewModel.atualizarTipo,
                                    decoration: InputDecoration(
                                      prefixIcon: const Icon(Icons.category, color: accentGreen, size: 20),
                                      filled: true,
                                      fillColor: surfaceDark.withValues(alpha: 0.8),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Seção Multi-critério de Ordenação com Chips Combináveis
                                  const Text('Ordenar por (Combine múltiplos critérios):', style: TextStyle(fontSize: 12, color: textGray, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        _buildMultiSortChip(
                                          estado: viewModel.ordenacaoGravidade,
                                          label: 'Gravidade',
                                          iconeDefault: Icons.warning_amber_rounded,
                                          onTap: viewModel.alternarGravidade,
                                          surfaceDark: surfaceDark,
                                          accentGreen: accentGreen,
                                        ),
                                        const SizedBox(width: 8),
                                        _buildMultiSortChip(
                                          estado: viewModel.ordenacaoNome,
                                          label: 'Nome',
                                          iconeDefault: Icons.sort_by_alpha_rounded,
                                          onTap: viewModel.alternarNome,
                                          surfaceDark: surfaceDark,
                                          accentGreen: accentGreen,
                                        ),
                                        const SizedBox(width: 8),
                                        _buildMultiSortChip(
                                          estado: viewModel.ordenacaoNivel,
                                          label: 'Nível',
                                          iconeDefault: Icons.height_rounded,
                                          onTap: viewModel.alternarNivel,
                                          surfaceDark: surfaceDark,
                                          accentGreen: accentGreen,
                                        ),
                                        const SizedBox(width: 8),
                                        _buildMultiSortChip(
                                          estado: viewModel.ordenacaoChuva,
                                          label: 'Chuva',
                                          iconeDefault: Icons.water_drop_rounded,
                                          onTap: viewModel.alternarChuva,
                                          surfaceDark: surfaceDark,
                                          accentGreen: accentGreen,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
              // 3. Conteúdo (Slivers)
              _buildSliverConteudo(viewModel),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMultiSortChip({
    required bool? estado, // null = desativado, false = decrescente (↓), true = crescente (↑)
    required String label,
    required IconData iconeDefault,
    required VoidCallback onTap,
    required Color surfaceDark,
    required Color accentGreen,
  }) {
    final ativo = estado != null;
    final iconeExibido = ativo
        ? (estado == true ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded)
        : iconeDefault;

    return FilterChip(
      showCheckmark: false, // Desativa o V (checkmark) nativo do Flutter para não sobrepor o ícone!
      avatar: Icon(
        iconeExibido,
        size: 16,
        color: ativo ? Colors.white : accentGreen,
      ),
      label: Text(label),
      selected: ativo,
      selectedColor: accentGreen,
      backgroundColor: surfaceDark.withValues(alpha: 0.8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      side: BorderSide(
        color: ativo ? accentGreen : Colors.white24,
        width: 1.2,
      ),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: ativo ? Colors.white : const Color(0xFF858f9c),
      ),
      onSelected: (_) => onTap(),
    );
  }

  Widget _buildSliverConteudo(EstacoesViewModel viewModel) {
    if (viewModel.status == StatusTela.carregando) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator(color: Color(0xFF2ca87a))),
      );
    }

    if (viewModel.status == StatusTela.erro) {
      return SliverFillRemaining(
        child: Center(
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
        ),
      );
    }

    final lista = viewModel.estacoesFiltradas;

    if (lista.isEmpty) {
      return const SliverFillRemaining(
        child: Center(
          child: Text('Nenhuma estação encontrada com esses filtros.', style: TextStyle(color: Color(0xFF858f9c))),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.only(bottom: 100),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final estacao = lista[index];
            return CardEstacao(
              estacao: estacao,
              isFavorito: viewModel.eFavorito(estacao.id),
              onFavoritoToggle: () => viewModel.alternarFavorito(estacao.id),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetalhesScreen(estacao: estacao),
                  ),
                );
                viewModel.carregarEstacoes();
              },
            );
          },
          childCount: lista.length,
        ),
      ),
    );
  }
}
