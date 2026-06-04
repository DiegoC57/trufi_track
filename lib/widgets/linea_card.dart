import 'package:flutter/material.dart';

import '../core/utils/color_utils.dart';
import '../models/linea_trufi.dart';
import '../theme/app_theme.dart';

class LineaCard extends StatelessWidget {
  final LineaTrufi linea;
  final VoidCallback onTap;

  final bool isAdmin;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const LineaCard({
    super.key,
    required this.linea,
    required this.onTap,
    this.isAdmin = false,
    this.onEdit,
    this.onDelete,
  });

  bool get _esEspecial => linea.tipo.toLowerCase() == 'especial';

  @override
  Widget build(BuildContext context) {
    final color = ColorUtils.fromHex(linea.color);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                ),
              ),
            ),
            Expanded(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                    child: Row(
                      children: [
                        _LineaBadge(
                          numero: linea.numeroLinea,
                          color: color,
                          esEspecial: _esEspecial,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _LineaInfo(
                            linea: linea,
                            color: color,
                            esEspecial: _esEspecial,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (isAdmin)
                          _AdminActions(
                            onEdit: onEdit,
                            onDelete: onDelete,
                          )
                        else
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textSecondary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LineaBadge extends StatelessWidget {
  final String numero;
  final Color color;
  final bool esEspecial;

  const _LineaBadge({
    required this.numero,
    required this.color,
    required this.esEspecial,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            numero,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 22,
            ),
          ),
          if (esEspecial)
            Positioned(
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'ESP',
                  style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LineaInfo extends StatelessWidget {
  final LineaTrufi linea;
  final Color color;
  final bool esEspecial;

  const _LineaInfo({
    required this.linea,
    required this.color,
    required this.esEspecial,
  });

  @override
  Widget build(BuildContext context) {
    final title = esEspecial ? 'Especial ${linea.numeroLinea}' : linea.nombre;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (!linea.activa)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Inactiva',
                  style: TextStyle(
                    color: AppColors.error,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 17,
              color: color,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                '${linea.paradaSalida} → ${linea.paradaFinal}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _MiniChip(
              icon: Icons.schedule_rounded,
              text: '${linea.horarioInicio} - ${linea.horarioFinal}',
              color: color,
            ),
            _MiniChip(
              icon: linea.circulacion.toLowerCase().contains('solo')
                  ? Icons.arrow_forward_rounded
                  : Icons.swap_horiz_rounded,
              text: linea.circulacion,
              color: color,
            ),
            if (esEspecial)
              _MiniChip(
                icon: Icons.star_rounded,
                text: 'Especial',
                color: color,
              ),
          ],
        ),
      ],
    );
  }
}

class _MiniChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _MiniChip({
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 7,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color,
            size: 13,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminActions extends StatelessWidget {
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _AdminActions({
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ActionButton(
          icon: Icons.edit_rounded,
          color: AppColors.primary,
          onTap: onEdit,
        ),
        const SizedBox(height: 8),
        _ActionButton(
          icon: Icons.delete_outline_rounded,
          color: AppColors.error,
          onTap: onDelete,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: SizedBox(
          width: 38,
          height: 38,
          child: Icon(
            icon,
            color: color,
            size: 21,
          ),
        ),
      ),
    );
  }
}