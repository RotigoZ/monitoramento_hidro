import '../services/defesa_civil_api_service.dart';
import '../../domain/models/estacao.dart';

class EstacaoRepository {
  final DefesaCivilApiService _apiService = DefesaCivilApiService();

  Future<List<Estacao>> buscarEstacoes() async {
    // Busca a lista de JSONs brutos da API
    final dadosBrutos = await _apiService.buscarDadosBrutosEstacoes();

    // Converte cada JSON da API em um objeto Estacao
    return dadosBrutos
        .map((json) => Estacao.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}