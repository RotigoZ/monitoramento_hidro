import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../data/repositories/estacao_repository.dart';
import '../../../domain/models/estacao.dart';
import '../detalhes/detalhes_screen.dart';

class MapaScreen extends StatefulWidget {
  const MapaScreen({super.key});

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  final EstacaoRepository _repository = EstacaoRepository();
  bool carregando = true;
  String? erro;
  List<Estacao> estacoes = [];
  String filtroAtivo = 'todas'; // 'todas', 'criticas', 'atencao', 'normal'

  @override
  void initState() {
    super.initState();
    carregarEstacoes();
  }

  Future<void> carregarEstacoes() async {
    setState(() {
      carregando = true;
      erro = null;
    });

    try {
      estacoes = await _repository.buscarEstacoes();
      setState(() => carregando = false);
    } catch (e) {
      setState(() {
        erro = 'Erro ao carregar estações para o mapa.';
        carregando = false;
      });
    }
  }

  Color _corSituacao(SituacaoRio situacao) {
    switch (situacao) {
      case SituacaoRio.normal:
        return const Color(0xFF2ca87a);
      case SituacaoRio.atencao:
        return Colors.amber.shade700;
      case SituacaoRio.alerta:
        return Colors.deepOrange;
      case SituacaoRio.inundacao:
        return Colors.red.shade600;
      case SituacaoRio.semLeitura:
        return Colors.grey;
    }
  }

  List<Estacao> get estacoesFiltradas {
    // 1. Apenas com coordenadas válidas
    final comCoordenada = estacoes.where((e) =>
      e.latitude != null &&
      e.longitude != null &&
      e.latitude != 0.0 &&
      e.longitude != 0.0
    ).toList();

    // 2. Filtro de situação
    if (filtroAtivo == 'criticas') {
      return comCoordenada.where((e) =>
        e.situacao == SituacaoRio.inundacao || e.situacao == SituacaoRio.alerta
      ).toList();
    } else if (filtroAtivo == 'atencao') {
      return comCoordenada.where((e) => e.situacao == SituacaoRio.atencao).toList();
    } else if (filtroAtivo == 'normal') {
      return comCoordenada.where((e) => e.situacao == SituacaoRio.normal).toList();
    }

    return comCoordenada;
  }

  @override
  Widget build(BuildContext context) {
    const surfaceDark = Color(0xFF191e27);
    const accentGreen = Color(0xFF2ca87a);

    final listaExibida = estacoesFiltradas;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mapa', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        backgroundColor: surfaceDark,
        elevation: 0,
        centerTitle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: carregando
          ? const Center(child: CircularProgressIndicator(color: accentGreen))
          : erro != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(erro!, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: carregarEstacoes,
                        child: const Text('Tentar novamente'),
                      ),
                    ],
                  ),
                )
              : Stack(
                  children: [
                    // 1. Mapa Interativo
                    FlutterMap(
                      options: const MapOptions(
                        initialCenter: LatLng(-30.0346, -51.2177), // Porto Alegre / RS
                        initialZoom: 7.2,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.monitoramento_hidro',
                        ),
                        MarkerLayer(
                          markers: listaExibida.map((estacao) {
                            return Marker(
                              point: LatLng(estacao.latitude!, estacao.longitude!),
                              width: 32,
                              height: 32,
                              child: GestureDetector(
                                onTap: () => _mostrarDetalhesEstacao(context, estacao),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _corSituacao(estacao.situacao),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.4),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    estacao.situacao == SituacaoRio.inundacao || estacao.situacao == SituacaoRio.alerta
                                        ? Icons.warning_rounded
                                        : Icons.water_drop_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),

                    // 2. Barra Flutuante de Filtros Rápidos no Topo do Mapa
                    Positioned(
                      top: 12,
                      left: 12,
                      right: 12,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip('todas', 'Todas (${estacoes.length})', null, Icons.place_outlined),
                            const SizedBox(width: 6),
                            _buildFilterChip('criticas', 'Críticas', Colors.red.shade600, Icons.warning_amber_rounded),
                            const SizedBox(width: 6),
                            _buildFilterChip('atencao', 'Atenção', Colors.amber.shade700, Icons.report_problem_outlined),
                            const SizedBox(width: 6),
                            _buildFilterChip('normal', 'Normalidade', accentGreen, Icons.check_circle_outline_rounded),
                          ],
                        ),
                      ),
                    ),

                    // 3. Badge Flutuante com Quantidade de Estações Exibidas
                    Positioned(
                      bottom: 100,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: surfaceDark.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: accentGreen.withValues(alpha: 0.4)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.place_rounded, color: accentGreen, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              '${listaExibida.length} estações no mapa',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildFilterChip(String id, String label, Color? corEspecial, IconData icone) {
    final selecionado = filtroAtivo == id;
    const surfaceDark = Color(0xFF191e27);
    const accentGreen = Color(0xFF2ca87a);

    return FilterChip(
      avatar: Icon(icone, size: 16, color: selecionado ? Colors.white : (corEspecial ?? accentGreen)),
      label: Text(label),
      selected: selecionado,
      selectedColor: corEspecial ?? accentGreen,
      backgroundColor: surfaceDark.withValues(alpha: 0.9),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      side: BorderSide(
        color: selecionado ? (corEspecial ?? accentGreen) : Colors.white24,
        width: 1.2,
      ),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: selecionado ? Colors.white : const Color(0xFF858f9c),
      ),
      onSelected: (_) {
        setState(() => filtroAtivo = id);
      },
    );
  }

  void _mostrarDetalhesEstacao(BuildContext context, Estacao estacao) {
    final corStatus = _corSituacao(estacao.situacao);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF191e27),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF191e27),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
              top: BorderSide(color: corStatus, width: 5), // Borda de status na parte superior do card
            ),
          ),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                estacao.nome,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(
                '${estacao.regiao} · ${estacao.bacia}',
                style: const TextStyle(color: Color(0xFF858f9c), fontSize: 13),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Nível: ${estacao.nivelAtualMetros.toStringAsFixed(2).replaceAll('.', ',')} m',
                    style: TextStyle(color: corStatus, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Chuva 24h: ${estacao.chuva24hMm.toStringAsFixed(0)} mm',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
              if (estacao.temRiscoAlagamento) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.shade900.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.warning_amber_rounded, size: 14, color: Colors.redAccent),
                      SizedBox(width: 6),
                      Text(
                        'Risco de Alagamento Ativo',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.redAccent),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2ca87a),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetalhesScreen(estacao: estacao),
                      ),
                    );
                  },
                  child: const Text('Ver Detalhes Completos'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
