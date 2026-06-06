import 'package:flutter/material.dart';

import '../../models/linea_trufi.dart';

class DetailHeader extends StatelessWidget {
  final LineaTrufi linea;
  final Color color;

  const DetailHeader({
    super.key,
    required this.linea,
    required this.color,
  });

  bool get _esEspecial => linea.tipo.toLowerCase() == 'especial';

  String get _badgeText {
    return _esEspecial
        ? 'Especial ${linea.numeroLinea}'
        : 'Línea ${linea.numeroLinea}';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return SliverAppBar(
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
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              linea.fotoTrufi,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: color.withValues(alpha: 0.2),
                  child: Icon(
                    _esEspecial
                        ? Icons.nightlight_round
                        : Icons.directions_bus_rounded,
                    size: 90,
                    color: color,
                  ),
                );
              },
            ),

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

            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: _HeaderText(
                badgeText: _badgeText,
                title: linea.nombre,
                color: color,
                esEspecial: _esEspecial,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderText extends StatelessWidget {
  final String badgeText;
  final String title;
  final Color color;
  final bool esEspecial;

  const _HeaderText({
    required this.badgeText,
    required this.title,
    required this.color,
    required this.esEspecial,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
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
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (esEspecial) ...[
                Icon(
                  Icons.star_rounded,
                  color: color,
                  size: 20,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                badgeText,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 26,
          ),
        ),
      ],
    );
  }
}