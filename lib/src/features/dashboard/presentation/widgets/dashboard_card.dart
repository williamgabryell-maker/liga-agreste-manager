import 'package:flutter/material.dart';

import '../../../../core/ui/cards/la_card.dart';
import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';

class DashboardCard extends StatelessWidget {
  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String value;
  final String? subtitle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return LaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppTextStyles.label)),
              if (icon != null) Icon(icon, color: AppColors.primary, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: AppTextStyles.headline.copyWith(fontSize: 28)),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              subtitle!,
              style: AppTextStyles.body.copyWith(
                color: AppColors.mutedText,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
