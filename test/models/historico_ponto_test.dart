import 'package:flutter_test/flutter_test.dart';
import 'package:monitoramento_hidro/domain/models/historico_ponto.dart';

void main() {
  group('HistoricoPonto', () {
    test('interpreta timestamp e nível retornados pela API', () {
      final ponto = HistoricoPonto.fromJson({
        'ts': '2026-11-29T09:00:00.000',
        'rio_nivel': 27.24,
        'chuva_mm': 4.5,
      });

      expect(ponto, isNotNull);
      expect(ponto!.horario, DateTime.utc(2026, 11, 29, 9));
      expect(ponto.nivelMetros, 27.24);
    });

    test('ignora itens sem horário ou nível numérico', () {
      expect(HistoricoPonto.fromJson({'rio_nivel': 12.5}), isNull);
      expect(HistoricoPonto.fromJson({'ts': '2026-11-29T09:00:00'}), isNull);
      expect(
        HistoricoPonto.fromJson({'ts': 'data inválida', 'rio_nivel': 12.5}),
        isNull,
      );
    });
  });
}
