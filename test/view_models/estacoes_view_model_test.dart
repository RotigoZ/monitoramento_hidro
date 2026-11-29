import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:monitoramento_hidro/data/repositories/estacao_repository.dart';
import 'package:monitoramento_hidro/domain/models/estacao.dart';
import 'package:monitoramento_hidro/ui/estacoes/view_models/estacoes_view_model.dart';

class MockEstacaoRepository implements EstacaoRepository {
  @override
  Future<List<Estacao>> buscarEstacoes() async {
    return [
      Estacao(
        id: '1',
        nome: 'Porto Alegre',
        regiao: 'METROPOLITANA',
        municipio: 'Porto Alegre',
        bacia: 'Guaíba',
        nivelAtualMetros: 3.50,
        chuva1hMm: 0,
        chuva6hMm: 0,
        chuva24hMm: 10,
        chuva48hMm: 20,
        chuva7DiasMm: 30,
        chuvaHomologada: true,
        rioHomologado: true,
        temRiscoAlagamento: true,
        isAtrasado: false,
        situacao: SituacaoRio.inundacao,
      ),
      Estacao(
        id: '2',
        nome: 'Caxias do Sul',
        regiao: 'SERRA',
        municipio: 'Caxias do Sul',
        bacia: 'Taquari',
        nivelAtualMetros: 1.20,
        chuva1hMm: 0,
        chuva6hMm: 0,
        chuva24hMm: 5,
        chuva48hMm: 10,
        chuva7DiasMm: 15,
        chuvaHomologada: true,
        rioHomologado: true,
        temRiscoAlagamento: false,
        isAtrasado: false,
        situacao: SituacaoRio.normal,
      ),
      Estacao(
        id: '3',
        nome: 'Canoas',
        regiao: 'METROPOLITANA',
        municipio: 'Canoas',
        bacia: 'Sinos',
        nivelAtualMetros: 2.10,
        chuva1hMm: 0,
        chuva6hMm: 0,
        chuva24hMm: 25,
        chuva48hMm: 30,
        chuva7DiasMm: 40,
        chuvaHomologada: true,
        rioHomologado: true,
        temRiscoAlagamento: true,
        isAtrasado: false,
        situacao: SituacaoRio.alerta,
      ),
    ];
  }
}

void main() {
  late EstacoesViewModel viewModel;

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  setUp(() {
    viewModel = EstacoesViewModel(MockEstacaoRepository());
  });

  group('EstacoesViewModel Filter & Sort Tests', () {
    test('Deve filtrar estações por busca textual', () async {
      await viewModel.carregarEstacoes();

      viewModel.atualizarBusca('caxias');

      final filtradas = viewModel.estacoesFiltradas;
      expect(filtradas.length, 1);
      expect(filtradas.first.nome, 'Caxias do Sul');
    });

    test('Deve filtrar estações por região', () async {
      await viewModel.carregarEstacoes();

      viewModel.atualizarRegiao('METROPOLITANA');

      final filtradas = viewModel.estacoesFiltradas;
      expect(filtradas.length, 2);
    });

    test('Deve ordenar estações por gravidade e desempate', () async {
      await viewModel.carregarEstacoes();

      viewModel.ordenacaoGravidade = false; // Mais graves primeiro
      viewModel.ordenacaoNome = true; // A - Z

      final filtradas = viewModel.estacoesFiltradas;
      expect(filtradas.first.situacao, SituacaoRio.inundacao);
      expect(filtradas.first.nome, 'Porto Alegre');
      expect(filtradas[1].situacao, SituacaoRio.alerta);
      expect(filtradas.last.situacao, SituacaoRio.normal);
    });
  });
}
