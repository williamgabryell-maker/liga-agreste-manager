import 'package:flutter/material.dart';

import '../../../../core/ui/cards/la_card.dart';
import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';

class ChampionshipCard extends StatelessWidget {
  const ChampionshipCard({
    super.key,
    required this.name,
    required this.modality,
    required this.category,
    required this.city,
    required this.startDate,
    required this.status,
    required this.teams,
  });

  final String name;
  final String modality;
  final String category;
  final String city;
  final String startDate;
  final String status;
  final int teams;

  @override
  Widget build(BuildContext context) {
    return LaCard(
      // Reduce vertical padding to avoid vertical overflow inside small cards
      // while preserving displayed data and layout.
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: AppTextStyles.title),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text('$modality • $category', style: AppTextStyles.body),
              ),
              Text(
                status,
                style: AppTextStyles.label.copyWith(
                  color: status == 'Ativo'
                      ? AppColors.primary
                      : AppColors.mutedText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$city • Início: $startDate',
            style: AppTextStyles.body.copyWith(
              color: AppColors.mutedText,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text('Equipes: $teams', style: AppTextStyles.label),
        ],
      ),
    );
  }
}
