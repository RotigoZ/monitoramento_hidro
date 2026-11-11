import 'package:flutter/material.dart';
import '../../../domain/models/estacao.dart';

class SeloSituacao extends StatelessWidget {
  final SituacaoRio situacao;

  const SeloSituacao({super.key, required this.situacao});

  Color get _cor {
    switch (situacao) {
      case SituacaoRio.normal:
        return Colors.green;
      case SituacaoRio.atencao:
        return Colors.yellow.shade700;
      case SituacaoRio.alerta:
        return Colors.orange;
      case SituacaoRio.inundacao:
        return Colors.red;
      case SituacaoRio.semLeitura:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: _cor,
        shape: BoxShape.circle,
      ),
    );
  }
}