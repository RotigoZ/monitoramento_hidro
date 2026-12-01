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

    test('Classifica chuva pelos limiares de 24h e 48h', () {
      Estacao criarEstacao(double chuva24h, double chuva48h) {
        return Estacao.fromJson({
          'data': {
            'chuva': {
              'acumulado': {
                'h024': {'value': chuva24h},
                'h048': {'value': chuva48h},
              },
            },
          },
        });
      }

      expect(criarEstacao(29.9, 49.9).situacaoChuva, SituacaoChuva.normal);
      expect(criarEstacao(30, 0).situacaoChuva, SituacaoChuva.atencao);
      expect(criarEstacao(0, 70).situacaoChuva, SituacaoChuva.alerta);
      expect(criarEstacao(80, 100).situacaoChuva, SituacaoChuva.emergencia);
    });

    test('Exibe o maior nível de chuva atingido entre 24h e 48h', () {
      final estacao = Estacao.fromJson({
        'data': {
          'chuva': {
            'acumulado': {
              'h024': {'value': 55},
              'h048': {'value': 105},
            },
          },
        },
      });

      expect(estacao.situacaoChuva, SituacaoChuva.emergencia);
    });

    test('Não classifica como normal quando faltam acumulados', () {
      final estacaoSemDados = Estacao.fromJson({});
      final estacaoComUmPeriodo = Estacao.fromJson({
        'data': {
          'chuva': {
            'acumulado': {
              'h024': {'value': 0},
            },
          },
        },
      });

      expect(estacaoSemDados.situacaoChuva, SituacaoChuva.incompleta);
      expect(estacaoComUmPeriodo.situacaoChuva, SituacaoChuva.incompleta);
    });
  });
}
