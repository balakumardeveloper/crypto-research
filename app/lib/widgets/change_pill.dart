import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';

/// Rounded "+2.35%" badge: green for gains, red for losses.
class ChangePill extends StatelessWidget {
  const ChangePill({super.key, required this.value, this.fontSize = 12});

  final double? value;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final color = changeColor(value, AppPalette.textSecondary);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(34),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        formatPercent(value),
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          fontFeatures: kTabularFigures,
        ),
      ),
    );
  }
}
