import 'package:flutter/material.dart';
import '../../../domain/models/estacao.dart';

class CardEstacao extends StatelessWidget {
  final Estacao estacao;
  final VoidCallback onTap;
  final bool isFavorito;
  final VoidCallback? onFavoritoToggle;

  const CardEstacao({
    super.key,
    required this.estacao,
    required this.onTap,
    this.isFavorito = false,
    this.onFavoritoToggle,
  });

  Color _corSituacao(SituacaoRio situacao) {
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
    const surfaceDark = Color(0xFF191e27);
    final corStatus = _corSituacao(estacao.situacao);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      decoration: BoxDecoration(
        color: surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(color: corStatus, width: 5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        onTap: onTap,
        title: Text(
          estacao.nome,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 15,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${estacao.regiao} · ${estacao.bacia}',
              style: const TextStyle(color: Color(0xFF858f9c), fontSize: 13),
            ),
            const SizedBox(height: 6),
            Text(
              'Nível ${estacao.nivelAtualMetros.toStringAsFixed(2).replaceAll('.', ',')} m · ${estacao.chuva24hMm.toStringAsFixed(0)} mm',
              style: TextStyle(
                color: corStatus,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            if (estacao.temRiscoAlagamento || estacao.isAtrasado || estacao.situacao == SituacaoRio.semLeitura) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (estacao.temRiscoAlagamento)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.red.shade900.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade400.withValues(alpha: 0.3), width: 0.8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.warning_amber_rounded, size: 12, color: Colors.redAccent),
                          SizedBox(width: 4),
                          Text(
                            'Risco de Alagamento',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.redAccent),
                          ),
                        ],
                      ),
                    ),
                  if (estacao.isAtrasado)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade900.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.amber.shade700.withValues(alpha: 0.3), width: 0.8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.access_time_rounded, size: 12, color: Colors.amber),
                          SizedBox(width: 4),
                          Text(
                            'Dados Atrasados',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber),
                          ),
                        ],
                      ),
                    ),
                  if (estacao.situacao == SituacaoRio.semLeitura)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade800.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.error_outline_rounded, size: 12, color: Colors.white70),
                          SizedBox(width: 4),
                          Text(
                            'Dados Ausentes',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
        trailing: onFavoritoToggle != null
            ? IconButton(
                icon: Icon(
                  isFavorito ? Icons.star_rounded : Icons.star_border_rounded,
                  color: isFavorito ? Colors.amber : const Color(0xFF858f9c),
                  size: 24,
                ),
                onPressed: onFavoritoToggle,
                tooltip: isFavorito ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
              )
            : null,
      ),
    );
  }
}
