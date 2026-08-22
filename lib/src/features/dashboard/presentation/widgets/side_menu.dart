import 'package:flutter/material.dart';

import '../../../../core/ui/cards/la_card.dart';
import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../../../championships/presentation/pages/championships_page.dart';

class SideMenu extends StatelessWidget {
  const SideMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final menuItems = <_MenuItemData>[
      _MenuItemData('Dashboard', Icons.dashboard_outlined, true),
      _MenuItemData('Campeonatos', Icons.emoji_events_outlined),
      _MenuItemData('Equipes', Icons.groups_outlined),
      _MenuItemData('Atletas', Icons.person_outline),
      _MenuItemData('Jogos', Icons.sports_soccer_outlined),
    ];

    return LaCard(
      width: 240,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Liga Agreste', style: AppTextStyles.title),
          const SizedBox(height: 16),
          ...menuItems.map((item) {
            final isSelected = item.isSelected;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                onTap: () {
                  if (item.label == 'Campeonatos') {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ChampionshipsPage(),
                      ),
                    );
                    return;
                  }
                  if (item.label == 'Dashboard') {
                    Navigator.of(context).popUntil((r) => r.isFirst);
                    return;
                  }
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.icon,
                        color: isSelected
                            ? AppColors.background
                            : AppColors.textPrimary,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          item.label,
                          style: AppTextStyles.body.copyWith(
                            color: isSelected
                                ? AppColors.background
                                : AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MenuItemData {
  const _MenuItemData(this.label, this.icon, [this.isSelected = false]);

  final String label;
  final IconData icon;
  final bool isSelected;
}
