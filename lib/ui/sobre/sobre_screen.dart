import 'package:flutter/material.dart';

import '../../data/services/notificacao_service.dart';

class SobreScreen extends StatelessWidget {
  const SobreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const surfaceDark = Color(0xFF191e27);
    const textGray = Color(0xFF858f9c);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sobre',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: surfaceDark,
        elevation: 0,
        centerTitle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          // 1. Introdução / O App
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.water_drop,
                        color: Color(0xFF2ca87a),
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Monitoramento Hidro RS',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Aplicativo desenvolvido para o acompanhamento em tempo real dos níveis de rios, precipitações e riscos de enchentes no Estado do Rio Grande do Sul, baseado nos dados oficiais da Casa Militar e Defesa Civil.',
                    style: TextStyle(color: textGray, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Fontes de Dados
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Fontes de Dados',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Os dados exibidos neste aplicativo são provenientes da Rede Hidrometeorológica Oficial e APIs públicas integradas da Defesa Civil do Estado do Rio Grande do Sul.',
                    style: TextStyle(color: textGray, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 3. Critérios e Limites dos Indicadores
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Critérios dos Indicadores',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildItemLegenda(
                    const Color(0xFF2ca87a),
                    'Normalidade',
                    'Níveis dentro da faixa de normalidade esperada para o rio.',
                  ),
                  const SizedBox(height: 8),
                  _buildItemLegenda(
                    Colors.amber.shade700,
                    'Atenção',
                    'Monitoramento redobrado devido a elevação atípica dos níveis ou chuvas intensas.',
                  ),
                  const SizedBox(height: 8),
                  _buildItemLegenda(
                    Colors.deepOrange,
                    'Alerta',
                    'Risco iminente de transbordo ou volumes críticos acumulados.',
                  ),
                  const SizedBox(height: 8),
                  _buildItemLegenda(
                    Colors.red.shade600,
                    'Inundação',
                    'Situação de transbordo consumado ou alagamentos graves na região.',
                  ),
                  const SizedBox(height: 8),
                  _buildItemLegenda(
                    Colors.grey,
                    'Sem Leitura',
                    'Estação temporariamente sem transmissão de dados.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 4. Explicação do Potencial Risco de Alagamento (Backend Defesa Civil)
          Card(
            color: Colors.red.shade900.withValues(alpha: 0.15),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: Colors.red.shade400.withValues(alpha: 0.4),
                width: 1.2,
              ),
            ),
            child: const Padding(
              padding: EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.redAccent,
                        size: 24,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Potencial Risco de Alagamento',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'O alerta de Potencial Risco de Alagamento é um indicador preventivo do backend da Defesa Civil RS. Ele resulta do cruzamento em tempo real do nível do rio com a chuva acumulada na bacia hidrográfica, identificando o risco de cheia antes que o rio transborde.',
                    style: TextStyle(
                      color: Colors.white70,
                      height: 1.4,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 5. Demonstração de Notificação de Teste (Critério de Aceite)
          Card(
            color: const Color(0xFF344c4f).withValues(alpha: 0.3),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFF2ca87a), width: 1.2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.notifications_active_rounded,
                        color: Color(0xFF2ca87a),
                        size: 24,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Notificações de Teste (Critério de Aceite)',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Demonstração do recebimento de notificações de emergência para simular o serviço de disparo de alertas da Defesa Civil.',
                    style: TextStyle(
                      color: Color(0xFF858f9c),
                      height: 1.4,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2ca87a),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      icon: const Icon(Icons.send_rounded, size: 18),
                      label: const Text(
                        'Disparar Notificação de Teste',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: () async {
                        try {
                          final permitido =
                              await NotificacaoService.garantirPermissaoNotificacoes();
                          if (!context.mounted) return;

                          if (!permitido) {
                            final abrirConfiguracoes = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Notificações desativadas'),
                                content: const Text(
                                  'Para receber a notificação de teste, '
                                  'permita notificações para este app. '
                                  'Se o Android não mostrar novamente o '
                                  'pedido de permissão, ative-as nas '
                                  'configurações do aplicativo.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Agora não'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Abrir configurações'),
                                  ),
                                ],
                              ),
                            );
                            if (abrirConfiguracoes == true) {
                              final abriu =
                                  await NotificacaoService.abrirConfiguracoesNotificacoes();
                              if (!abriu && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Não foi possível abrir as configurações '
                                      'de notificações deste aplicativo.',
                                    ),
                                  ),
                                );
                              }
                            }
                            return;
                          }

                          await NotificacaoService.dispararNotificacaoTeste();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Notificação de teste disparada! Verifique a barra de notificações.',
                              ),
                              backgroundColor: Color(0xFF2ca87a),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        } catch (error) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Não foi possível exibir a notificação: $error',
                              ),
                              backgroundColor: Colors.red.shade900,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 6. Aviso Legal (Disclaimer)
          Card(
            color: Colors.amber.shade900.withValues(alpha: 0.15),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: Colors.amber.shade700.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: const Padding(
              padding: EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.amber,
                        size: 24,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Aviso Legal',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'As informações fornecidas por este aplicativo possuem caráter estritamente consultivo e indicativo. Os dados e alertas aqui apresentados não substituem os comunicados oficiais emitidos pela Defesa Civil, Corpo de Bombeiros e órgãos governamentais competentes em situações de emergência.',
                    style: TextStyle(
                      color: Colors.white70,
                      height: 1.4,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemLegenda(Color cor, String titulo, String descricao) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 4),
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                descricao,
                style: const TextStyle(color: Color(0xFF858f9c), fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
