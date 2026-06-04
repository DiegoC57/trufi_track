import 'package:flutter/material.dart';

import '../../core/utils/color_utils.dart';
import '../../models/linea_trufi.dart';
import '../../theme/app_theme.dart';

class AdminLineaCard extends StatelessWidget {
  final LineaTrufi linea;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AdminLineaCard({
    super.key,
    required this.linea,
    required this.onEdit,
    required this.onDelete,
  });

  bool get _esEspecial => linea.tipo.toLowerCase() == 'especial';

  @override
  Widget build(BuildContext context) {
    final color = ColorUtils.fromHex(linea.color);

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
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
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
                child: Row(
                  children: [
                    _LineBadge(
                      text: linea.numeroLinea,
                      color: color,
                      isSpecial: _esEspecial,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _LineInfo(
                        linea: linea,
                        color: color,
                        isSpecial: _esEspecial,
                      ),
                    ),
                    const SizedBox(width: 10),
                    _ActionButtons(
                      onEdit: onEdit,
                      onDelete: onDelete,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LineBadge extends StatelessWidget {
  final String text;
  final Color color;
  final bool isSpecial;

  const _LineBadge({
    required this.text,
    required this.color,
    required this.isSpecial,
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
            color: color.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 22,
            ),
          ),
          if (isSpecial)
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

class _LineInfo extends StatelessWidget {
  final LineaTrufi linea;
  final Color color;
  final bool isSpecial;

  const _LineInfo({
    required this.linea,
    required this.color,
    required this.isSpecial,
  });

  @override
  Widget build(BuildContext context) {
    final title = isSpecial
        ? 'Especial ${linea.numeroLinea}'
        : linea.nombre;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              color: color,
              size: 17,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                '${linea.paradaSalida} → ${linea.paradaFinal}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  height: 1.25,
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
            if (!linea.activa)
              const _MiniChip(
                icon: Icons.visibility_off_rounded,
                text: 'Inactiva',
                color: AppColors.error,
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
          Icon(icon, color: color, size: 13),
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

class _ActionButtons extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ActionButtons({
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CircleActionButton(
          icon: Icons.edit_rounded,
          color: AppColors.primary,
          onTap: onEdit,
        ),
        const SizedBox(height: 8),
        _CircleActionButton(
          icon: Icons.delete_outline_rounded,
          color: AppColors.error,
          onTap: onDelete,
        ),
      ],
    );
  }
}

class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _CircleActionButton({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            icon,
            color: color,
            size: 22,
          ),
        ),
      ),
    );
  }
}