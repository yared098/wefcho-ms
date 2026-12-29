import 'package:flutter/material.dart';

/// Displays the Wefcho-MS brand logo from `assets/logo.png`.
class AppLogo extends StatelessWidget {
  const AppLogo({this.size = 40, this.borderRadius = 10, super.key});

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        'assets/logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Icon(
            Icons.warehouse_rounded,
            color: theme.colorScheme.primary,
            size: size * 0.6,
          ),
        ),
      ),
    );
  }
}
