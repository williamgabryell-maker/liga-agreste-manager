import 'package:flutter_test/flutter_test.dart';
import 'package:liga_agreste_manager/src/core/models/models.dart';
import 'package:liga_agreste_manager/src/features/championship/sumula_pdf.dart';

void main() {
  test('dados da súmula vêm preenchidos e atletas ordenados por número', () {
    const champ = Championship(
      id: 'c1',
      ownerId: 'o1',
      name: 'Copa Agreste de Fut7',
      modality: Modality.fut7,
      category: 'Adulto',
      city: 'Itaíba/PE',
      format: ChampionshipFormat.grupos,
      status: ChampionshipStatus.ativo,
    );
    final match = MatchGame(
      id: 'm1',
      championshipId: 'c1',
      homeTeamId: 'a',
      awayTeamId: 'b',
      round: 2,
      date: DateTime(2026, 12, 19, 19, 30),
      venue: 'Sítio Saco',
      phase: MatchPhase.grupos,
      groupName: 'A',
    );
    final data = buildSumulaData(
      championship: champ,
      match: match,
      homeTeam: const Team(id: 'a', championshipId: 'c1', name: 'Real'),
      awayTeam: const Team(id: 'b', championshipId: 'c1', name: 'CSI'),
      homeAthletes: const [
        Athlete(id: 'a9', teamId: 'a', name: 'Atacante', number: 9),
        Athlete(id: 'a1', teamId: 'a', name: 'Goleiro', number: 1),
      ],
      awayAthletes: const [
        Athlete(id: 'b10', teamId: 'b', name: 'Meia', number: 10),
      ],
    );

    expect(data.championshipName, 'Copa Agreste de Fut7');
    expect(data.modalityLabel, 'Fut7 (society)');
    expect(data.phaseLabel, contains('Grupo A'));
    expect(data.venue, 'Sítio Saco');
    expect(data.homeAthletes.map((a) => a.number).toList(), [1, 9]);
  });

  test('PDF da súmula é gerado de verdade', () async {
    const data = SumulaData(
      championshipName: 'Copa Agreste de Fut7',
      modalityLabel: 'Fut7 (society)',
      phaseLabel: 'Rodada 1',
      dateLabel: '19/12/2026 às 19:30',
      venue: 'Sítio Saco',
      homeTeamName: 'Real de Negras',
      awayTeamName: 'CSI',
      homeAthletes: [
        Athlete(id: 'a1', teamId: 'a', name: 'Goleiro Exemplo', number: 1),
        Athlete(id: 'a9', teamId: 'a', name: 'Atacante Exemplo', number: 9),
      ],
      awayAthletes: [
        Athlete(id: 'b10', teamId: 'b', name: 'Meia Exemplo', number: 10),
      ],
    );
    final bytes = await buildSumulaPdf(data);
    expect(bytes.length, greaterThan(1000));
    // Assinatura de arquivo PDF: %PDF
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('PDF pós-jogo marca gol, assistência e cartão do jogador', () {
    const champ = Championship(
      id: 'c1', ownerId: 'o1', name: 'Copa', modality: Modality.fut7,
      category: 'Adulto', city: 'Itaíba/PE',
      format: ChampionshipFormat.grupos, status: ChampionshipStatus.ativo,
    );
    final match = MatchGame(
      id: 'm1', championshipId: 'c1', homeTeamId: 'a', awayTeamId: 'b',
      round: 1, phase: MatchPhase.grupos, groupName: 'A',
    );
    const scorer = Athlete(id: 'a9', teamId: 'a', name: 'Atacante', number: 9);
    final data = buildSumulaData(
      championship: champ, match: match,
      homeTeam: const Team(id: 'a', championshipId: 'c1', name: 'Real'),
      awayTeam: const Team(id: 'b', championshipId: 'c1', name: 'CSI'),
      homeAthletes: const [scorer], awayAthletes: const [],
      events: const [
        MatchEvent(id: 'e1', matchId: 'm1', championshipId: 'c1', teamId: 'a',
            type: MatchEventType.gol, athleteId: 'a9',
            athleteName: 'Atacante', minute: 23),
        MatchEvent(id: 'e2', matchId: 'm1', championshipId: 'c1', teamId: 'a',
            type: MatchEventType.gol, athleteId: 'a9',
            athleteName: 'Atacante', minute: 45),
        MatchEvent(id: 'e3', matchId: 'm1', championshipId: 'c1', teamId: 'a',
            type: MatchEventType.cartaoAmarelo, athleteId: 'a9',
            athleteName: 'Atacante', minute: 50),
        MatchEvent(id: 'e4', matchId: 'm1', championshipId: 'c1', teamId: 'b',
            type: MatchEventType.gol, athleteName: 'Visitante Manual'),
      ],
    );
    expect(data.marksFor(scorer, MatchEventType.gol), "2 (23', 45')");
    expect(data.marksFor(scorer, MatchEventType.cartaoAmarelo), "1 (50')");
    expect(data.homeScore, 2);
    expect(data.awayScore, 1);
    expect(data.extraRows('b', const []).single.goals, '1');
  });

  test('PDF com brasão base64 gera sem erro', () async {
    const png1x1 =
        'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR4nGP4f53hPwAHhQLW7bNTlAAAAABJRU5ErkJggg==';
    const data = SumulaData(
      championshipName: 'Copa', modalityLabel: 'Fut7', phaseLabel: 'Rodada 1',
      dateLabel: '19/12/2026', venue: 'Sítio Saco',
      homeTeamName: 'Real', awayTeamName: 'CSI',
      homeAthletes: [], awayAthletes: [],
      homeCrest: png1x1, awayCrest: png1x1,
    );
    final bytes = await buildSumulaPdf(data);
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(bytes.length, greaterThan(1000));
  });
}
