import 'package:flutter/material.dart';
import '../models/linea_trufi.dart';
import '../theme/app_theme.dart';

/// Pantalla de detalle que muestra toda la información de una línea de trufi.
/// Incluye foto del trufi, datos de ruta, horarios y mapa.
/// Cumple con la Historia de Usuario 3 del Sprint 1.
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  Color _getColor(String hex) {
    try {
      final cleaned = hex.replaceAll('#', '');
      return Color(int.parse('FF$cleaned', radix: 16));
    } catch (_) {
      return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final linea = ModalRoute.of(context)!.settings.arguments as LineaTrufi;
    final color = _getColor(linea.color);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Hero header con imagen del trufi
          SliverAppBar(
            expandedHeight: size.height * 0.35,
            pinned: true,
            stretch: true,
            backgroundColor: color,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Imagen del trufi
                  Image.asset(
                    linea.fotoTrufi,
                    fit: BoxFit.cover,
                  ),
                  // Gradiente oscuro sobre la imagen
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          color.withValues(alpha: 0.85),
                        ],
                        stops: const [0.3, 1.0],
                      ),
                    ),
                  ),
                  // Información sobre la imagen
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Badge número de línea
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Text(
                            'Línea ${linea.numeroLinea}',
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w800,
                              fontSize: 20,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          linea.nombre,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 26,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Contenido del detalle
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sección: Ruta
                  _SectionTitle(
                    icon: Icons.route_rounded,
                    title: 'Recorrido',
                    color: color,
                  ),
                  const SizedBox(height: 10),
                  _InfoCard(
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

                  // Sección: Paradas
                  _SectionTitle(
                    icon: Icons.location_on_rounded,
                    title: 'Paradas',
                    color: color,
                  ),
                  const SizedBox(height: 10),
                  _InfoCard(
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
                            decoration: BoxDecoration(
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
                  ),
                  const SizedBox(height: 24),

                  // Sección: Horario y Circulación
                  _SectionTitle(
                    icon: Icons.schedule_rounded,
                    title: 'Horario y Circulación',
                    color: color,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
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
                          icon: Icons.swap_horiz_rounded,
                          label: 'Circulación',
                          value: linea.circulacion,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Sección: Tipo de línea
                  _SectionTitle(
                    icon: Icons.category_rounded,
                    title: 'Tipo de Línea',
                    color: color,
                  ),
                  const SizedBox(height: 10),
                  _InfoCard(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: linea.tipo == 'normal'
                                ? AppColors.primary.withValues(alpha: 0.1)
                                : AppColors.accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                linea.tipo == 'normal'
                                    ? Icons.directions_bus_rounded
                                    : Icons.star_rounded,
                                size: 20,
                                color: linea.tipo == 'normal'
                                    ? AppColors.primary
                                    : AppColors.accent,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                linea.tipo == 'normal'
                                    ? 'Línea Normal'
                                    : 'Línea Especial',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: linea.tipo == 'normal'
                                      ? AppColors.primary
                                      : AppColors.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Sección: Mapa de la Ruta
                  _SectionTitle(
                    icon: Icons.map_rounded,
                    title: 'Mapa de la Ruta',
                    color: color,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(maxHeight: 300),
                    decoration: BoxDecoration(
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
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Título de sección con ícono
class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 17,
              ),
        ),
      ],
    );
  }
}

/// Tarjeta de información genérica
class _InfoCard extends StatelessWidget {
  final Widget child;

  const _InfoCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Fila de parada (salida/final)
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
        Icon(icon, size: 24, color: color),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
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

/// Tarjeta de estadística (horario inicio, final, circulación)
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
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
