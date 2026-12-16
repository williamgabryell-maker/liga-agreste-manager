import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:liga_agreste_manager/src/core/models/models.dart';

Team team(String id, String name) =>
    Team(id: id, championshipId: 'c1', name: name);

MatchGame finished(String id, String home, String away, int hg, int ag) =>
    MatchGame(
      id: id,
      championshipId: 'c1',
      homeTeamId: home,
      awayTeamId: away,
      homeGoals: hg,
      awayGoals: ag,
      status: MatchStatus.finalizado,
    );

void main() {
  group('tabela de classificação', () {
    test('pontos, vitórias, saldo e ordem', () {
      final teams = [team('a', 'Alfa'), team('b', 'Beta'), team('c', 'Gama')];
      final matches = [
        finished('m1', 'a', 'b', 3, 1), // Alfa vence
        finished('m2', 'b', 'c', 2, 2), // empate
        finished('m3', 'a', 'c', 0, 1), // Gama vence
      ];

      final rows = computeStandings(teams, matches);

      // Gama: 4 pts (1V 1E); Alfa: 3 pts; Beta: 1 pt.
      expect(rows.map((r) => r.team.id).toList(), ['c', 'a', 'b']);
      expect(rows[0].points, 4);
      expect(rows[0].wins, 1);
      expect(rows[0].draws, 1);
      expect(rows[1].points, 3);
      expect(rows[1].goalDifference, 1); // 3 feitos, 2 sofridos
      expect(rows[2].points, 1);
      expect(rows[2].played, 2);
    });

    test('jogo agendado não entra na tabela', () {
      final teams = [team('a', 'Alfa'), team('b', 'Beta')];
      const scheduled = MatchGame(
        id: 'm1',
        championshipId: 'c1',
        homeTeamId: 'a',
        awayTeamId: 'b',
      );
      final rows = computeStandings(teams, [scheduled]);
      expect(rows.every((r) => r.played == 0 && r.points == 0), isTrue);
    });
  });

  group('geração de jogos (turno único)', () {
    test('4 times: 6 jogos, 3 rodadas, todos contra todos', () {
      var seq = 0;
      final teams = [
        team('a', 'Alfa'),
        team('b', 'Beta'),
        team('c', 'Gama'),
        team('d', 'Delta'),
      ];
      final matches = generateRoundRobin(
        championshipId: 'c1',
        teams: teams,
        newId: () => 'id-${seq++}',
      );

      expect(matches.length, 6);
      expect(matches.map((m) => m.round).toSet(), {1, 2, 3});

      final pairs = matches
          .map((m) => ([m.homeTeamId, m.awayTeamId]..sort()).join('-'))
          .toSet();
      expect(pairs.length, 6); // nenhum confronto repetido

      // Ninguém joga duas vezes na mesma rodada.
      for (var round = 1; round <= 3; round++) {
        final inRound = matches
            .where((m) => m.round == round)
            .expand((m) => [m.homeTeamId, m.awayTeamId])
            .toList();
        expect(inRound.toSet().length, inRound.length);
      }
    });

    test('3 times: 3 jogos com folga por rodada', () {
      var seq = 0;
      final teams = [team('a', 'Alfa'), team('b', 'Beta'), team('c', 'Gama')];
      final matches = generateRoundRobin(
        championshipId: 'c1',
        teams: teams,
        newId: () => 'id-${seq++}',
      );
      expect(matches.length, 3);
      expect(
        matches.every(
            (m) => m.homeTeamId != '__folga__' && m.awayTeamId != '__folga__'),
        isTrue,
      );
    });

    test('menos de 2 times não gera jogos', () {
      final matches = generateRoundRobin(
        championshipId: 'c1',
        teams: [team('a', 'Alfa')],
        newId: () => 'x',
      );
      expect(matches, isEmpty);
    });
  });

  group('ida e volta (pontos corridos)', () {
    test('confrontos invertidos no returno', () {
      var seq = 0;
      final teams = [team('a', 'Alfa'), team('b', 'Beta'), team('c', 'Gama')];
      final matches = generateRoundRobin(
        championshipId: 'c1',
        teams: teams,
        newId: () => 'id-${seq++}',
        doubleRound: true,
      );
      expect(matches.length, 6); // 3 confrontos x 2
      for (final m in matches.where((m) => m.round <= 3)) {
        final returno = matches.where((r) =>
            r.homeTeamId == m.awayTeamId &&
            r.awayTeamId == m.homeTeamId &&
            r.round > 3);
        expect(returno.length, 1,
            reason: 'returno de ${m.homeTeamId} x ${m.awayTeamId}');
      }
    });
  });

  group('sorteio de grupos', () {
    test('20 times em grupos de 5 = 4 grupos equilibrados', () {
      final teams = [
        for (var i = 1; i <= 20; i++) team('t$i', 'Time $i'),
      ];
      expect(groupCountForSize(20, 5), 4);
      final groups =
          drawGroups(teams, groupCountForSize(20, 5), random: Random(42));
      expect(groups.length, 4);
      expect(groups.map((g) => g.length).toList(), [5, 5, 5, 5]);
      final all = groups.expand((g) => g.map((t) => t.id)).toSet();
      expect(all.length, 20); // ninguém repetido nem de fora
    });

    test('número que não fecha: grupos diferem de no máximo 1', () {
      final teams = [for (var i = 1; i <= 18; i++) team('t$i', 'Time $i')];
      final groups = drawGroups(teams, 4, random: Random(7));
      final sizes = groups.map((g) => g.length).toList()..sort();
      expect(sizes, [4, 4, 5, 5]);
    });

    test('validação de configuração em pt-BR', () {
      expect(
        validateGroupConfig(
            teamCount: 20, groupCount: 4, qualifiersPerGroup: 2),
        isNull,
      );
      expect(
        validateGroupConfig(teamCount: 6, groupCount: 4, qualifiersPerGroup: 2),
        contains('pelo menos 2 times'),
      );
      expect(
        validateGroupConfig(teamCount: 8, groupCount: 4, qualifiersPerGroup: 3),
        contains('menor grupo'),
      );
    });
  });

  group('fase de grupos', () {
    List<Team> groupTeams() => [
          const Team(
              id: 'a1', championshipId: 'c1', name: 'A1', groupName: 'A'),
          const Team(
              id: 'a2', championshipId: 'c1', name: 'A2', groupName: 'A'),
          const Team(
              id: 'a3', championshipId: 'c1', name: 'A3', groupName: 'A'),
          const Team(
              id: 'b1', championshipId: 'c1', name: 'B1', groupName: 'B'),
          const Team(
              id: 'b2', championshipId: 'c1', name: 'B2', groupName: 'B'),
          const Team(
              id: 'b3', championshipId: 'c1', name: 'B3', groupName: 'B'),
        ];

    test('jogos só dentro do grupo, ida e volta inverte mando', () {
      var seq = 0;
      final teams = groupTeams();
      final groups = [
        teams.where((t) => t.groupName == 'A').toList(),
        teams.where((t) => t.groupName == 'B').toList(),
      ];
      final ida = generateGroupFixtures(
        championshipId: 'c1',
        groups: groups,
        newId: () => 'id-${seq++}',
      );
      expect(ida.length, 6); // 3 por grupo
      expect(ida.every((m) => m.phase == MatchPhase.grupos), isTrue);
      expect(
        ida.every((m) =>
            m.homeTeamId![0] == m.awayTeamId![0] &&
            m.groupName == m.homeTeamId![0].toUpperCase()),
        isTrue,
      );

      final idaVolta = generateGroupFixtures(
        championshipId: 'c1',
        groups: groups,
        newId: () => 'id-${seq++}',
        doubleRound: true,
      );
      expect(idaVolta.length, 12);
      for (final m in idaVolta.where((m) => m.round <= 3)) {
        expect(
          idaVolta.any((r) =>
              r.homeTeamId == m.awayTeamId &&
              r.awayTeamId == m.homeTeamId &&
              r.groupName == m.groupName &&
              r.round > 3),
          isTrue,
        );
      }
    });

    test('20 times, 4 grupos de 5, ida e volta: 80 jogos', () {
      var seq = 0;
      final teams = [for (var i = 1; i <= 20; i++) team('t$i', 'Time $i')];
      final groups = drawGroups(teams, 4, random: Random(1));
      final matches = generateGroupFixtures(
        championshipId: 'c1',
        groups: groups,
        newId: () => 'id-${seq++}',
        doubleRound: true,
      );
      // Grupo de 5: 10 confrontos x 2 (ida e volta) = 20; x 4 grupos.
      expect(matches.length, 80);
      for (var g = 0; g < 4; g++) {
        expect(
          matches.where((m) => m.groupName == groupNameForIndex(g)).length,
          20,
        );
      }
    });

    test('classificação separada por grupo ignora mata-mata', () {
      final teams = groupTeams();
      final matches = [
        const MatchGame(
          id: 'g1',
          championshipId: 'c1',
          homeTeamId: 'a1',
          awayTeamId: 'a2',
          homeGoals: 2,
          awayGoals: 0,
          status: MatchStatus.finalizado,
          phase: MatchPhase.grupos,
          groupName: 'A',
        ),
        const MatchGame(
          id: 'g2',
          championshipId: 'c1',
          homeTeamId: 'b2',
          awayTeamId: 'b1',
          homeGoals: 1,
          awayGoals: 0,
          status: MatchStatus.finalizado,
          phase: MatchPhase.grupos,
          groupName: 'B',
        ),
        // Semifinal não pode mexer na tabela do grupo.
        const MatchGame(
          id: 's1',
          championshipId: 'c1',
          homeTeamId: 'a1',
          awayTeamId: 'b2',
          homeGoals: 5,
          awayGoals: 0,
          status: MatchStatus.finalizado,
          phase: MatchPhase.semifinal,
          bracketPosition: 0,
        ),
      ];
      final standings = computeGroupStandings(teams, matches);
      expect(standings.keys.toList(), ['A', 'B']);
      expect(standings['A']!.first.team.id, 'a1');
      expect(standings['A']!.first.played, 1);
      expect(standings['B']!.first.team.id, 'b2');
    });
  });

  group('mata-mata', () {
    Team t(String id) => team(id, id.toUpperCase());

    test('cruzamento 1ºA x 2ºB e 1ºB x 2ºA, avanço até a final', () {
      var seq = 0;
      final bracket = generateKnockoutBracket(
        championshipId: 'c1',
        qualifiedByGroup: [
          [t('a1'), t('a2')],
          [t('b1'), t('b2')],
        ],
        newId: () => 'id-${seq++}',
      );
      final semis = bracket
          .where((m) => m.phase == MatchPhase.semifinal)
          .toList()
        ..sort((a, b) => a.bracketPosition!.compareTo(b.bracketPosition!));
      expect(semis.length, 2);
      expect([semis[0].homeTeamId, semis[0].awayTeamId], ['a1', 'b2']);
      expect([semis[1].homeTeamId, semis[1].awayTeamId], ['b1', 'a2']);

      // Semifinal 1 empatada, decidida nos pênaltis.
      var updated = [
        for (final m in bracket)
          if (m.id == semis[0].id)
            m.copyWith(
              homeGoals: 1,
              awayGoals: 1,
              homePenalties: 4,
              awayPenalties: 3,
              status: MatchStatus.finalizado,
            )
          else if (m.id == semis[1].id)
            m.copyWith(
              homeGoals: 0,
              awayGoals: 2,
              status: MatchStatus.finalizado,
            )
          else
            m,
      ];
      updated = applyKnockoutAdvancement(updated);
      final finalMatch =
          updated.firstWhere((m) => m.phase == MatchPhase.finalJogo);
      expect(finalMatch.homeTeamId, 'a1'); // venceu nos pênaltis
      expect(finalMatch.awayTeamId, 'a2');

      updated = applyKnockoutAdvancement([
        for (final m in updated)
          if (m.id == finalMatch.id)
            m.copyWith(
                homeGoals: 3, awayGoals: 1, status: MatchStatus.finalizado)
          else
            m,
      ]);
      expect(championTeamId(updated), 'a1');
    });

    test('empate sem pênaltis não avança ninguém', () {
      var seq = 0;
      final bracket = generateKnockoutBracket(
        championshipId: 'c1',
        qualifiedByGroup: [
          [t('a1'), t('a2')],
          [t('b1'), t('b2')],
        ],
        newId: () => 'id-${seq++}',
      );
      final semi = bracket.firstWhere((m) => m.phase == MatchPhase.semifinal);
      final updated = applyKnockoutAdvancement([
        for (final m in bracket)
          if (m.id == semi.id)
            m.copyWith(
                homeGoals: 2, awayGoals: 2, status: MatchStatus.finalizado)
          else
            m,
      ]);
      final finalMatch =
          updated.firstWhere((m) => m.phase == MatchPhase.finalJogo);
      expect(finalMatch.homeTeamId, isNull);
      expect(finalMatch.awayTeamId, isNull);
    });

    test('classificados fora da potência de 2: folga para o melhor', () {
      var seq = 0;
      // 3 grupos x 2 = 6 classificados -> quartas com 2 folgas.
      final bracket = generateKnockoutBracket(
        championshipId: 'c1',
        qualifiedByGroup: [
          [t('a1'), t('a2')],
          [t('b1'), t('b2')],
          [t('c1'), t('c2')],
        ],
        newId: () => 'id-${seq++}',
      );
      final quartas =
          bracket.where((m) => m.phase == MatchPhase.quartas).toList();
      expect(quartas.length, 4);
      final byes = quartas.where((m) => m.isBye).toList();
      expect(byes.length, 2);
      // Quem folgou já aparece na semifinal.
      final semis = bracket.where((m) => m.phase == MatchPhase.semifinal);
      final semifinalists = semis
          .expand((m) => [m.homeTeamId, m.awayTeamId])
          .whereType<String>()
          .toSet();
      expect(
        semifinalists,
        containsAll(byes.map((m) => m.winnerTeamId)),
      );
    });

    test('4 grupos x 2 = quartas cruzadas sem repetir grupo', () {
      var seq = 0;
      final bracket = generateKnockoutBracket(
        championshipId: 'c1',
        qualifiedByGroup: [
          [t('a1'), t('a2')],
          [t('b1'), t('b2')],
          [t('c1'), t('c2')],
          [t('d1'), t('d2')],
        ],
        newId: () => 'id-${seq++}',
      );
      final quartas =
          bracket.where((m) => m.phase == MatchPhase.quartas).toList();
      expect(quartas.length, 4);
      for (final m in quartas) {
        expect(m.homeTeamId![0] == m.awayTeamId![0], isFalse,
            reason: 'cruzamento não pode ser do mesmo grupo');
      }
      expect(bracket.where((m) => m.phase == MatchPhase.semifinal).length, 2);
      expect(bracket.where((m) => m.phase == MatchPhase.finalJogo).length, 1);
    });
  });

  group('súmula pós-jogo', () {
    MatchEvent ev(String id, String matchId, String teamId, String athlete,
            MatchEventType type,
            {int? minute}) =>
        MatchEvent(
          id: id,
          matchId: matchId,
          championshipId: 'c1',
          teamId: teamId,
          athleteId: athlete,
          athleteName: athlete.toUpperCase(),
          type: type,
          minute: minute,
        );

    test('gols da súmula viram o placar', () {
      const match = MatchGame(
          id: 'm1', championshipId: 'c1', homeTeamId: 'a', awayTeamId: 'b');
      final events = [
        ev('e1', 'm1', 'a', 'a9', MatchEventType.gol, minute: 10),
        ev('e2', 'm1', 'a', 'a9', MatchEventType.gol, minute: 40),
        ev('e3', 'm1', 'b', 'b9', MatchEventType.gol, minute: 55),
        ev('e4', 'm1', 'a', 'a10', MatchEventType.assistencia, minute: 10),
        ev('e5', 'm1', 'b', 'b4', MatchEventType.cartaoAmarelo),
      ];
      final score = scoreFromEvents(match, events);
      expect(score.home, 2);
      expect(score.away, 1);
    });

    test('artilharia e assistências ordenadas', () {
      final events = [
        ev('e1', 'm1', 'a', 'a9', MatchEventType.gol),
        ev('e2', 'm1', 'a', 'a9', MatchEventType.gol),
        ev('e3', 'm2', 'b', 'b9', MatchEventType.gol),
        ev('e4', 'm1', 'a', 'a10', MatchEventType.assistencia),
        ev('e5', 'm2', 'a', 'a10', MatchEventType.assistencia),
        ev('e6', 'm2', 'b', 'b7', MatchEventType.assistencia),
      ];
      final scorers = computeTopScorers(events);
      expect(scorers.first.athleteName, 'A9');
      expect(scorers.first.goals, 2);
      final assists = computeLeaders(events, MatchEventType.assistencia);
      expect(assists.first.athleteName, 'A10');
      expect(assists.first.goals, 2);
    });

    test('suspensão por 3 amarelos e cumprimento no jogo seguinte', () {
      MatchGame game(String id, int day) => MatchGame(
            id: id,
            championshipId: 'c1',
            homeTeamId: 'a',
            awayTeamId: 'b',
            date: DateTime(2026, 12, day),
            homeGoals: 0,
            awayGoals: 0,
            status: MatchStatus.finalizado,
          );
      final events = [
        ev('e1', 'm1', 'a', 'a4', MatchEventType.cartaoAmarelo),
        ev('e2', 'm2', 'a', 'a4', MatchEventType.cartaoAmarelo),
        ev('e3', 'm3', 'a', 'a4', MatchEventType.cartaoAmarelo),
      ];
      var cards = computeCardControl(
          events, [game('m1', 1), game('m2', 8), game('m3', 15)]);
      expect(cards.single.yellows, 3);
      expect(cards.single.suspendedNextMatch, isTrue);

      // Time jogou o jogo seguinte: suspensão cumprida.
      cards = computeCardControl(events,
          [game('m1', 1), game('m2', 8), game('m3', 15), game('m4', 22)]);
      expect(cards.single.suspendedNextMatch, isFalse);
    });

    test('vermelho suspende pelo número de jogos configurado', () {
      MatchGame game(String id, int day) => MatchGame(
            id: id,
            championshipId: 'c1',
            homeTeamId: 'a',
            awayTeamId: 'b',
            date: DateTime(2026, 12, day),
            homeGoals: 0,
            awayGoals: 0,
            status: MatchStatus.finalizado,
          );
      final events = [ev('e1', 'm1', 'a', 'a4', MatchEventType.cartaoVermelho)];
      var cards =
          computeCardControl(events, [game('m1', 1)], redSuspensionMatches: 2);
      expect(cards.single.reds, 1);
      expect(cards.single.suspendedNextMatch, isTrue);
      // Cumpriu 1 de 2 jogos: continua suspenso.
      cards = computeCardControl(events, [game('m1', 1), game('m2', 8)],
          redSuspensionMatches: 2);
      expect(cards.single.suspendedNextMatch, isTrue);
      // Cumpriu os 2: liberado.
      cards = computeCardControl(
          events, [game('m1', 1), game('m2', 8), game('m3', 15)],
          redSuspensionMatches: 2);
      expect(cards.single.suspendedNextMatch, isFalse);
    });

    test('estatísticas do atleta para o espaço do jogador', () {
      const athlete = Athlete(id: 'a9', teamId: 'a', name: 'A9', number: 9);
      final events = [
        ev('e1', 'm1', 'a', 'a9', MatchEventType.gol),
        ev('e2', 'm1', 'a', 'a9', MatchEventType.assistencia),
        ev('e3', 'm1', 'a', 'a9', MatchEventType.cartaoAmarelo),
        ev('e4', 'm1', 'b', 'b9', MatchEventType.gol),
      ];
      final stats = computeAthleteStats(
          athlete: athlete, events: events, matches: const []);
      expect(stats.goals, 1);
      expect(stats.assists, 1);
      expect(stats.yellows, 1);
      expect(stats.suspendedNextMatch, isFalse);
    });
  });

  group('modalidades', () {
    test('três modalidades com configuração própria', () {
      expect(Modality.values.length, 3);
      expect(Modality.campo.label, 'Futebol (campo)');
      expect(Modality.campo.playersOnField, 11);
      expect(Modality.fut7.label, 'Fut7 (society)');
      expect(Modality.fut7.playersOnField, 7);
      expect(Modality.futsal.playersOnField, 5);
      expect(Modality.fromName('futsal'), Modality.futsal);
      expect(Modality.fromName('volei'), Modality.fut7); // fallback seguro
    });
  });
}
