import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StockLinkLogo extends StatelessWidget {
  final double size;
  final double iconSize;
  final bool showText;
  final bool isDarkBackground;
  final bool compact;
  final bool showTagline;

  const StockLinkLogo({
    super.key,
    this.size = 56,
    this.iconSize = 28,
    this.showText = true,
    this.isDarkBackground = false,
    this.compact = false,
    this.showTagline = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveSize = compact ? 40.0 : size;
    final effectiveIconSize = compact ? 20.0 : iconSize;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: effectiveSize,
          height: effectiveSize,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.blue, AppTheme.blueDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(effectiveSize * 0.32),
            border: Border.all(color: const Color(0x332563EB), width: 1.5),
          ),
          child: Center(
            child: Text(
              '📦',
              style: TextStyle(fontSize: effectiveIconSize),
            ),
          ),
        ),
        if (showText) ...[
          const SizedBox(height: 12),
          Text(
            'StockLink',
            style: TextStyle(
              fontSize: compact ? 20.0 : 26.0,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.6,
              color: isDarkBackground ? Colors.white : AppTheme.navy,
            ),
          ),
          if (showTagline) ...[
            const SizedBox(height: 2),
            Text(
              'B2B Wholesale Marketplace',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
                color: isDarkBackground ? Colors.white70 : AppTheme.textMuted,
              ),
            ),
          ],
        ],
      ],
    );
  }
}
