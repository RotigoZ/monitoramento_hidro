enum SituacaoRio { normal, atencao, alerta, inundacao, semLeitura }

enum SituacaoChuva { normal, atencao, alerta, emergencia, incompleta }

class Estacao {
  final String id;
  final String nome;
  final String regiao;
  final String municipio;
  final String bacia;
  final String? tipo;
  final double nivelAtualMetros;
  final String? tendenciaNivel;
  final double chuva1hMm;
  final double chuva6hMm;
  final double chuva24hMm;
  final double chuva48hMm;
  final double chuva7DiasMm;
  final bool chuva24hDisponivel;
  final bool chuva48hDisponivel;
  final double? temperatura;
  final double? umidade;
  final double? ventoVelocidade;
  final String? timestamp;
  final bool chuvaHomologada;
  final bool rioHomologado;
  final double? latitude;
  final double? longitude;
  final bool temRiscoAlagamento;
  final bool isAtrasado;
  final SituacaoRio situacao;

  Estacao({
    required this.id,
    required this.nome,
    required this.regiao,
    required this.municipio,
    required this.bacia,
    this.tipo,
    required this.nivelAtualMetros,
    this.tendenciaNivel,
    required this.chuva1hMm,
    required this.chuva6hMm,
    required this.chuva24hMm,
    required this.chuva48hMm,
    required this.chuva7DiasMm,
    this.chuva24hDisponivel = true,
    this.chuva48hDisponivel = true,
    this.temperatura,
    this.umidade,
    this.ventoVelocidade,
    this.timestamp,
    required this.chuvaHomologada,
    required this.rioHomologado,
    this.latitude,
    this.longitude,
    required this.temRiscoAlagamento,
    required this.isAtrasado,
    required this.situacao,
  });

  SituacaoChuva get situacaoChuva {
    var encontrouMedicao = false;
    var maiorNivel = SituacaoChuva.normal;

    void considerar(double valor, bool disponivel, bool is24h) {
      if (!disponivel) return;
      encontrouMedicao = true;

      final nivel = is24h
          ? _classificarAcumulado24h(valor)
          : _classificarAcumulado48h(valor);
      if (nivel.index > maiorNivel.index) maiorNivel = nivel;
    }

    considerar(chuva24hMm, chuva24hDisponivel, true);
    considerar(chuva48hMm, chuva48hDisponivel, false);

    if (!encontrouMedicao ||
        (!chuva24hDisponivel && maiorNivel == SituacaoChuva.normal) ||
        (!chuva48hDisponivel && maiorNivel == SituacaoChuva.normal)) {
      return SituacaoChuva.incompleta;
    }
    return maiorNivel;
  }

  static SituacaoChuva _classificarAcumulado24h(double valor) {
    if (valor >= 80) return SituacaoChuva.emergencia;
    if (valor >= 50) return SituacaoChuva.alerta;
    if (valor >= 30) return SituacaoChuva.atencao;
    return SituacaoChuva.normal;
  }

  static SituacaoChuva _classificarAcumulado48h(double valor) {
    if (valor >= 100) return SituacaoChuva.emergencia;
    if (valor >= 70) return SituacaoChuva.alerta;
    if (valor >= 50) return SituacaoChuva.atencao;
    return SituacaoChuva.normal;
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static bool _parseBool(dynamic value, {bool defaultValue = true}) {
    if (value == null) return defaultValue;
    if (value is bool) return value;
    final valStr = value.toString().toLowerCase();
    if (valStr == '1' || valStr == 'true' || valStr == 'sim') return true;
    if (valStr == '0' ||
        valStr == 'false' ||
        valStr == 'nao' ||
        valStr == 'não') {
      return false;
    }
    return defaultValue;
  }

  factory Estacao.fromJson(Map<String, dynamic> json) {
    // 1. Identificação, Nome, Região, Município e Bacia
    final id = json['codigo']?.toString() ?? '';
    final nome = json['name']?['general']?.toString() ?? 'Estação sem nome';
    final regiao =
        json['position']?['filtros']?['outros']?['crepdec']?['nome']?['value']
            ?.toString() ??
        json['position']?['regiao']?.toString() ??
        'Região não informada';

    final municipio =
        json['position']?['municipio']?.toString() ??
        json['position']?['cidade']?.toString() ??
        json['position']?['filtros']?['outros']?['municipio']?['nome']?['value']
            ?.toString() ??
        regiao;

    final bacia =
        json['position']?['bacia']?.toString() ?? 'Bacia não informada';
    final tipo = json['type']?.toString();

    // Coordenadas
    final latitude = _parseDouble(json['position']?['latitude']);
    final longitude = _parseDouble(json['position']?['longitude']);

    // 2. Medições (Nível e Chuva)
    final nivelVal = json['data']?['rio']?['rio_nivel']?['value'];
    var nivel = _parseDouble(nivelVal) ?? 0.0;
    // Se o nível da API vier em centímetros (> 100 cm, ex: 2707 cm = 27,07 m), converte para metros
    if (nivel > 100) {
      nivel = nivel / 100.0;
    }

    final tendenciaBruta =
        json['data']?['rio']?['rio_nivel_tendencia']?['value']?.toString();
    final tendenciaNumerica = double.tryParse(tendenciaBruta ?? '');
    final tendenciaNivel = tendenciaNumerica == null
        ? tendenciaBruta
        : (tendenciaNumerica.abs() < 0.005 ? 0 : tendenciaNumerica)
              .toStringAsFixed(2)
              .replaceAll('.', ',');

    final acumulado =
        json['data']?['chuva']?['acumulado'] as Map<String, dynamic>?;
    final chuva1h = _parseDouble(acumulado?['h001']?['value']);
    final chuva6h = _parseDouble(acumulado?['h006']?['value']);
    final chuva24h = _parseDouble(acumulado?['h024']?['value']);
    final chuva48h = _parseDouble(acumulado?['h048']?['value']);
    final chuva7Dias = _parseDouble(acumulado?['h168']?['value']);

    // Outras medidas
    final temperatura = _parseDouble(
      json['data']?['temperatura']?['atual']?['value'],
    );
    final umidade = _parseDouble(json['data']?['umidade']?['atual']?['value']);
    final ventoVelocidade = _parseDouble(
      json['data']?['vento']?['velocidade_media']?['value'],
    );

    final timestamp = json['timestamp']?.toString();

    // Homologação
    final chuvaHomologada = _parseBool(
      json['data']?['chuva']?['homologacao']?['relacao']?['valido']?['value'],
    );
    final rioHomologado = _parseBool(
      json['data']?['rio']?['homologacao']?['relacao']?['valido']?['value'],
    );

    // 3. Status de Alarme / Risco de Alagamento do Backend (rio_alarmes)
    final statusAlarme = _parseInt(
      json['data']?['rio']?['rio_alarmes']?['inundacao']?['status']?['value'],
    );
    final ativoAlarme = _parseInt(
      json['data']?['rio']?['rio_alarmes']?['inundacao']?['ativo']?['value'],
    );
    final temRiscoAlagamento =
        (statusAlarme != null && statusAlarme > 0) ||
        (ativoAlarme != null && ativoAlarme == 1);

    // HM-09: Verificação se os dados do timestamp estão atrasados (> 2 horas de diferença)
    bool isAtrasado = false;
    if (timestamp != null) {
      try {
        final dt = DateTime.parse(timestamp);
        final agora = DateTime.now();
        if (agora.difference(dt).inHours.abs() > 2) {
          isAtrasado = true;
        }
      } catch (_) {}
    }

    // Status da Situação
    SituacaoRio situacao;
    if (nivelVal == null) {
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
      id: id,
      nome: nome,
      regiao: regiao,
      municipio: municipio,
      bacia: bacia,
      tipo: tipo,
      nivelAtualMetros: nivel,
      tendenciaNivel: tendenciaNivel,
      chuva1hMm: chuva1h ?? 0.0,
      chuva6hMm: chuva6h ?? 0.0,
      chuva24hMm: chuva24h ?? 0.0,
      chuva48hMm: chuva48h ?? 0.0,
      chuva7DiasMm: chuva7Dias ?? 0.0,
      chuva24hDisponivel: chuva24h != null,
      chuva48hDisponivel: chuva48h != null,
      temperatura: temperatura,
      umidade: umidade,
      ventoVelocidade: ventoVelocidade,
      timestamp: timestamp,
      chuvaHomologada: chuvaHomologada,
      rioHomologado: rioHomologado,
      latitude: latitude,
      longitude: longitude,
      temRiscoAlagamento: temRiscoAlagamento,
      isAtrasado: isAtrasado,
      situacao: situacao,
    );
  }
}
