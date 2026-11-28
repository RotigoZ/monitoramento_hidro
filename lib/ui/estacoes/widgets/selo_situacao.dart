import 'package:flutter/material.dart';
import '../../../domain/models/estacao.dart';

class SeloSituacao extends StatelessWidget {
  final SituacaoRio situacao;

  const SeloSituacao({super.key, required this.situacao});

  Color get _cor {
    switch (situacao) {
      case SituacaoRio.normal:
        return const Color(0xFF2ca87a);
      case SituacaoRio.atencao:
        return Colors.amber.shade700;
      case SituacaoRio.alerta:
        return Colors.deepOrange;
      case SituacaoRio.inundacao:
        return Colors.red.shade600;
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
