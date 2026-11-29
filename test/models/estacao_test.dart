import 'package:flutter_test/flutter_test.dart';
import 'package:monitoramento_hidro/domain/models/estacao.dart';

void main() {
  group('Estacao Model Tests', () {
    test('Deve desserializar JSON da API da Defesa Civil RS corretamente', () {
      final json = {
        'codigo': '12345',
        'name': {'general': 'Estação Teste Guaíba'},
        'position': {
          'regiao': 'METROPOLITANA',
          'bacia': 'Bacia do Guaíba',
          'latitude': -30.0346,
          'longitude': -51.2177,
        },
        'data': {
          'rio': {
            'rio_nivel': {'value': 275.0},
            'rio_nivel_tendencia': {'value': 'subindo'},
            'rio_alarmes': {
              'inundacao': {
                'status': {'value': 1},
                'ativo': {'value': 1},
              },
            },
          },
          'chuva': {
            'acumulado': {
              'h001': {'value': 5.0},
              'h006': {'value': 15.0},
              'h024': {'value': 45.0},
              'h048': {'value': 60.0},
              'h168': {'value': 120.0},
            },
          },
        },
        'timestamp': DateTime.now().toIso8601String(),
      };

      final estacao = Estacao.fromJson(json);

      expect(estacao.id, '12345');
      expect(estacao.nome, 'Estação Teste Guaíba');
      expect(estacao.regiao, 'METROPOLITANA');
      expect(estacao.bacia, 'Bacia do Guaíba');
      expect(
        estacao.nivelAtualMetros,
        2.75,
      ); // Convertido de cm (> 100) para metros
      expect(estacao.tendenciaNivel, 'subindo');
      expect(estacao.chuva24hMm, 45.0);
      expect(estacao.situacao, SituacaoRio.atencao);
      expect(estacao.temRiscoAlagamento, isTrue);
      expect(estacao.isAtrasado, isFalse);
    });

    test('Deve converter nível enviado em centímetros (>100) para metros', () {
      final json = {
        'codigo': '555',
        'data': {
          'rio': {
            'rio_nivel': {'value': 2707.0},
          },
        },
      };

      final estacao = Estacao.fromJson(json);
      expect(estacao.nivelAtualMetros, 27.07);
    });

    test('Deve limitar a tendência numérica a duas casas decimais', () {
      final estacao = Estacao.fromJson({
        'data': {
          'rio': {
            'rio_nivel_tendencia': {'value': 0.123456789},
          },
        },
      });

      expect(estacao.tendenciaNivel, '0,12');
    });

    test('Deve lidar com dados ausentes sem lançar exceções', () {
      final json = <String, dynamic>{};

      final estacao = Estacao.fromJson(json);

      expect(estacao.id, '');
      expect(estacao.nome, 'Estação sem nome');
      expect(estacao.situacao, SituacaoRio.semLeitura);
      expect(estacao.nivelAtualMetros, 0.0);
    });
  });
}
