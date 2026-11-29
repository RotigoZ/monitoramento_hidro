import 'package:graphql/client.dart';

import '../../domain/models/historico_ponto.dart';
import 'queries.dart';

class DefesaCivilApiService {
  final GraphQLClient _client;

  DefesaCivilApiService()
    : _client = GraphQLClient(
        link: HttpLink(
          'https://redehidrometeorologica.defesacivil.rs.gov.br/graphql',
        ),
        cache: GraphQLCache(store: InMemoryStore()),
      );

  Future<List<dynamic>> buscarDadosBrutosEstacoes() async {
    final options = QueryOptions(document: gql(queryTagsData));

    final result = await _client.query(options);

    if (result.hasException) {
      throw Exception(
        'Erro ao conectar à API da Defesa Civil: ${result.exception}',
      );
    }

    final listaEstacoes =
        result.data?['tags_data']?['qualle_meteorologia'] as List<dynamic>?;

    return listaEstacoes ?? [];
  }

  Future<List<HistoricoPonto>> buscarHistoricoEstacao(
    String codigo,
    String periodo,
  ) async {
    final result = await _client.query(
      QueryOptions(
        document: gql(queryHistoric),
        variables: montarVariaveisHistorico(codigo: codigo, periodo: periodo),
        fetchPolicy: FetchPolicy.networkOnly,
        queryRequestTimeout: const Duration(seconds: 30),
      ),
    );

    if (result.hasException) {
      throw Exception(
        'Erro ao carregar histórico da estação $codigo: ${result.exception}',
      );
    }

    return parseHistorico(result.data?['historic']);
  }

  static List<HistoricoPonto> parseHistorico(dynamic resposta) {
    final itens = switch (resposta) {
      Map<String, dynamic> value => value['items'],
      List<dynamic> value => value,
      _ => null,
    };
    if (itens is! List) {
      throw StateError('A API não retornou uma lista de medições históricas.');
    }

    final pontos =
        itens
            .whereType<Map<String, dynamic>>()
            .map(HistoricoPonto.fromJson)
            .whereType<HistoricoPonto>()
            .toList()
          ..sort((a, b) => a.horario.compareTo(b.horario));

    return pontos;
  }

  static Map<String, Object> montarVariaveisHistorico({
    required String codigo,
    required String periodo,
    DateTime? agora,
  }) {
    final (duracao, intervalo) = switch (periodo) {
      '24h' => (const Duration(hours: 24), 'HOUR_1'),
      '48h' => (const Duration(hours: 48), 'HOUR_3'),
      '7 dias' => (const Duration(days: 7), 'HOUR_6'),
      _ => throw ArgumentError.value(
        periodo,
        'periodo',
        'Período não suportado',
      ),
    };

    final agoraBrasilia = (agora ?? DateTime.now()).toUtc().subtract(
      const Duration(hours: 3),
    );
    final inicioBrasilia = agoraBrasilia.subtract(duracao);

    return {
      'stationCode': codigo,
      'startDate': _formatarDataApi(inicioBrasilia),
      'endDate': _formatarDataApi(agoraBrasilia),
      'interval': intervalo,
    };
  }

  static String _formatarDataApi(DateTime data) {
    String doisDigitos(int valor) => valor.toString().padLeft(2, '0');

    return '${data.year}-${doisDigitos(data.month)}-${doisDigitos(data.day)} '
        '${doisDigitos(data.hour)}:${doisDigitos(data.minute)}:${doisDigitos(data.second)}';
  }
}
