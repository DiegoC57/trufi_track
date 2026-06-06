import 'package:flutter/material.dart';

import '../../models/linea_trufi.dart';
import '../../theme/app_theme.dart';

class DetailScheduleSection extends StatelessWidget {
  final LineaTrufi linea;
  final Color color;

  const DetailScheduleSection({
    super.key,
    required this.linea,
    required this.color,
  });

  bool get _esEspecial => linea.tipo.toLowerCase() == 'especial';
  bool get _esSoloIda => linea.circulacion.toLowerCase().contains('solo');

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[
      Expanded(
        child: _StatCard(
          icon: Icons.play_circle_outline_rounded,
          label: 'Inicio',
          value: linea.horarioInicio,
          color: AppColors.success,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _StatCard(
          icon: Icons.stop_circle_outlined,
          label: 'Final',
          value: linea.horarioFinal,
          color: AppColors.error,
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _StatCard(
          icon: _esSoloIda
              ? Icons.arrow_forward_rounded
              : Icons.swap_horiz_rounded,
          label: 'Circulación',
          value: linea.circulacion,
          color: color,
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: cards),

        if (_esEspecial) ...[
          const SizedBox(height: 12),
          _SpecialNotice(color: color, isSoloIda: _esSoloIda),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 105),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: color,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SpecialNotice extends StatelessWidget {
  final Color color;
  final bool isSoloIda;

  const _SpecialNotice({required this.color, required this.isSoloIda});

  @override
  Widget build(BuildContext context) {
    final text = isSoloIda
        ? 'Esta línea especial puede tener solo recorrido de ida.'
        : 'Esta línea especial funciona en horarios o zonas específicas.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
