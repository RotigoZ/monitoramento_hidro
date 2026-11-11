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

    // Acessa o caminho: data -> tags_data -> qualle_meteorologia
    final listaEstacoes = result.data?['tags_data']?['qualle_meteorologia'] as List<dynamic>?;

    return listaEstacoes ?? [];
  }
}