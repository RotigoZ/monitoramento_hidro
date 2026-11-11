import 'package:flutter/material.dart';
import '../../../domain/models/estacao.dart';
import 'selo_situacao.dart';

class CardEstacao extends StatelessWidget {
  final Estacao estacao;
  final VoidCallback onTap;

  const CardEstacao({
    super.key,
    required this.estacao,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: ListTile(
        onTap: onTap,
        title: Row(
          children: [
            SeloSituacao(situacao: estacao.situacao),
            const SizedBox(width: 8),
            Text(
              estacao.nome,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${estacao.regiao} · ${estacao.bacia}'),
            const SizedBox(height: 4),
            Text(
              'Nível ${estacao.nivelAtualMetros.toStringAsFixed(2).replaceAll('.', ',')} m · ${estacao.chuva24hMm.toStringAsFixed(0)} mm',
              style: const TextStyle(color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}