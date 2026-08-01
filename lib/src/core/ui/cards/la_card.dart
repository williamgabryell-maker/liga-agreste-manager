import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class LaCard extends StatelessWidget {
  const LaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.width,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppColors.primary.withValues(alpha: 0.18)),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
