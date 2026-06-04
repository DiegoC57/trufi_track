import 'package:flutter/material.dart';

import '../../models/linea_trufi.dart';
import '../../theme/app_theme.dart';
import 'detail_info_card.dart';

class DetailStopsCard extends StatelessWidget {
  final LineaTrufi linea;

  const DetailStopsCard({
    super.key,
    required this.linea,
  });

  @override
  Widget build(BuildContext context) {
    return DetailInfoCard(
      child: Column(
        children: [
          _StopRow(
            icon: Icons.trip_origin_rounded,
            label: 'Parada de Salida',
            value: linea.paradaSalida,
            color: AppColors.success,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 11),
            child: Container(
              width: 2,
              height: 24,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.success,
                    AppColors.error,
                  ],
                ),
              ),
            ),
          ),
          _StopRow(
            icon: Icons.location_on_rounded,
            label: 'Parada Final',
            value: linea.paradaFinal,
            color: AppColors.error,
          ),
        ],
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StopRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 24,
          color: color,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}