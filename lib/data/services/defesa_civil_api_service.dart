import 'package:graphql/client.dart';
import 'queries.dart';

class DefesaCivilApiService {
  final GraphQLClient _client;

  DefesaCivilApiService()
      : _client = GraphQLClient(
    link: HttpLink('https://redehidrometeorologica.defesacivil.rs.gov.br/graphql'),
    cache: GraphQLCache(store: InMemoryStore()),
  );

  Future<List<dynamic>> buscarDadosBrutosEstacoes() async {
    final options = QueryOptions(
      document: gql(queryTagsData),
    );

    final result = await _client.query(options);

    if (result.hasException) {
      throw Exception('Erro ao conectar à API da Defesa Civil: ${result.exception}');
    }

    final listaEstacoes = result.data?['tags_data']?['qualle_meteorologia'] as List<dynamic>?;

    return listaEstacoes ?? [];
  }

  Future<Map<String, dynamic>?> buscarHistoricoEstacao(String codigo, String periodo) async {
    // 1. Tenta a query `historic` específica de série temporal
    try {
      final optionsHistoric = QueryOptions(
        document: gql(queryHistoric),
        variables: {
          'codigo': codigo,
          'periodo': periodo,
        },
        fetchPolicy: FetchPolicy.networkOnly,
      );

      final resultHistoric = await _client.query(optionsHistoric);
      if (!resultHistoric.hasException && resultHistoric.data != null) {
        return resultHistoric.data;
      }
    } catch (_) {}

    // 2. Fallback: Consulta o nó em `tags_data`
    final options = QueryOptions(
      document: gql(queryTagsData),
      fetchPolicy: FetchPolicy.networkOnly,
    );

    final result = await _client.query(options);

    if (result.hasException) {
      throw Exception('Erro ao carregar histórico da estação $codigo: ${result.exception}');
    }

    final listaEstacoes = result.data?['tags_data']?['qualle_meteorologia'] as List<dynamic>? ?? [];
    for (var estacao in listaEstacoes) {
      if (estacao['codigo']?.toString() == codigo) {
        return estacao as Map<String, dynamic>;
      }
    }

    return null;
  }
}
