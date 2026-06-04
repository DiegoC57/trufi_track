import 'package:flutter/material.dart';

import '../../models/linea_trufi.dart';
import '../../theme/app_theme.dart';

class DetailMapCard extends StatelessWidget {
  final LineaTrufi linea;
  final Color color;

  const DetailMapCard({
    super.key,
    required this.linea,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        maxHeight: 300,
        minHeight: 180,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.asset(
          linea.fotoMapa,
          fit: BoxFit.cover,
          width: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return _MapPlaceholder(color: color);
          },
        ),
      ),
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  final Color color;

  const _MapPlaceholder({
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: color.withValues(alpha: 0.08),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.map_outlined,
            color: color,
            size: 52,
          ),
          const SizedBox(height: 10),
          const Text(
            'Mapa no disponible',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Agrega una imagen de ruta desde administración',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}