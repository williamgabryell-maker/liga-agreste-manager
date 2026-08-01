import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class LaLoading extends StatelessWidget {
  const LaLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.primary),
    );
  }
}
