import 'package:flutter/material.dart';

import '../../../../core/ui/buttons/la_button.dart';
import '../../../../core/ui/cards/la_card.dart';
import '../../../../core/ui/theme/app_colors.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/home_layout.dart';
import '../../../championships/presentation/pages/create_championship_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final quickActions = ['Novo Campeonato', 'Nova Equipe', 'Novo Jogo'];

    final championships = [
      'Campeonato Regional',
      'Copa do Agreste',
      'Liga Juvenil',
    ];

    return HomeLayout(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Olá, Administrador!',
              style: AppTextStyles.headline.copyWith(fontSize: 30),
            ),
            const SizedBox(height: 24),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth < 900 ? 2 : 4;

                return GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.3,
                  ),
                  children: const [
                    DashboardCard(
                      title: 'Campeonatos',
                      value: '12',
                      subtitle: '+2 este mês',
                      icon: Icons.emoji_events_outlined,
                    ),
                    DashboardCard(
                      title: 'Equipes',
                      value: '48',
                      subtitle: '8 em análise',
                      icon: Icons.groups_outlined,
                    ),
                    DashboardCard(
                      title: 'Atletas',
                      value: '320',
                      subtitle: '12 novos',
                      icon: Icons.person_outline,
                    ),
                    DashboardCard(
                      title: 'Jogos de Hoje',
                      value: '06',
                      subtitle: '3 em andamento',
                      icon: Icons.sports_soccer_outlined,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 28),
            Text('Ações rápidas', style: AppTextStyles.title),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: quickActions.map((action) {
                return LaButton(
                  label: action,
                  onPressed: () {
                    if (action == 'Novo Campeonato') {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CreateChampionshipPage(),
                        ),
                      );
                    }
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 28),

            Text('Últimos Campeonatos', style: AppTextStyles.title),
            const SizedBox(height: 16),
            LaCard(
              child: Column(
                children: championships.map((championship) {
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.mutedText.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.emoji_events_outlined,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(championship, style: AppTextStyles.body),
                        ),
                        Text(
                          'Ativo',
                          style: AppTextStyles.label.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
