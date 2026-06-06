import 'package:flutter/material.dart';

import '../../core/utils/color_utils.dart';
import '../../theme/app_theme.dart';

class LineaColorSelector extends StatelessWidget {
  final String selectedColor;
  final ValueChanged<String> onChanged;

  const LineaColorSelector({
    super.key,
    required this.selectedColor,
    required this.onChanged,
  });

  static const List<String> colors = [
    '#1565C0',
    '#2E7D32',
    '#D32F2F',
    '#7B1FA2',
    '#EF6C00',
    '#00838F',
    '#0D47A1',
    '#455A64',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Color de la línea',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: colors.map((hex) {
            final color = ColorUtils.fromHex(hex);
            final isSelected = selectedColor == hex;

            return GestureDetector(
              onTap: () => onChanged(hex),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? AppColors.textPrimary : Colors.white,
                    width: isSelected ? 3 : 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                      )
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}