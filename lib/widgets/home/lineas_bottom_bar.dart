import 'package:flutter/material.dart';

import '../../core/enums/tipo_linea_vista.dart';
import '../../theme/app_theme.dart';

class LineasBottomBar extends StatelessWidget {
  final TipoLineaVista tipoActual;
  final ValueChanged<TipoLineaVista> onChanged;

  const LineasBottomBar({
    super.key,
    required this.tipoActual,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final currentIndex = tipoActual.esNormal ? 0 : 1;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) {
            onChanged(
              index == 0 ? TipoLineaVista.normal : TipoLineaVista.especial,
            );
          },
          backgroundColor: AppColors.surface,
          elevation: 0,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.directions_bus_rounded),
              label: 'Normales',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.nightlight_round),
              label: 'Especiales',
            ),
          ],
        ),
      ),
    );
  }
}