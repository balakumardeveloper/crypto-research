import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Rounded selectable pill used for the All / Gainers / Losers filter.
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppPalette.accent.withAlpha(40) : AppPalette.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppPalette.accent : AppPalette.border,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? AppPalette.accent : AppPalette.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
