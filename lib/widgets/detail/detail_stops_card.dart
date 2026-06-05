import 'package:flutter/material.dart';

import '../../models/firebase_route_models.dart';
import '../../models/linea_trufi.dart';
import '../../services/linea_service.dart';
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
    return FutureBuilder<FirebaseRouteDetail?>(
      future: LineaService().obtenerDetalleRuta(linea.id),
      builder: (context, snapshot) {
        final detail = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const DetailInfoCard(
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (detail == null || detail.paradas.isEmpty) {
          return DetailInfoCard(
            child: Column(
              children: [
                _StopRow(
                  icon: Icons.trip_origin_rounded,
                  label: 'Parada de Salida',
                  value: linea.paradaSalida,
                  color: AppColors.success,
                ),
                const SizedBox(height: 12),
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

        return DetailInfoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${detail.paradas.length} paradas desde Firebase',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              ...List.generate(detail.paradas.length, (index) {
                final stop = detail.paradas[index];
                final isFirst = index == 0;
                final isLast = index == detail.paradas.length - 1;
                final color = isFirst
                    ? AppColors.success
                    : isLast
                        ? AppColors.error
                        : AppColors.primary;

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: isLast ? 0 : 12,
                  ),
                  child: _StopRow(
                    icon: isFirst
                        ? Icons.trip_origin_rounded
                        : isLast
                            ? Icons.flag_rounded
                            : Icons.location_on_outlined,
                    label: isFirst
                        ? 'Salida'
                        : isLast
                            ? 'Final'
                            : 'Parada ${index + 1}',
                    value: stop.name,
                    color: color,
                  ),
                );
              }),
            ],
          ),
        );
      },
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 24, color: color),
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
