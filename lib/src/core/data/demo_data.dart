import '../models/models.dart';

/// Dados de exemplo do MODO DEMONSTRAÇÃO (sem backend configurado).
/// Tudo rotulado como exemplo na tela; nada aqui é dado real.
class DemoData {
  DemoData._();

  static const demoOrganizerId = 'demo-organizador';

  static List<Championship> championships() => [
        Championship(
          id: 'demo-copa-agreste',
          ownerId: demoOrganizerId,
          name: 'Copa Agreste de Fut7 (exemplo)',
          modality: Modality.fut7,
          category: 'Adulto',
          city: 'Itaíba/PE',
          format: ChampionshipFormat.pontosCorridos,
          status: ChampionshipStatus.ativo,
          startDate: DateTime(2026, 12, 5),
          isDemo: true,
        ),
        Championship(
          id: 'demo-municipal',
          ownerId: demoOrganizerId,
          name: 'Campeonato Municipal (exemplo)',
          modality: Modality.campo,
          category: 'Adulto',
          city: 'Águas Belas/PE',
          format: ChampionshipFormat.grupos,
          status: ChampionshipStatus.ativo,
          startDate: DateTime(2026, 12, 1),
          groupSize: 4,
          qualifiersPerGroup: 2,
          isDemo: true,
        ),
      ];

  static List<Team> teams() => const [
        Team(
            id: 'demo-time-1',
            championshipId: 'demo-copa-agreste',
            name: 'Real de Negras',
            city: 'Itaíba/PE',
            isDemo: true),
        Team(
            id: 'demo-time-2',
            championshipId: 'demo-copa-agreste',
            name: 'CSI',
            city: 'Itaíba/PE',
            isDemo: true),
        Team(
            id: 'demo-time-3',
            championshipId: 'demo-copa-agreste',
            name: 'CRB das Caraíbas',
            city: 'Itaíba/PE',
            isDemo: true),
        Team(
            id: 'demo-time-4',
            championshipId: 'demo-copa-agreste',
            name: 'Comercial de Negras',
            city: 'Itaíba/PE',
            isDemo: true),
        // Exemplo de grupos + mata-mata: 8 times, grupos A e B.
        Team(
            id: 'demo-grupo-1',
            championshipId: 'demo-municipal',
            name: 'São Miguel',
            city: 'Itaíba/PE',
            groupName: 'A',
            isDemo: true),
        Team(
            id: 'demo-grupo-2',
            championshipId: 'demo-municipal',
            name: 'Fraternidade',
            city: 'Itaíba/PE',
            groupName: 'A',
            isDemo: true),
        Team(
            id: 'demo-grupo-3',
            championshipId: 'demo-municipal',
            name: 'Lagoa do Bento',
            city: 'Itaíba/PE',
            groupName: 'A',
            isDemo: true),
        Team(
            id: 'demo-grupo-4',
            championshipId: 'demo-municipal',
            name: 'Benfica',
            city: 'Itaíba/PE',
            groupName: 'A',
            isDemo: true),
        Team(
            id: 'demo-grupo-5',
            championshipId: 'demo-municipal',
            name: 'Guaribas',
            city: 'Itaíba/PE',
            groupName: 'B',
            isDemo: true),
        Team(
            id: 'demo-grupo-6',
            championshipId: 'demo-municipal',
            name: 'Jirauense',
            city: 'Itaíba/PE',
            groupName: 'B',
            isDemo: true),
        Team(
            id: 'demo-grupo-7',
            championshipId: 'demo-municipal',
            name: 'Ypiranga do Bró',
            city: 'Itaíba/PE',
            groupName: 'B',
            isDemo: true),
        Team(
            id: 'demo-grupo-8',
            championshipId: 'demo-municipal',
            name: 'Bují',
            city: 'Itaíba/PE',
            groupName: 'B',
            isDemo: true),
      ];

  static List<Athlete> athletes() => [
        Athlete(
            id: 'demo-atleta-1',
            teamId: 'demo-time-1',
            name: 'Jogador Exemplo 1',
            position: 'Atacante',
            number: 9,
            isDemo: true),
        Athlete(
            id: 'demo-atleta-2',
            teamId: 'demo-time-1',
            name: 'Jogador Exemplo 2',
            position: 'Goleiro',
            number: 1,
            isDemo: true),
        Athlete(
            id: 'demo-atleta-3',
            teamId: 'demo-time-2',
            name: 'Jogador Exemplo 3',
            position: 'Meio-campo',
            number: 10,
            isDemo: true),
        Athlete(
            id: 'demo-atleta-4',
            teamId: 'demo-time-1',
            name: 'Jogador Exemplo 4',
            position: 'Zagueiro',
            number: 4,
            isDemo: true),
        Athlete(
            id: 'demo-atleta-5',
            teamId: 'demo-time-2',
            name: 'Jogador Exemplo 5',
            position: 'Atacante',
            number: 9,
            isDemo: true),
        // Elencos de exemplo dos times do campeonato de grupos,
        // para a súmula em PDF já sair preenchida na demonstração.
        for (var t = 1; t <= 8; t++)
          for (var n = 1; n <= 7; n++)
            Athlete(
              id: 'demo-grupo-atleta-$t-$n',
              teamId: 'demo-grupo-$t',
              name: 'Atleta Exemplo $t.$n',
              position: n == 1 ? 'Goleiro' : 'Linha',
              number: n,
              isDemo: true,
            ),
      ];

  static List<MatchGame> matches() => [
        MatchGame(
          id: 'demo-jogo-1',
          championshipId: 'demo-copa-agreste',
          homeTeamId: 'demo-time-1',
          awayTeamId: 'demo-time-2',
          round: 1,
          date: DateTime(2026, 12, 12, 19, 30),
          venue: 'Sítio Saco',
          homeGoals: 3,
          awayGoals: 1,
          status: MatchStatus.finalizado,
          isDemo: true,
        ),
        MatchGame(
          id: 'demo-jogo-2',
          championshipId: 'demo-copa-agreste',
          homeTeamId: 'demo-time-3',
          awayTeamId: 'demo-time-4',
          round: 1,
          date: DateTime(2026, 12, 12, 20, 30),
          venue: 'Sítio Saco',
          homeGoals: 2,
          awayGoals: 2,
          status: MatchStatus.finalizado,
          isDemo: true,
        ),
        MatchGame(
          id: 'demo-jogo-3',
          championshipId: 'demo-copa-agreste',
          homeTeamId: 'demo-time-1',
          awayTeamId: 'demo-time-3',
          round: 2,
          date: DateTime(2026, 12, 19, 19, 30),
          venue: 'Sítio Saco',
          isDemo: true,
        ),
        MatchGame(
          id: 'demo-jogo-4',
          championshipId: 'demo-copa-agreste',
          homeTeamId: 'demo-time-2',
          awayTeamId: 'demo-time-4',
          round: 2,
          date: DateTime(2026, 12, 19, 20, 30),
          venue: 'Sítio Saco',
          isDemo: true,
        ),
        ..._groupExampleMatches(),
      ];

  /// Fase de grupos já jogada + mata-mata gerado, para o torcedor ver
  /// tabelas por grupo e chaveamento na demonstração.
  static List<MatchGame> _groupExampleMatches() {
    final groupTeams =
        teams().where((t) => t.championshipId == 'demo-municipal').toList();
    final groups = [
      groupTeams.where((t) => t.groupName == 'A').toList(),
      groupTeams.where((t) => t.groupName == 'B').toList(),
    ];
    var seq = 0;
    String newId() => 'demo-grupo-jogo-${seq++}';
    final fixtures = generateGroupFixtures(
      championshipId: 'demo-municipal',
      groups: groups,
      newId: newId,
    );
    // Resultados de exemplo: o primeiro time de cada grupo vence tudo.
    final played = [
      for (var i = 0; i < fixtures.length; i++)
        fixtures[i].copyWith(
          homeGoals: 2,
          awayGoals: i.isEven ? 0 : 1,
          status: MatchStatus.finalizado,
          venue: 'Pau Ferrão',
        ),
    ];
    final standings = computeGroupStandings(groupTeams, played);
    final qualified = [
      for (final rows in standings.values)
        rows.take(2).map((r) => r.team).toList(),
    ];
    final bracket = generateKnockoutBracket(
      championshipId: 'demo-municipal',
      qualifiedByGroup: qualified,
      newId: newId,
    );
    // Uma semifinal já jogada: vencedor já aparece na final.
    final withSemi = [
      for (final m in bracket)
        if (m.phase == MatchPhase.semifinal && m.bracketPosition == 0)
          m.copyWith(
            homeGoals: 1,
            awayGoals: 1,
            homePenalties: 4,
            awayPenalties: 2,
            status: MatchStatus.finalizado,
            venue: 'Pau Ferrão',
          )
        else
          m,
    ];
    return [...played, ...applyKnockoutAdvancement(withSemi)];
  }

  /// Gols e cartões de exemplo, batendo com os placares da demonstração.
  static List<MatchEvent> events() => const [
        MatchEvent(
          id: 'demo-evento-1',
          matchId: 'demo-jogo-1',
          championshipId: 'demo-copa-agreste',
          teamId: 'demo-time-1',
          athleteId: 'demo-atleta-1',
          athleteName: 'Jogador Exemplo 1',
          type: MatchEventType.gol,
          minute: 12,
          isDemo: true,
        ),
        MatchEvent(
          id: 'demo-evento-2',
          matchId: 'demo-jogo-1',
          championshipId: 'demo-copa-agreste',
          teamId: 'demo-time-1',
          athleteId: 'demo-atleta-1',
          athleteName: 'Jogador Exemplo 1',
          type: MatchEventType.gol,
          minute: 38,
          isDemo: true,
        ),
        MatchEvent(
          id: 'demo-evento-3',
          matchId: 'demo-jogo-1',
          championshipId: 'demo-copa-agreste',
          teamId: 'demo-time-1',
          athleteId: 'demo-atleta-4',
          athleteName: 'Jogador Exemplo 4',
          type: MatchEventType.gol,
          minute: 51,
          isDemo: true,
        ),
        MatchEvent(
          id: 'demo-evento-4',
          matchId: 'demo-jogo-1',
          championshipId: 'demo-copa-agreste',
          teamId: 'demo-time-2',
          athleteId: 'demo-atleta-5',
          athleteName: 'Jogador Exemplo 5',
          type: MatchEventType.gol,
          minute: 44,
          isDemo: true,
        ),
        MatchEvent(
          id: 'demo-evento-6',
          matchId: 'demo-jogo-1',
          championshipId: 'demo-copa-agreste',
          teamId: 'demo-time-1',
          athleteId: 'demo-atleta-4',
          athleteName: 'Jogador Exemplo 4',
          type: MatchEventType.assistencia,
          minute: 12,
          isDemo: true,
        ),
        MatchEvent(
          id: 'demo-evento-5',
          matchId: 'demo-jogo-1',
          championshipId: 'demo-copa-agreste',
          teamId: 'demo-time-2',
          athleteId: 'demo-atleta-3',
          athleteName: 'Jogador Exemplo 3',
          type: MatchEventType.cartaoAmarelo,
          minute: 30,
          isDemo: true,
        ),
      ];
}
