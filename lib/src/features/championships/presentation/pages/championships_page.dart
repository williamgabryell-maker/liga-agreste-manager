import 'package:flutter/material.dart';

import '../../../../core/ui/buttons/la_button.dart';
import '../../../../core/ui/inputs/la_text_field.dart';
import '../../../../core/ui/theme/app_text_styles.dart';
import '../widgets/championship_card.dart';
import 'create_championship_page.dart';
import '../../../dashboard/presentation/widgets/home_layout.dart';

class ChampionshipsPage extends StatelessWidget {
  const ChampionshipsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final mock = [
      {
        'name': 'Copa Agreste Fut7 2026',
        'modality': 'Fut7',
        'category': 'Adulto',
        'city': 'Caruaru',
        'start': '2026-03-10',
        'status': 'Ativo',
        'teams': 16,
      },
      {
        'name': 'Campeonato Municipal 2026',
        'modality': 'Futebol',
        'category': 'Adulto',
        'city': 'Toritama',
        'start': '2026-04-01',
        'status': 'Planejamento',
        'teams': 10,
      },
      {
        'name': 'Copa Regional Master',
        'modality': 'Futsal',
        'category': 'Master',
        'city': 'Carpina',
        'start': '2026-05-20',
        'status': 'Finalizado',
        'teams': 8,
      },
    ];

    return HomeLayout(child: ChampionshipsView(mock: mock));
  }
}

class ChampionshipsView extends StatelessWidget {
  const ChampionshipsView({super.key, required this.mock});

  final List<Map<String, Object>> mock;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final width = mq.size.width > 0 ? mq.size.width : 1200.0;
    final height = mq.size.height > 0 ? mq.size.height : 800.0;
    final crossAxisCount = width < 600 ? 1 : (width < 1000 ? 2 : 3);

    final availableHeight = (height - 220).clamp(200.0, 2000.0);
    final gridHeight = availableHeight.isFinite ? availableHeight : 600.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Campeonatos',
            style: AppTextStyles.headline.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                fit: FlexFit.loose,
                child: SizedBox(
                  height: 56,
                  child: const LaTextField(labelText: 'Buscar'),
                ),
              ),
              const SizedBox(width: 12),
              LaButton(
                label: 'Novo Campeonato',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CreateChampionshipPage(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: gridHeight,
            child: GridView.builder(
              padding: EdgeInsets.zero,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 320 / 150,
              ),
              itemCount: mock.length,
              itemBuilder: (context, index) {
                final m = mock[index];
                return ChampionshipCard(
                  name: m['name'] as String,
                  modality: m['modality'] as String,
                  category: m['category'] as String,
                  city: m['city'] as String,
                  startDate: m['start'] as String,
                  status: m['status'] as String,
                  teams: m['teams'] as int,
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
