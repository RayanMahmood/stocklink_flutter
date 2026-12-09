import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Gives tiles a readable minimum width before wrapping to another row.
class ResponsiveTiles extends StatelessWidget {
  const ResponsiveTiles({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (children.isEmpty) return const SizedBox.shrink();

        const spacing = 8.0;
        final minimumWidth = 124 * math.max(1.0, textScale);
        final columns =
            ((constraints.maxWidth + spacing) / (minimumWidth + spacing))
                .floor()
                .clamp(1, children.length);
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

/// Chooses columns from the grid viewport and reserves room for scaled text.
class ProductGridLayout extends SliverGridDelegate {
  const ProductGridLayout({
    required this.textScaler,
    required this.spacing,
    required this.baseHeight,
  });

  final TextScaler textScaler;
  final double spacing;
  final double baseHeight;

  @override
  SliverGridLayout getLayout(SliverConstraints constraints) {
    final scale = math.max(1.0, textScaler.scale(14) / 14);
    final minimumWidth = 146 + (scale - 1) * 104;
    final columns =
        ((constraints.crossAxisExtent + spacing) / (minimumWidth + spacing))
            .floor()
            .clamp(1, 4);
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: columns,
      crossAxisSpacing: spacing,
      mainAxisSpacing: spacing,
      mainAxisExtent: baseHeight + (scale - 1) * 156,
    ).getLayout(constraints);
  }

  @override
  bool shouldRelayout(ProductGridLayout oldDelegate) =>
      textScaler != oldDelegate.textScaler ||
      spacing != oldDelegate.spacing ||
      baseHeight != oldDelegate.baseHeight;
}
