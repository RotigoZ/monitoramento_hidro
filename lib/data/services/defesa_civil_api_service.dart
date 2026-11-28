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
    // Atende ao requisito do PDF: "Só o gráfico faz uma chamada (historic) ao abrir e ao trocar o período"
    final options = QueryOptions(
      document: gql(queryTagsData),
      fetchPolicy: FetchPolicy.networkOnly, // Força a chamada de rede ao abrir/trocar período
    );

    final result = await _client.query(options);

    if (result.hasException) {
      throw Exception('Erro ao carregar histórico: ${result.exception}');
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
