import 'package:flutter_test/flutter_test.dart';
import 'package:monitoramento_hidro/data/services/defesa_civil_api_service.dart';

void main() {
  group('DefesaCivilApiService histórico', () {
    final agora = DateTime.utc(2026, 11, 29, 12);

    test('constrói variáveis de 24 horas no horário de Brasília', () {
      final variaveis = DefesaCivilApiService.montarVariaveisHistorico(
        codigo: 'DCRS-00001',
        periodo: '24h',
        agora: agora,
      );

      expect(variaveis, {
        'stationCode': 'DCRS-00001',
        'startDate': '2026-11-28 09:00:00',
        'endDate': '2026-11-29 09:00:00',
        'interval': 'HOUR_1',
      });
    });

    test('escolhe agregações adequadas para 48 horas e sete dias', () {
      expect(
        DefesaCivilApiService.montarVariaveisHistorico(
          codigo: 'DCRS-00001',
          periodo: '48h',
          agora: agora,
        )['interval'],
        'HOUR_3',
      );
      expect(
        DefesaCivilApiService.montarVariaveisHistorico(
          codigo: 'DCRS-00001',
          periodo: '7 dias',
          agora: agora,
        )['interval'],
        'HOUR_6',
      );
    });

    test(
      'converte resposta JSON em pontos cronológicos e ignora valores nulos',
      () {
        final pontos = DefesaCivilApiService.parseHistorico({
          'items': [
            {'ts': '2026-11-29T10:00:00.000', 'rio_nivel': 28.0},
            {'ts': '2026-11-29T09:00:00.000', 'rio_nivel': 27.5},
            {'ts': '2026-11-29T11:00:00.000', 'rio_nivel': null},
          ],
        });

        expect(pontos, hasLength(2));
        expect(pontos.first.horario.hour, 9);
        expect(pontos.first.nivelMetros, 27.5);
        expect(pontos.last.horario.hour, 10);
      },
    );

    test('retorna lista vazia quando o período não tem medições', () {
      expect(DefesaCivilApiService.parseHistorico({'items': []}), isEmpty);
      expect(
        DefesaCivilApiService.parseHistorico({
          'items': [
            {'ts': '2026-11-29T11:00:00.000', 'rio_nivel': null},
          ],
        }),
        isEmpty,
      );
    });

    test('falha quando a resposta da API não tem o formato esperado', () {
      expect(
        () => DefesaCivilApiService.parseHistorico({'items': 'inválido'}),
        throwsStateError,
      );
    });

    test('rejeita período que a interface não oferece', () {
      expect(
        () => DefesaCivilApiService.montarVariaveisHistorico(
          codigo: 'DCRS-00001',
          periodo: '30 dias',
          agora: agora,
        ),
        throwsArgumentError,
      );
    });
  });
}
