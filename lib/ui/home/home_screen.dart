import 'package:flutter/material.dart';
import '../detalhes/detalhes_screen.dart';
import '../estacoes/widgets/card_estacao.dart';
import '../sobre/sobre_screen.dart';
import 'home_view_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeViewModel viewModel;
  double _turns = 0.0;
  bool _sincronizando = false;

  @override
  void initState() {
    super.initState();
    viewModel = HomeViewModel();
  }

  String _formatarData(String? timestampStr) {
    if (timestampStr == null || timestampStr.isEmpty) return 'Agora mesmo';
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

  String _obterUltimaAtualizacao() {
    if (viewModel.todasEstacoes.isEmpty) return 'Atualizado recentemente';
    final timestamps = viewModel.todasEstacoes
        .map((e) => e.timestamp)
        .where((t) => t != null)
        .cast<String>()
        .toList();
    if (timestamps.isEmpty) return 'Atualizado recentemente';
    timestamps.sort();
    return _formatarData(timestamps.last);
  }

  Future<void> _sincronizarManual(BuildContext context) async {
    if (_sincronizando) return;
    setState(() {
      _sincronizando = true;
      _turns += 1.0;
    });

    final timestampAntigo = _obterUltimaAtualizacao();
    await viewModel.carregarDados();
    final timestampNovo = _obterUltimaAtualizacao();

    setState(() => _sincronizando = false);

    if (!context.mounted) return;

    if (timestampAntigo == timestampNovo) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Os dados já estão na versão mais atualizada!'),
          backgroundColor: Color(0xFF2ca87a),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dados sincronizados com sucesso!'),
          backgroundColor: Color(0xFF2ca87a),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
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
            title: const Text('Início', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            backgroundColor: surfaceDark,
            elevation: 0,
            centerTitle: false,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.info_outline, color: accentGreen),
                tooltip: 'Sobre o aplicativo',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SobreScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: viewModel.carregarDados,
            child: _buildBody(accentGreen, textGray, context),
          ),
        );
      },
    );
  }

  Widget _buildBody(Color accentGreen, Color textGray, BuildContext context) {
    if (viewModel.carregando) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF2ca87a)));
    }

    if (viewModel.mensagemErro != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SelectableText(
                viewModel.mensagemErro!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: viewModel.carregarDados,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // 0. Banner de Horário da Última Consulta / Sincronização
        GestureDetector(
          onTap: () => _sincronizarManual(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF191e27),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accentGreen.withValues(alpha: 0.35), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accentGreen.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: AnimatedRotation(
                    turns: _turns,
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeInOut,
                    child: Icon(Icons.sync_rounded, color: accentGreen, size: 20),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('Última Sincronização', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: textGray)),
                          const SizedBox(width: 6),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(color: Color(0xFF2ca87a), shape: BoxShape.circle),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _obterUltimaAtualizacao(),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.touch_app_outlined, color: textGray.withValues(alpha: 0.8), size: 18),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // 1. Resumo / Contadores por Situação em Grid Moderno
        const Text(
          'Situação Atual das Estações',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 2.1,
          children: [
            _buildCardContador('Inundação', viewModel.totalInundacao, Colors.red.shade600, Icons.warning_rounded),
            _buildCardContador('Alerta', viewModel.totalAlerta, Colors.deepOrange, Icons.error_outline_rounded),
            _buildCardContador('Atenção', viewModel.totalAtencao, Colors.amber.shade700, Icons.report_problem_outlined),
            _buildCardContador('Normalidade', viewModel.totalNormal, accentGreen, Icons.check_circle_outline_rounded),
          ],
        ),
        const SizedBox(height: 24),

        // 2. Estações Críticas (Atenção ou Pior)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Estações em Alerta / Atenção',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF191e27),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${viewModel.estacoesCriticas.length}',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: accentGreen),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (viewModel.estacoesCriticas.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Center(
                child: Text(
                  'Nenhuma estação em situação crítica no momento.',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        else
          ...viewModel.estacoesCriticas.map((estacao) => CardEstacao(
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
                  viewModel.carregarDados();
                },
              )),
        const SizedBox(height: 100), // Espaço reduzido antes da navbar flutuante
      ],
    );
  }

  Widget _buildCardContador(String titulo, int quantidade, Color cor, IconData icone) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF191e27),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: cor.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: cor.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icone, color: cor, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$quantidade',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: cor),
                ),
                const SizedBox(height: 2),
                Text(
                  titulo,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF858f9c)),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
