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
            title: Text(
              estacao.nome,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            backgroundColor: surfaceDark,
            elevation: 0,
            centerTitle: false,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  viewModel.isFavorito
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: viewModel.isFavorito ? Colors.amber : Colors.white70,
                ),
                onPressed: viewModel.alternarFavorito,
                tooltip: viewModel.isFavorito
                    ? 'Remover dos favoritos'
                    : 'Adicionar aos favoritos',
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
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF858f9c),
                    ),
                  ),
                ],

                // HM-08: Banner de Risco de Alagamento do Backend (Sleek e compacto)
                if (estacao.temRiscoAlagamento) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.shade900.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.red.shade400.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.red.shade300,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Potencial Risco de Alagamento',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade300,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // HM-09: Banner de Dados Atrasados
                if (estacao.isAtrasado) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade900.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.amber.shade700.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.access_time_filled_rounded,
                          color: Colors.amber.shade300,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Transmissão Atrasada: Dados recebidos há mais de 2 horas.',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.amber.shade300,
                            ),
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
                    side: BorderSide(
                      color: corStatus.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Nível Atual',
                              style: TextStyle(color: Color(0xFF858f9c)),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${estacao.nivelAtualMetros.toStringAsFixed(2).replaceAll('.', ',')} m',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        if (estacao.tendenciaNivel != null)
                          Tooltip(
                            message: 'Tendência informada pela API para o nível do rio',
                            child: Chip(
                              label: Text(
                                'Tendência: ${estacao.tendenciaNivel}',
                              ),
                              backgroundColor: const Color(0xFF344c4f),
                              labelStyle: const TextStyle(color: Colors.white),
                            ),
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
                        Icon(
                          Icons.info_outline,
                          size: 14,
                          color: Colors.orange,
                        ),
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
                        Icon(
                          Icons.info_outline,
                          size: 14,
                          color: Colors.orange,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Aviso: Dados de chuva não homologados.',
                          style: TextStyle(fontSize: 12, color: Colors.orange),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),

                const Text(
                  'Alerta por chuva acumulada',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _buildSituacaoChuva(estacao),
                const SizedBox(height: 8),
                Card(
                  elevation: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLimiarChuva(
                          'Normal',
                          Colors.green,
                          'Nenhum dos limiares de 24h ou 48h foi atingido',
                        ),
                        const SizedBox(height: 12),
                        _buildLimiarChuva(
                          'Atenção',
                          Colors.amber,
                          '24h ≥ 30 mm · 48h ≥ 50 mm · 72h ≥ 60 mm',
                        ),
                        const SizedBox(height: 12),
                        _buildLimiarChuva(
                          'Alerta',
                          Colors.deepOrange,
                          '24h ≥ 50 mm · 48h ≥ 70 mm · 72h ≥ 90 mm',
                        ),
                        const SizedBox(height: 12),
                        _buildLimiarChuva(
                          'Emergência',
                          Colors.red.shade400,
                          '24h ≥ 80 mm · 48h ≥ 100 mm · 72h ≥ 120 mm',
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'O maior nível atingido entre os critérios '
                          'avaliados é exibido.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF858f9c),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 4. Outras Medidas
                if (estacao.temperatura != null ||
                    estacao.umidade != null ||
                    estacao.ventoVelocidade != null) ...[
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
                            _buildMedidaItem(
                              Icons.thermostat,
                              'Temperatura',
                              '${estacao.temperatura!.toStringAsFixed(1)} °C',
                              corStatus,
                            ),
                          if (estacao.umidade != null)
                            _buildMedidaItem(
                              Icons.water_drop,
                              'Umidade',
                              '${estacao.umidade!.toStringAsFixed(0)} %',
                              corStatus,
                            ),
                          if (estacao.ventoVelocidade != null)
                            _buildMedidaItem(
                              Icons.air,
                              'Vento',
                              '${estacao.ventoVelocidade!.toStringAsFixed(1)} km/h',
                              corStatus,
                            ),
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
                          color: selecionado
                              ? Colors.white
                              : const Color(0xFF858f9c),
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
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF858f9c)),
        ),
        const SizedBox(height: 4),
        Text(
          valor.toStringAsFixed(1).replaceAll('.', ','),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildLimiarChuva(String nivel, Color cor, String criterio) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          nivel,
          style: TextStyle(fontWeight: FontWeight.bold, color: cor),
        ),
        const SizedBox(height: 4),
        Text(criterio, style: const TextStyle(fontSize: 13)),
      ],
    );
  }

  Widget _buildSituacaoChuva(Estacao estacao) {
    final situacao = estacao.situacaoChuva;
    final (texto, cor) = switch (situacao) {
      SituacaoChuva.normal => ('Normal — nos períodos avaliados', Colors.green),
      SituacaoChuva.atencao => ('Atenção', Colors.amber),
      SituacaoChuva.alerta => ('Alerta', Colors.deepOrange),
      SituacaoChuva.emergencia => ('Emergência', Colors.red),
      SituacaoChuva.incompleta => ('Dados insuficientes', Colors.grey),
    };

    final criteriosAtingidos = <String>[];
    if (situacao != SituacaoChuva.normal &&
        situacao != SituacaoChuva.incompleta) {
      final (limiar24h, limiar48h) = switch (situacao) {
        SituacaoChuva.atencao => (30.0, 50.0),
        SituacaoChuva.alerta => (50.0, 70.0),
        SituacaoChuva.emergencia => (80.0, 100.0),
        _ => (double.infinity, double.infinity),
      };
      if (estacao.chuva24hDisponivel && estacao.chuva24hMm >= limiar24h) {
        criteriosAtingidos.add(
          '24h: ${_formatarChuva(estacao.chuva24hMm)} mm '
          '(limiar ${_formatarChuva(limiar24h)} mm)',
        );
      }
      if (estacao.chuva48hDisponivel && estacao.chuva48hMm >= limiar48h) {
        criteriosAtingidos.add(
          '48h: ${_formatarChuva(estacao.chuva48hMm)} mm '
          '(limiar ${_formatarChuva(limiar48h)} mm)',
        );
      }
    }

    final detalhe = situacao == SituacaoChuva.normal
        ? 'Nenhum limiar foi atingido em 24h ou 48h.'
        : situacao == SituacaoChuva.incompleta
        ? 'Não há dados suficientes de 24h e 48h para classificar.'
        : criteriosAtingidos.join(' · ');

    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              texto,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: cor,
              ),
            ),
            const SizedBox(height: 6),
            Text(detalhe),
            const SizedBox(height: 8),
            const Text(
              'Calculado com os dados disponíveis de 24h e 48h. O acumulado '
              'de 72h não é fornecido pela API e não foi considerado.',
              style: TextStyle(fontSize: 12, color: Color(0xFF858f9c)),
            ),
          ],
        ),
      ),
    );
  }

  String _formatarChuva(double valor) =>
      valor.toStringAsFixed(1).replaceAll('.', ',');

  Widget _buildMedidaItem(
    IconData icon,
    String label,
    String valor,
    Color corAccent,
  ) {
    return Column(
      children: [
        Icon(icon, color: corAccent),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF858f9c)),
        ),
        const SizedBox(height: 2),
        Text(
          valor,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  List<FlSpot> _gerarPontosHistorico() {
    final pontos = viewModel.pontosHistorico;
    if (pontos.isEmpty) return [];

    final inicio = pontos.first.horario;
    return pontos.map((ponto) {
      final horasDesdeInicio =
          ponto.horario.difference(inicio).inSeconds / 3600;
      return FlSpot(horasDesdeInicio, ponto.nivelMetros);
    }).toList();
  }

  Widget _buildConteudoHistorico(Color corAccent) {
    if (viewModel.carregandoHistorico) {
      return Center(child: CircularProgressIndicator(color: corAccent));
    }

    if (viewModel.erroHistorico != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SelectableText(
                viewModel.erroHistorico!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: viewModel.recarregarHistorico,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final spots = _gerarPontosHistorico();
    if (spots.isEmpty) {
      return const Center(
        child: Text(
          'Não há medições históricas de nível para este período.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    final minY = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b) - 0.2;
    final maxY = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b) + 0.2;
    final maxX = spots.last.x > 0 ? spots.last.x : 1.0;
    String doisDigitos(int valor) => valor.toString().padLeft(2, '0');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Nível do rio em metros · ${viewModel.periodoSelecionado}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF858f9c),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Horários das medições retornadas pela API (horário de Brasília)',
          style: TextStyle(fontSize: 11, color: Color(0xFF858f9c)),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) =>
                    const FlLine(color: Colors.white10, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: maxX / 2,
                    reservedSize: 34,
                    getTitlesWidget: (value, meta) {
                      final proporcao = (value / maxX).clamp(0.0, 1.0);
                      final indice =
                          (proporcao * (viewModel.pontosHistorico.length - 1))
                              .round();
                      final horario = viewModel.pontosHistorico[indice].horario;
                      final texto =
                          '${doisDigitos(horario.day)}/${doisDigitos(horario.month)}\n'
                          '${doisDigitos(horario.hour)}:${doisDigitos(horario.minute)}';
                      return Text(
                        texto,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF858f9c),
                          fontSize: 9,
                        ),
                      );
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
                        style: const TextStyle(
                          color: Color(0xFF858f9c),
                          fontSize: 10,
                        ),
                      );
                    },
                  ),
                ),
              ),
              borderData: FlBorderData(show: false),
              minX: 0,
              maxX: maxX,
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
