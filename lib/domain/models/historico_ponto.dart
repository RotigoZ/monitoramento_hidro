class HistoricoPonto {
  final DateTime horario;
  final double nivelMetros;

  const HistoricoPonto({required this.horario, required this.nivelMetros});

  static HistoricoPonto? fromJson(Map<String, dynamic> json) {
    final horarioBruto = json['ts'] ?? json['timestamp'];
    final nivelBruto = json['rio_nivel'] ?? json['nivel'];
    final horario = _parseHorario(horarioBruto);
    final nivel = switch (nivelBruto) {
      num value => value.toDouble(),
      String value => double.tryParse(value),
      _ => null,
    };

    if (horario == null || nivel == null || !nivel.isFinite) return null;

    return HistoricoPonto(horario: horario, nivelMetros: nivel);
  }

  static DateTime? _parseHorario(dynamic valor) {
    if (valor is! String) return null;
    final temFuso = RegExp(
      r'(Z|[+-]\d{2}:\d{2})$',
      caseSensitive: false,
    ).hasMatch(valor);
    return DateTime.tryParse(temFuso ? valor : '${valor}Z');
  }
}
