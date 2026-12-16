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
}
