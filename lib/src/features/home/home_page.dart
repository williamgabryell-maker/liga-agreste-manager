import 'package:flutter/material.dart';

import '../../core/widgets/common.dart';
import '../championship/championship_detail_page.dart';

/// Início público: torcedor acompanha sem precisar de login.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final list = app.publicChampionships.where((c) {
      final q = _search.toLowerCase();
      return q.isEmpty ||
          c.name.toLowerCase().contains(q) ||
          c.city.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.emoji_events, color: Color(0xFFD4AF37)),
            SizedBox(width: 10),
            Text('Liga Agreste', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
      body: Column(
        children: [
          if (app.isDemo) const DemoBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: const InputDecoration(
                labelText: 'Buscar campeonato ou cidade',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyState(
                    icon: Icons.sports_soccer_outlined,
                    title: 'Nenhum campeonato ativo',
                    message: 'Quando um organizador publicar um campeonato, '
                        'ele aparece aqui para você acompanhar tabela, '
                        'resultados e próximos jogos.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final c = list[i];
                      return ChampionshipCard(
                        championship: c,
                        teamsCount: app.teamsOf(c.id).length,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ChampionshipDetailPage(championshipId: c.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
