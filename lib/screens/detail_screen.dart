import 'package:flutter/material.dart';

import '../core/utils/color_utils.dart';
import '../models/linea_trufi.dart';
import '../theme/app_theme.dart';
import '../widgets/detail/detail_header.dart';
import '../widgets/detail/detail_info_card.dart';
import '../widgets/detail/detail_map_card.dart';
import '../widgets/detail/detail_schedule_section.dart';
import '../widgets/detail/detail_section_title.dart';
import '../widgets/detail/detail_stops_card.dart';
import '../widgets/detail/detail_type_card.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final linea = ModalRoute.of(context)?.settings.arguments;

    if (linea is! LineaTrufi) {
      return const _InvalidDetailScreen();
    }

    final color = ColorUtils.fromHex(linea.color);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          DetailHeader(
            linea: linea,
            color: color,
          ),

          SliverToBoxAdapter(
            child: _DetailContent(
              linea: linea,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  final LineaTrufi linea;
  final Color color;

  const _DetailContent({
    required this.linea,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DetailSectionTitle(
            icon: Icons.route_rounded,
            title: 'Recorrido',
            color: color,
          ),
          const SizedBox(height: 10),
          DetailInfoCard(
            child: Text(
              linea.recorrido,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppColors.textPrimary,
              ),
            ),
          ),

          const SizedBox(height: 24),

          DetailSectionTitle(
            icon: Icons.location_on_rounded,
            title: 'Paradas',
            color: color,
          ),
          const SizedBox(height: 10),
          DetailStopsCard(linea: linea),

          const SizedBox(height: 24),

          DetailSectionTitle(
            icon: Icons.schedule_rounded,
            title: 'Horario y Circulación',
            color: color,
          ),
          const SizedBox(height: 10),
          DetailScheduleSection(
            linea: linea,
            color: color,
          ),

          const SizedBox(height: 24),

          DetailSectionTitle(
            icon: Icons.category_rounded,
            title: 'Tipo de Línea',
            color: color,
          ),
          const SizedBox(height: 10),
          DetailTypeCard(linea: linea),

          const SizedBox(height: 24),

          DetailSectionTitle(
            icon: Icons.map_rounded,
            title: 'Mapa de la Ruta',
            color: color,
          ),
          const SizedBox(height: 10),
          DetailMapCard(
            linea: linea,
            color: color,
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _InvalidDetailScreen extends StatelessWidget {
  const _InvalidDetailScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detalle de línea'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 70,
                color: AppColors.error,
              ),
              const SizedBox(height: 16),
              Text(
                'No se pudo cargar el detalle',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'No se recibió una línea válida para mostrar.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Volver'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}