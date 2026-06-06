import 'package:flutter/material.dart';

import '../../models/linea_trufi.dart';
import '../../theme/app_theme.dart';
import 'detail_info_card.dart';

class DetailTypeCard extends StatelessWidget {
  final LineaTrufi linea;

  const DetailTypeCard({
    super.key,
    required this.linea,
  });

  bool get _esEspecial => linea.tipo.toLowerCase() == 'especial';

  @override
  Widget build(BuildContext context) {
    final color = _esEspecial ? AppColors.accent : AppColors.primary;
    final icon = _esEspecial ? Icons.star_rounded : Icons.directions_bus_rounded;
    final label = _esEspecial ? 'Línea Especial' : 'Línea Normal';

    return DetailInfoCard(
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          _TypeChip(
            icon: icon,
            label: label,
            color: color,
          ),
          if (_esEspecial)
            const _TypeChip(
              icon: Icons.schedule_rounded,
              label: 'Horario especial',
              color: AppColors.accent,
            ),
          if (_esEspecial && linea.circulacion.toLowerCase().contains('solo'))
            const _TypeChip(
              icon: Icons.arrow_forward_rounded,
              label: 'Solo ida',
              color: AppColors.accent,
            ),
        ],
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _TypeChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 20,
            color: color,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}