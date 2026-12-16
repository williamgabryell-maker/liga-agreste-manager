import 'package:flutter/material.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../championship/championship_detail_page.dart';
import 'team_page.dart';

/// Espaço do jogador: perfil do atleta com time, jogos e estatísticas.
/// A estrutura de eventos já permite pontuar desempenho no futuro
/// (tipo Cartola), mas o fantasy não faz parte desta versão.
class AthletePage extends StatelessWidget {
  const AthletePage({super.key, required this.athleteId});

  final String athleteId;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final athlete = app.athletes.where((a) => a.id == athleteId).firstOrNull;
    if (athlete == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Jogador')),
        body: const EmptyState(
          icon: Icons.person_outline,
          title: 'Atleta não encontrado',
          message: 'Este atleta não está mais disponível.',
        ),
      );
    }
    final team = app.teamById(athlete.teamId);
    final champ =
        team == null ? null : app.championshipById(team.championshipId);
    final matches = team == null
        ? const <MatchGame>[]
        : app
            .matchesOf(team.championshipId)
            .where((m) => m.homeTeamId == team.id || m.awayTeamId == team.id)
            .toList();
    final stats = computeAthleteStats(
      athlete: athlete,
      events: champ == null ? const [] : app.eventsOfChampionship(champ.id),
      matches: matches,
      yellowsForSuspension: champ?.yellowsForSuspension ?? 3,
    );

    Widget statCard(String label, String value, {Color? color}) => Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                children: [
                  Text(value,
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: color ?? AppColors.primary)),
                  const SizedBox(height: 4),
                  Text(label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.mutedText)),
                ],
              ),
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Espaço do jogador')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (app.isDemo) ...[const DemoBanner(), const SizedBox(height: 14)],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  athlete.photoUrl.isNotEmpty
                      ? CrestImage(image: athlete.photoUrl, size: 60, round: true, name: athlete.name)
                      : CircleAvatar(
                          radius: 30,
                          backgroundColor:
                              AppColors.primary.withValues(alpha: 0.18),
                          child: Text(athlete.number?.toString() ?? '-',
                              style: const TextStyle(
                                  fontSize: 22,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800)),
                        ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(athlete.name,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(
                          '${athlete.position.isEmpty ? 'Sem posição' : athlete.position}'
                          '${team != null ? ' • ${team.name}' : ''}'
                          '${team?.groupName != null ? ' • Grupo ${team!.groupName}' : ''}',
                          style: const TextStyle(color: AppColors.mutedText),
                        ),
                        if (champ != null)
                          Text(champ.name,
                              style:
                                  const TextStyle(color: AppColors.mutedText)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (stats.suspendedNextMatch) ...[
            const SizedBox(height: 12),
            Card(
              color: AppColors.danger.withValues(alpha: 0.14),
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(Icons.block_outlined, color: AppColors.danger),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Suspenso para o próximo jogo '
                        '(confira o regulamento do campeonato).',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          const Text('Estatísticas no campeonato',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Row(
            children: [
              statCard('Gols', '${stats.goals}'),
              const SizedBox(width: 10),
              statCard('Assistências', '${stats.assists}'),
              const SizedBox(width: 10),
              statCard('Amarelos', '${stats.yellows}', color: Colors.amber),
              const SizedBox(width: 10),
              statCard('Vermelhos', '${stats.reds}', color: AppColors.danger),
            ],
          ),
          const SizedBox(height: 20),
          if (team != null)
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => TeamPage(teamId: team.id)),
              ),
              icon: const Icon(Icons.shield_outlined),
              label: Text('Ver ${team.name}'),
            ),
          if (champ != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      ChampionshipDetailPage(championshipId: champ.id),
                ),
              ),
              icon: const Icon(Icons.leaderboard_outlined),
              label: const Text('Ver campeonato e líderes'),
            ),
          ],
          const SizedBox(height: 20),
          const Text('Jogos do time',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (matches.isEmpty)
            const Text('Nenhum jogo marcado ainda.',
                style: TextStyle(color: AppColors.mutedText))
          else
            for (final m in matches)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MatchTile(
                  match: m,
                  homeName: app.teamById(m.homeTeamId)?.name ?? 'A definir',
                  awayName: app.teamById(m.awayTeamId)?.name ?? 'A definir',
                ),
              ),
        ],
      ),
    );
  }
}
