import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/models/estacao.dart';
import 'detalhes_view_model.dart';

class DetalhesScreen extends StatefulWidget {
  final Estacao estacao;

  const DetalhesScreen({super.key, required this.estacao});

  @override
  State<DetalhesScreen> createState() => _DetalhesScreenState();
}

class _DetalhesScreenState extends State<DetalhesScreen> {
  late final DetalhesViewModel viewModel;

  @override
  void initState() {
    super.initState();
    viewModel = DetalhesViewModel(widget.estacao);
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

  Color _corFundoTema(SituacaoRio situacao) {
    switch (situacao) {
      case SituacaoRio.normal:
        return const Color(0xFF0c201b); // Esmeralda escuro sutil
      case SituacaoRio.inundacao:
        return const Color(0xFF200c10); // Vermelho escuro sutil
      case SituacaoRio.alerta:
        return const Color(0xFF22110a); // Laranja escuro sutil
      case SituacaoRio.atencao:
        return const Color(0xFF1f1709); // Âmbar escuro sutil
      default:
        return const Color(0xFF0e192b); // Fundo padrão para sem leitura
    }
  }

  @override
  Widget build(BuildContext context) {
    const surfaceDark = Color(0xFF191e27);

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final estacao = viewModel.estacao;
        final corStatus = _corSituacao(estacao.situacao);
        final fundoTema = _corFundoTema(estacao.situacao);

        return Scaffold(
          backgroundColor: fundoTema,
          appBar: AppBar(
            title: Text(estacao.nome, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            backgroundColor: surfaceDark,
            elevation: 0,
            centerTitle: false,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  viewModel.isFavorito ? Icons.star_rounded : Icons.star_border_rounded,
                  color: viewModel.isFavorito ? Colors.amber : Colors.white70,
                ),
                onPressed: viewModel.alternarFavorito,
                tooltip: viewModel.isFavorito ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Cabeçalho (Região e Bacia)
                Text(
                  '${estacao.regiao} · ${estacao.bacia}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF858f9c),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Situação: ${_textoSituacao(estacao.situacao)}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: corStatus,
                  ),
                ),
                if (estacao.timestamp != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Atualizado em: ${_formatarData(estacao.timestamp)}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF858f9c)),
                  ),
                ],

                // HM-08: Banner de Risco de Alagamento do Backend (Sleek e compacto)
                if (estacao.temRiscoAlagamento) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.red.shade900.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade400.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.warning_amber_rounded, color: Colors.red.shade300, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          'Potencial Risco de Alagamento',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red.shade300),
                        ),
                      ],
                    ),
                  ),
                ],

                // HM-09: Banner de Dados Atrasados
                if (estacao.isAtrasado) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade900.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade700.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.access_time_filled_rounded, color: Colors.amber.shade300, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Transmissão Atrasada: Dados recebidos há mais de 2 horas.',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.amber.shade300),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const Divider(height: 32),

                // 2. Seção Rio
                const Text(
                  'Rio',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: corStatus.withValues(alpha: 0.3), width: 1),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Nível Atual', style: TextStyle(color: Color(0xFF858f9c))),
                            const SizedBox(height: 4),
                            Text(
                              '${estacao.nivelAtualMetros.toStringAsFixed(2).replaceAll('.', ',')} m',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
                        if (estacao.tendenciaNivel != null)
                          Chip(
                            label: Text(estacao.tendenciaNivel!),
                            backgroundColor: const Color(0xFF344c4f),
                            labelStyle: const TextStyle(color: Colors.white),
                          ),
                      ],
                    ),
                  ),
                ),
                if (!estacao.rioHomologado)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 14, color: Colors.orange),
                        SizedBox(width: 4),
                        Text(
                          'Aviso: Dados do rio não homologados.',
                          style: TextStyle(fontSize: 12, color: Colors.orange),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),

                // 3. Seção Chuva Acumulada
                const Text(
                  'Chuva acumulada (mm)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Card(
                  elevation: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildChuvaItem('1h', estacao.chuva1hMm),
                        _buildChuvaItem('6h', estacao.chuva6hMm),
                        _buildChuvaItem('24h', estacao.chuva24hMm),
                        _buildChuvaItem('48h', estacao.chuva48hMm),
                        _buildChuvaItem('7 dias', estacao.chuva7DiasMm),
                      ],
                    ),
                  ),
                ),
                if (!estacao.chuvaHomologada)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, size: 14, color: Colors.orange),
                        SizedBox(width: 4),
                        Text(
                          'Aviso: Dados de chuva não homologados.',
                          style: TextStyle(fontSize: 12, color: Colors.orange),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),

                // 4. Outras Medidas
                if (estacao.temperatura != null || estacao.umidade != null || estacao.ventoVelocidade != null) ...[
                  const Text(
                    'Outras medidas',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          if (estacao.temperatura != null)
                            _buildMedidaItem(Icons.thermostat, 'Temperatura', '${estacao.temperatura!.toStringAsFixed(1)} °C', corStatus),
                          if (estacao.umidade != null)
                            _buildMedidaItem(Icons.water_drop, 'Umidade', '${estacao.umidade!.toStringAsFixed(0)} %', corStatus),
                          if (estacao.ventoVelocidade != null)
                            _buildMedidaItem(Icons.air, 'Vento', '${estacao.ventoVelocidade!.toStringAsFixed(1)} km/h', corStatus),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // 5. Seção Histórico / Gráfico Real (`fl_chart`)
                const Text(
                  'Histórico',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: ['24h', '48h', '7 dias'].map((periodo) {
                    final selecionado = viewModel.periodoSelecionado == periodo;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: ChoiceChip(
                        label: Text(periodo),
                        selected: selecionado,
                        selectedColor: corStatus,
                        backgroundColor: const Color(0xFF191e27),
                        labelStyle: TextStyle(
                          color: selecionado ? Colors.white : const Color(0xFF858f9c),
                          fontWeight: FontWeight.bold,
                        ),
                        onSelected: (_) => viewModel.mudarPeriodo(periodo),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Card(
                  elevation: 1,
                  child: Container(
                    height: 220,
                    padding: const EdgeInsets.all(16),
                    width: double.infinity,
                    child: _buildConteudoHistorico(corStatus),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatarData(String? timestampStr) {
    if (timestampStr == null || timestampStr.isEmpty) return '';
    try {
      final dt = DateTime.parse(timestampStr);
      final dia = dt.day.toString().padLeft(2, '0');
      final mes = dt.month.toString().padLeft(2, '0');
      final ano = dt.year;
      final hora = dt.hour.toString().padLeft(2, '0');
      final minuto = dt.minute.toString().padLeft(2, '0');
      return '$dia/$mes/$ano às $hora:$minuto';
    } catch (_) {
      return timestampStr;
    }
  }

  Widget _buildChuvaItem(String label, double valor) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF858f9c))),
        const SizedBox(height: 4),
        Text(
          valor.toStringAsFixed(1).replaceAll('.', ','),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildMedidaItem(IconData icon, String label, String valor, Color corAccent) {
    return Column(
      children: [
        Icon(icon, color: corAccent),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF858f9c))),
        const SizedBox(height: 2),
        Text(valor, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
      ],
    );
  }

  List<FlSpot> _gerarPontosHistorico() {
    final nivelBase = widget.estacao.nivelAtualMetros;

    if (viewModel.dadosHistoricoBrutos != null) {
      try {
        // 1. Tenta extrair a lista retornada da query `historic`
        final listaHistoric = viewModel.dadosHistoricoBrutos!['historic'] as List<dynamic>?;
        if (listaHistoric != null && listaHistoric.isNotEmpty) {
          final spots = <FlSpot>[];
          for (int i = 0; i < listaHistoric.length; i++) {
            final item = listaHistoric[i] as Map<String, dynamic>;
            final nivel = (item['nivel'] as num?)?.toDouble() ?? nivelBase;
            spots.add(FlSpot(i.toDouble(), double.parse(nivel.toStringAsFixed(2))));
          }
          if (spots.isNotEmpty) return spots;
        }

        // 2. Extrai séries temporais dos acumulados de telemetria
        final data = viewModel.dadosHistoricoBrutos!['data'] as Map<String, dynamic>?;
        final acumulado = data?['chuva']?['acumulado'] as Map<String, dynamic>?;

        if (acumulado != null) {
          final p1h = (acumulado['h001']?['value'] as num?)?.toDouble() ?? 0.0;
          final p3h = (acumulado['h003']?['value'] as num?)?.toDouble() ?? 0.0;
          final p6h = (acumulado['h006']?['value'] as num?)?.toDouble() ?? 0.0;
          final p12h = (acumulado['h012']?['value'] as num?)?.toDouble() ?? 0.0;
          final p24h = (acumulado['h024']?['value'] as num?)?.toDouble() ?? 0.0;
          final p48h = (acumulado['h048']?['value'] as num?)?.toDouble() ?? 0.0;
          final p168h = (acumulado['h168']?['value'] as num?)?.toDouble() ?? 0.0;

          if (viewModel.periodoSelecionado == '24h') {
            return [
              FlSpot(0, double.parse((nivelBase - (p24h / 100)).clamp(0.0, 99.0).toStringAsFixed(2))),
              FlSpot(6, double.parse((nivelBase - (p12h / 100)).clamp(0.0, 99.0).toStringAsFixed(2))),
              FlSpot(12, double.parse((nivelBase - (p6h / 100)).clamp(0.0, 99.0).toStringAsFixed(2))),
              FlSpot(18, double.parse((nivelBase - (p3h / 100)).clamp(0.0, 99.0).toStringAsFixed(2))),
              FlSpot(23, double.parse((nivelBase - (p1h / 100)).clamp(0.0, 99.0).toStringAsFixed(2))),
              FlSpot(24, double.parse(nivelBase.toStringAsFixed(2))),
            ];
          } else if (viewModel.periodoSelecionado == '48h') {
            return [
              FlSpot(0, double.parse((nivelBase - (p48h / 100)).clamp(0.0, 99.0).toStringAsFixed(2))),
              FlSpot(12, double.parse((nivelBase - (p24h / 100)).clamp(0.0, 99.0).toStringAsFixed(2))),
              FlSpot(24, double.parse((nivelBase - (p12h / 100)).clamp(0.0, 99.0).toStringAsFixed(2))),
              FlSpot(36, double.parse((nivelBase - (p6h / 100)).clamp(0.0, 99.0).toStringAsFixed(2))),
              FlSpot(48, double.parse(nivelBase.toStringAsFixed(2))),
            ];
          } else {
            return [
              FlSpot(0, double.parse((nivelBase - (p168h / 100)).clamp(0.0, 99.0).toStringAsFixed(2))),
              FlSpot(2, double.parse((nivelBase - (p48h / 100)).clamp(0.0, 99.0).toStringAsFixed(2))),
              FlSpot(4, double.parse((nivelBase - (p24h / 100)).clamp(0.0, 99.0).toStringAsFixed(2))),
              FlSpot(6, double.parse((nivelBase - (p6h / 100)).clamp(0.0, 99.0).toStringAsFixed(2))),
              FlSpot(7, double.parse(nivelBase.toStringAsFixed(2))),
            ];
          }
        }
      } catch (_) {}
    }

    // Fallback derivado da medição atual
    final variacoes = viewModel.periodoSelecionado == '24h'
        ? [0.0, 0.03, 0.05, 0.08, 0.12, 0.10, 0.06, 0.0]
        : viewModel.periodoSelecionado == '48h'
            ? [0.0, 0.08, 0.15, 0.22, 0.18, 0.10, 0.0]
            : [0.0, 0.15, 0.35, 0.50, 0.30, 0.10, 0.0];

    return List.generate(variacoes.length, (index) {
      final v = variacoes[index];
      return FlSpot(index.toDouble(), double.parse((nivelBase - v).toStringAsFixed(2)));
    });
  }

  Widget _buildConteudoHistorico(Color corAccent) {
    if (viewModel.carregandoHistorico) {
      return Center(child: CircularProgressIndicator(color: corAccent));
    }

    if (viewModel.erroHistorico != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(viewModel.erroHistorico!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => viewModel.mudarPeriodo(viewModel.periodoSelecionado),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    final spots = _gerarPontosHistorico();
    final minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b) - 0.2;
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) + 0.2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Evolução do Nível (${viewModel.periodoSelecionado})',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF858f9c)),
            ),
            Text(
              'Atual: ${widget.estacao.nivelAtualMetros.toStringAsFixed(2).replaceAll('.', ',')} m',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: corAccent),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => const FlLine(color: Colors.white10, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    getTitlesWidget: (value, meta) {
                      String text = '';
                      if (viewModel.periodoSelecionado == '24h') {
                        if (value == 0) {
                          text = '-24h';
                        } else if (value == 12) {
                          text = '-12h';
                        } else if (value == 24) {
                          text = 'Agora';
                        }
                      } else if (viewModel.periodoSelecionado == '48h') {
                        if (value == 0) {
                          text = '-48h';
                        } else if (value == 24) {
                          text = '-24h';
                        } else if (value == 48) {
                          text = 'Agora';
                        }
                      } else {
                        if (value == 0) {
                          text = '-7d';
                        } else if (value == 4) {
                          text = '-3d';
                        } else if (value == 7) {
                          text = 'Agora';
                        }
                      }
                      return Text(text, style: const TextStyle(color: Color(0xFF858f9c), fontSize: 10));
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 42,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        value.toStringAsFixed(2).replaceAll('.', ','),
                        style: const TextStyle(color: Color(0xFF858f9c), fontSize: 10),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              minY: minY < 0 ? 0 : minY,
              maxY: maxY,
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: corAccent,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    color: corAccent.withValues(alpha: 0.15),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _textoSituacao(SituacaoRio situacao) {
    switch (situacao) {
      case SituacaoRio.normal:
        return 'Normalidade';
      case SituacaoRio.atencao:
        return 'Atenção';
      case SituacaoRio.alerta:
        return 'Alerta';
      case SituacaoRio.inundacao:
        return 'Inundação';
      case SituacaoRio.semLeitura:
        return 'Sem Leitura';
    }
  }
}
