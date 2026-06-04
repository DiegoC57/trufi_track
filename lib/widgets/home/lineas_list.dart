import 'package:flutter/material.dart';

import '../../models/linea_trufi.dart';
import '../linea_card.dart';

class LineasList extends StatelessWidget {
  final List<LineaTrufi> lineas;
  final AnimationController animationController;
  final ValueChanged<LineaTrufi> onTapLinea;

  final bool isAdmin;
  final ValueChanged<LineaTrufi> onEditLinea;
  final ValueChanged<LineaTrufi> onDeleteLinea;

  const LineasList({
    super.key,
    required this.lineas,
    required this.animationController,
    required this.onTapLinea,
    required this.isAdmin,
    required this.onEditLinea,
    required this.onDeleteLinea,
  });

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final linea = lineas[index];

          return AnimatedBuilder(
            animation: animationController,
            builder: (context, child) {
              final delay = (index * 0.08).clamp(0.0, 1.0);

              final animation = Tween<double>(
                begin: 0.0,
                end: 1.0,
              ).animate(
                CurvedAnimation(
                  parent: animationController,
                  curve: Interval(
                    delay,
                    (delay + 0.4).clamp(0.0, 1.0),
                    curve: Curves.easeOutCubic,
                  ),
                ),
              );

              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.15),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: LineaCard(
              linea: linea,
              isAdmin: isAdmin,
              onTap: () => onTapLinea(linea),
              onEdit: () => onEditLinea(linea),
              onDelete: () => onDeleteLinea(linea),
            ),
          );
        },
        childCount: lineas.length,
      ),
    );
  }
}