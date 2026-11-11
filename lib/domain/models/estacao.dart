enum SituacaoRio { normal, atencao, alerta, inundacao, semLeitura }

class Estacao {
  final String id;
  final String nome;
  final String regiao;
  final String bacia;
  final double nivelAtualMetros;
  final double chuva24hMm;
  final SituacaoRio situacao;

  Estacao({
    required this.id,
    required this.nome,
    required this.regiao,
    required this.bacia,
    required this.nivelAtualMetros,
    required this.chuva24hMm,
    required this.situacao,
  });

  factory Estacao.fromJson(Map<String, dynamic> json) {
    // 1. Nome e Região
    final nome = json['name']?['general'] as String? ?? 'Estação sem nome';
    final regiao = json['position']?['filtros']?['outros']?['crepdec']?['nome']?['value'] as String? ??
        json['position']?['regiao'] as String? ??
        'Região não informada';
    final bacia = json['position']?['bacia'] as String? ?? 'Bacia não informada';

    // 2. Medições (Nível e Chuva)
    final nivel = (json['data']?['rio']?['rio_nivel']?['value'] as num?)?.toDouble() ?? 0.0;
    final chuva24h = (json['data']?['chuva']?['acumulado']?['h024']?['value'] as num?)?.toDouble() ?? 0.0;

    // 3. Status da Situação
    final statusAlarme = json['data']?['rio']?['rio_alarmes']?['inundacao']?['status']?['value'] as int?;
    SituacaoRio situacao;

    if (json['data']?['rio']?['rio_nivel']?['value'] == null) {
      situacao = SituacaoRio.semLeitura;
    } else if (statusAlarme == 1) {
      situacao = SituacaoRio.atencao;
    } else if (statusAlarme == 2) {
      situacao = SituacaoRio.alerta;
    } else if (statusAlarme == 3) {
      situacao = SituacaoRio.inundacao;
    } else {
      situacao = SituacaoRio.normal;
    }

    return Estacao(
      id: json['codigo'] as String? ?? '',
      nome: nome,
      regiao: regiao,
      bacia: bacia,
      nivelAtualMetros: nivel,
      chuva24hMm: chuva24h,
      situacao: situacao,
    );
  }
}