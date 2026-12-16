/// Modelos centrais do Liga Agreste Manager.
///
/// Um app só: o papel (role) do login decide o que cada pessoa vê.
/// - organizador: gerencia campeonatos, times, jogos e resultados
/// - dirigente: gerencia o próprio time e seus atletas
/// - atleta: vê seu time e seus jogos
/// - torcedor: acompanha tabela, resultados e próximos jogos
library;

import 'dart:math';

enum UserRole {
  organizador('Organizador'),
  dirigente('Dirigente de equipe'),
  atleta('Atleta'),
  torcedor('Torcedor');

  const UserRole(this.label);
  final String label;

  static UserRole fromName(String? name) => UserRole.values.firstWhere(
        (r) => r.name == name,
        orElse: () => UserRole.torcedor,
      );
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.teamId,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;

  /// Time vinculado (dirigente/atleta). Nulo para organizador/torcedor.
  final String? teamId;

  AppUser copyWith({String? teamId, UserRole? role, String? name}) => AppUser(
        id: id,
        name: name ?? this.name,
        email: email,
        role: role ?? this.role,
        teamId: teamId ?? this.teamId,
      );
}

/// Modalidades oferecidas nesta versão: futebol de campo, fut7
/// (society) e futsal.
///
/// A modalidade é dado/configuração, não código espalhado pelo app:
/// para abrir vôlei, handebol etc. no futuro, basta acrescentar um
/// item aqui com suas regras básicas (atletas em campo/quadra, nome
/// do ponto, se aceita empate) — telas, súmula e tabela leem daqui.
enum Modality {
  campo(
    label: 'Futebol (campo)',
    playersOnField: 11,
    scoreUnit: 'gols',
    allowsDraw: true,
  ),
  fut7(
    label: 'Fut7 (society)',
    playersOnField: 7,
    scoreUnit: 'gols',
    allowsDraw: true,
  ),
  futsal(
    label: 'Futsal',
    playersOnField: 5,
    scoreUnit: 'gols',
    allowsDraw: true,
  );

  const Modality({
    required this.label,
    required this.playersOnField,
    required this.scoreUnit,
    required this.allowsDraw,
  });

  final String label;

  /// Atletas de cada equipe em campo/quadra ao mesmo tempo.
  final int playersOnField;

  /// Nome do ponto no placar ('gols', futuramente 'pontos', 'sets'...).
  final String scoreUnit;

  /// Se a modalidade aceita empate na fase de pontos/grupos.
  final bool allowsDraw;

  static Modality fromName(String? name) => Modality.values.firstWhere(
        (m) => m.name == name,
        orElse: () => Modality.fut7,
      );
}

enum ChampionshipFormat {
  pontosCorridos('Pontos corridos'),
  mataMata('Mata-mata direto'),
  grupos('Grupos + mata-mata');

  const ChampionshipFormat(this.label);
  final String label;

  static ChampionshipFormat fromName(String? name) =>
      ChampionshipFormat.values.firstWhere(
        (f) => f.name == name,
        orElse: () => ChampionshipFormat.pontosCorridos,
      );
}

enum ChampionshipStatus {
  planejamento('Em planejamento'),
  ativo('Ativo'),
  finalizado('Finalizado');

  const ChampionshipStatus(this.label);
  final String label;

  static ChampionshipStatus fromName(String? name) =>
      ChampionshipStatus.values.firstWhere(
        (s) => s.name == name,
        orElse: () => ChampionshipStatus.planejamento,
      );
}

class Championship {
  const Championship({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.modality,
    required this.category,
    required this.city,
    required this.format,
    required this.status,
    this.startDate,
    this.endDate,
    this.groupCount = 2,
    this.groupSize,
    this.qualifiersPerGroup = 2,
    this.doubleRound = false,
    this.yellowsForSuspension = 3,
    this.redSuspensionMatches = 1,
    this.logoUrl = '',
    this.isDemo = false,
  });

  final String id;
  final String ownerId;
  final String name;
  final Modality modality;
  final String category;
  final String city;
  final ChampionshipFormat format;
  final ChampionshipStatus status;
  final DateTime? startDate;
  final DateTime? endDate;

  /// Formato grupos + mata-mata: quantos grupos e quantos se classificam
  /// de cada grupo para o mata-mata.
  final int groupCount;

  /// Alternativa ao número de grupos: tamanho desejado de cada grupo
  /// (ex.: grupos de 5). Quando definido, o número de grupos é calculado
  /// a partir da quantidade de times.
  final int? groupSize;
  final int qualifiersPerGroup;

  /// Número de grupos que vale para [teamCount] times.
  int effectiveGroupCount(int teamCount) =>
      groupSize != null ? groupCountForSize(teamCount, groupSize!) : groupCount;

  /// Ida e volta (turno e returno): vale para pontos corridos e
  /// para a fase de grupos.
  final bool doubleRound;

  /// Regra de suspensão: quantos amarelos acumulados suspendem e
  /// quantos jogos o vermelho tira. Configurável pelo organizador.
  final int yellowsForSuspension;
  final int redSuspensionMatches;

  /// Logo do campeonato: URL ou imagem pequena em data URI.
  final String logoUrl;

  /// Verdadeiro apenas para dados de exemplo do modo demonstração.
  final bool isDemo;

  static const _unset = Object();

  Championship copyWith({
    String? name,
    Modality? modality,
    String? category,
    String? city,
    ChampionshipFormat? format,
    ChampionshipStatus? status,
    DateTime? startDate,
    DateTime? endDate,
    int? groupCount,
    Object? groupSize = _unset,
    int? qualifiersPerGroup,
    bool? doubleRound,
    int? yellowsForSuspension,
    int? redSuspensionMatches,
    String? logoUrl,
  }) =>
      Championship(
        id: id,
        ownerId: ownerId,
        name: name ?? this.name,
        modality: modality ?? this.modality,
        category: category ?? this.category,
        city: city ?? this.city,
        format: format ?? this.format,
        status: status ?? this.status,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        groupCount: groupCount ?? this.groupCount,
        groupSize:
            identical(groupSize, _unset) ? this.groupSize : groupSize as int?,
        qualifiersPerGroup: qualifiersPerGroup ?? this.qualifiersPerGroup,
        doubleRound: doubleRound ?? this.doubleRound,
        yellowsForSuspension: yellowsForSuspension ?? this.yellowsForSuspension,
        redSuspensionMatches: redSuspensionMatches ?? this.redSuspensionMatches,
        logoUrl: logoUrl ?? this.logoUrl,
        isDemo: isDemo,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'owner_id': ownerId,
        'name': name,
        'modality': modality.name,
        'category': category,
        'city': city,
        'format': format.name,
        'status': status.name,
        'start_date': startDate?.toIso8601String().substring(0, 10),
        'end_date': endDate?.toIso8601String().substring(0, 10),
        'group_count': groupCount,
        'group_size': groupSize,
        'qualifiers_per_group': qualifiersPerGroup,
        'double_round': doubleRound,
        'yellows_for_suspension': yellowsForSuspension,
        'red_suspension_matches': redSuspensionMatches,
        'logo_url': logoUrl,
      };

  factory Championship.fromMap(Map<String, dynamic> map) => Championship(
        id: map['id'] as String,
        ownerId: map['owner_id'] as String? ?? '',
        name: map['name'] as String? ?? '',
        modality: Modality.fromName(map['modality'] as String?),
        category: map['category'] as String? ?? 'Adulto',
        city: map['city'] as String? ?? '',
        format: ChampionshipFormat.fromName(map['format'] as String?),
        status: ChampionshipStatus.fromName(map['status'] as String?),
        startDate: DateTime.tryParse(map['start_date'] as String? ?? ''),
        endDate: DateTime.tryParse(map['end_date'] as String? ?? ''),
        groupCount: (map['group_count'] as num?)?.toInt() ?? 2,
        groupSize: (map['group_size'] as num?)?.toInt(),
        qualifiersPerGroup: (map['qualifiers_per_group'] as num?)?.toInt() ?? 2,
        doubleRound: map['double_round'] as bool? ?? false,
        yellowsForSuspension:
            (map['yellows_for_suspension'] as num?)?.toInt() ?? 3,
        redSuspensionMatches:
            (map['red_suspension_matches'] as num?)?.toInt() ?? 1,
        logoUrl: map['logo_url'] as String? ?? '',
      );
}

class Team {
  const Team({
    required this.id,
    required this.championshipId,
    required this.name,
    this.city = '',
    this.managerId,
    this.groupName,
    this.approved = true,
    this.crestUrl = '',
    this.managerName = '',
    this.managerPhone = '',
    this.isDemo = false,
  });

  final String id;
  final String championshipId;
  final String name;
  final String city;

  /// Login do dirigente responsável por este time.
  final String? managerId;

  /// Grupo do time no formato grupos + mata-mata ('A', 'B', ...).
  /// Nulo antes do sorteio ou em outros formatos.
  final String? groupName;

  /// Falso quando o dirigente inscreveu a equipe e o organizador
  /// ainda não aprovou. Time pendente não entra em tabela nem jogos.
  final bool approved;

  /// Brasão: URL ou imagem pequena em data URI (base64).
  final String crestUrl;

  /// Responsável/dirigente e telefone: dado privado, guardado em
  /// team_contacts e só visível para organizador e dono do time.
  final String managerName;
  final String managerPhone;
  final bool isDemo;

  static const _unset = Object();

  Team copyWith({
    String? name,
    String? city,
    String? managerId,
    Object? groupName = _unset,
    bool? approved,
    String? crestUrl,
    String? managerName,
    String? managerPhone,
  }) =>
      Team(
        id: id,
        championshipId: championshipId,
        name: name ?? this.name,
        city: city ?? this.city,
        managerId: managerId ?? this.managerId,
        groupName: identical(groupName, _unset)
            ? this.groupName
            : groupName as String?,
        approved: approved ?? this.approved,
        crestUrl: crestUrl ?? this.crestUrl,
        managerName: managerName ?? this.managerName,
        managerPhone: managerPhone ?? this.managerPhone,
        isDemo: isDemo,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'championship_id': championshipId,
        'name': name,
        'city': city,
        'manager_id': managerId,
        'group_name': groupName,
        'approved': approved,
        'crest_url': crestUrl,
      };

  factory Team.fromMap(Map<String, dynamic> map) => Team(
        id: map['id'] as String,
        championshipId: map['championship_id'] as String? ?? '',
        name: map['name'] as String? ?? '',
        city: map['city'] as String? ?? '',
        managerId: map['manager_id'] as String?,
        groupName: map['group_name'] as String?,
        approved: map['approved'] as bool? ?? true,
        crestUrl: map['crest_url'] as String? ?? '',
        managerName: map['manager_name'] as String? ?? '',
        managerPhone: map['manager_phone'] as String? ?? '',
      );
}

class Athlete {
  const Athlete({
    required this.id,
    required this.teamId,
    required this.name,
    this.position = '',
    this.number,
    this.photoUrl = '',
    this.isDemo = false,
  });

  final String id;
  final String teamId;
  final String name;
  final String position;
  final int? number;

  /// Foto: URL ou imagem pequena em data URI (base64).
  final String photoUrl;
  final bool isDemo;

  Map<String, dynamic> toMap() => {
        'id': id,
        'team_id': teamId,
        'name': name,
        'position': position,
        'number': number,
        'photo_url': photoUrl,
      };

  factory Athlete.fromMap(Map<String, dynamic> map) => Athlete(
        id: map['id'] as String,
        teamId: map['team_id'] as String? ?? '',
        name: map['name'] as String? ?? '',
        position: map['position'] as String? ?? '',
        number: (map['number'] as num?)?.toInt(),
        photoUrl: map['photo_url'] as String? ?? '',
      );
}

extension AthleteCopy on Athlete {
  Athlete copyWith({String? name, String? position, int? number, String? photoUrl}) =>
      Athlete(id: id, teamId: teamId, name: name ?? this.name,
          position: position ?? this.position, number: number ?? this.number,
          photoUrl: photoUrl ?? this.photoUrl, isDemo: isDemo);
}

enum MatchStatus {
  agendado('Agendado'),
  finalizado('Finalizado');

  const MatchStatus(this.label);
  final String label;

  static MatchStatus fromName(String? name) => MatchStatus.values.firstWhere(
        (s) => s.name == name,
        orElse: () => MatchStatus.agendado,
      );
}

/// Fase do jogo dentro do campeonato.
enum MatchPhase {
  liga('Pontos corridos'),
  grupos('Fase de grupos'),
  eliminatoria('Fase eliminatória'),
  oitavas('Oitavas de final'),
  quartas('Quartas de final'),
  semifinal('Semifinal'),
  finalJogo('Final');

  const MatchPhase(this.label);
  final String label;

  bool get isKnockout => this != MatchPhase.liga && this != MatchPhase.grupos;

  /// Ordem de exibição das fases (grupos primeiro, final por último).
  int get order => switch (this) {
        MatchPhase.liga => 0,
        MatchPhase.grupos => 0,
        MatchPhase.eliminatoria => 1,
        MatchPhase.oitavas => 2,
        MatchPhase.quartas => 3,
        MatchPhase.semifinal => 4,
        MatchPhase.finalJogo => 5,
      };

  static MatchPhase fromName(String? name) => MatchPhase.values.firstWhere(
        (p) => p.name == name,
        orElse: () => MatchPhase.liga,
      );

  /// Nome da fase conforme quantos jogos ela tem (8 = oitavas etc.).
  static MatchPhase forBracketRound(int matchCount) => switch (matchCount) {
        1 => MatchPhase.finalJogo,
        2 => MatchPhase.semifinal,
        4 => MatchPhase.quartas,
        8 => MatchPhase.oitavas,
        _ => MatchPhase.eliminatoria,
      };
}

class MatchGame {
  const MatchGame({
    required this.id,
    required this.championshipId,
    this.homeTeamId,
    this.awayTeamId,
    this.round = 1,
    this.date,
    this.venue = '',
    this.homeGoals,
    this.awayGoals,
    this.status = MatchStatus.agendado,
    this.liveUrl = '',
    this.phase = MatchPhase.liga,
    this.groupName,
    this.bracketPosition,
    this.homePenalties,
    this.awayPenalties,
    this.isBye = false,
    this.isDemo = false,
  });

  final String id;
  final String championshipId;

  /// Nulos enquanto o confronto do mata-mata ainda não foi definido
  /// ("A definir") ou quando o time passou direto (folga/bye).
  final String? homeTeamId;
  final String? awayTeamId;
  final int round;
  final DateTime? date;
  final String venue;
  final int? homeGoals;
  final int? awayGoals;
  final MatchStatus status;

  /// Link da transmissão (YouTube etc.). Streaming próprio fica para depois.
  final String liveUrl;

  final MatchPhase phase;

  /// Grupo do jogo na fase de grupos ('A', 'B', ...).
  final String? groupName;

  /// Posição do confronto dentro da fase do mata-mata (0, 1, 2...).
  /// Os vencedores das posições 0 e 1 se enfrentam na fase seguinte, etc.
  final int? bracketPosition;

  /// Placar dos pênaltis, quando o mata-mata empata no tempo normal.
  final int? homePenalties;
  final int? awayPenalties;

  /// Verdadeiro quando o time passou direto de fase (folga), porque o
  /// número de classificados não fechava potência de 2.
  final bool isBye;
  final bool isDemo;

  bool get isFinished =>
      status == MatchStatus.finalizado &&
      homeGoals != null &&
      awayGoals != null;

  bool get isKnockout => phase.isKnockout;

  /// Vencedor do confronto do mata-mata (pênaltis desempatam).
  /// Nulo se ainda não acabou ou se empatou sem pênaltis lançados.
  String? get winnerTeamId {
    if (isBye) return homeTeamId ?? awayTeamId;
    if (!isFinished) return null;
    if (homeGoals! > awayGoals!) return homeTeamId;
    if (awayGoals! > homeGoals!) return awayTeamId;
    if (homePenalties != null && awayPenalties != null) {
      if (homePenalties! > awayPenalties!) return homeTeamId;
      if (awayPenalties! > homePenalties!) return awayTeamId;
    }
    return null;
  }

  static const _unset = Object();

  MatchGame copyWith({
    Object? homeTeamId = _unset,
    Object? awayTeamId = _unset,
    int? round,
    Object? date = _unset,
    String? venue,
    Object? homeGoals = _unset,
    Object? awayGoals = _unset,
    MatchStatus? status,
    String? liveUrl,
    MatchPhase? phase,
    Object? groupName = _unset,
    Object? bracketPosition = _unset,
    Object? homePenalties = _unset,
    Object? awayPenalties = _unset,
    bool? isBye,
  }) =>
      MatchGame(
        id: id,
        championshipId: championshipId,
        homeTeamId: identical(homeTeamId, _unset)
            ? this.homeTeamId
            : homeTeamId as String?,
        awayTeamId: identical(awayTeamId, _unset)
            ? this.awayTeamId
            : awayTeamId as String?,
        round: round ?? this.round,
        date: identical(date, _unset) ? this.date : date as DateTime?,
        venue: venue ?? this.venue,
        homeGoals:
            identical(homeGoals, _unset) ? this.homeGoals : homeGoals as int?,
        awayGoals:
            identical(awayGoals, _unset) ? this.awayGoals : awayGoals as int?,
        status: status ?? this.status,
        liveUrl: liveUrl ?? this.liveUrl,
        phase: phase ?? this.phase,
        groupName: identical(groupName, _unset)
            ? this.groupName
            : groupName as String?,
        bracketPosition: identical(bracketPosition, _unset)
            ? this.bracketPosition
            : bracketPosition as int?,
        homePenalties: identical(homePenalties, _unset)
            ? this.homePenalties
            : homePenalties as int?,
        awayPenalties: identical(awayPenalties, _unset)
            ? this.awayPenalties
            : awayPenalties as int?,
        isBye: isBye ?? this.isBye,
        isDemo: isDemo,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'championship_id': championshipId,
        'home_team_id': homeTeamId,
        'away_team_id': awayTeamId,
        'round': round,
        'match_date': date?.toIso8601String(),
        'venue': venue,
        'home_goals': homeGoals,
        'away_goals': awayGoals,
        'status': status.name,
        'live_url': liveUrl,
        'phase': phase.name,
        'group_name': groupName,
        'bracket_position': bracketPosition,
        'home_penalties': homePenalties,
        'away_penalties': awayPenalties,
        'is_bye': isBye,
      };

  factory MatchGame.fromMap(Map<String, dynamic> map) => MatchGame(
        id: map['id'] as String,
        championshipId: map['championship_id'] as String? ?? '',
        homeTeamId: map['home_team_id'] as String?,
        awayTeamId: map['away_team_id'] as String?,
        round: (map['round'] as num?)?.toInt() ?? 1,
        date: DateTime.tryParse(map['match_date'] as String? ?? ''),
        venue: map['venue'] as String? ?? '',
        homeGoals: (map['home_goals'] as num?)?.toInt(),
        awayGoals: (map['away_goals'] as num?)?.toInt(),
        status: MatchStatus.fromName(map['status'] as String?),
        liveUrl: map['live_url'] as String? ?? '',
        phase: MatchPhase.fromName(map['phase'] as String?),
        groupName: map['group_name'] as String?,
        bracketPosition: (map['bracket_position'] as num?)?.toInt(),
        homePenalties: (map['home_penalties'] as num?)?.toInt(),
        awayPenalties: (map['away_penalties'] as num?)?.toInt(),
        isBye: map['is_bye'] as bool? ?? false,
      );
}

/// Linha da tabela de classificação, calculada dos resultados.
class StandingRow {
  StandingRow(this.team);

  final Team team;
  int played = 0;
  int wins = 0;
  int draws = 0;
  int losses = 0;
  int goalsFor = 0;
  int goalsAgainst = 0;

  int get points => wins * 3 + draws;
  int get goalDifference => goalsFor - goalsAgainst;
}

/// Calcula a classificação: 3 pontos por vitória, 1 por empate.
/// Critérios de desempate: pontos, vitórias, saldo, gols marcados, nome.
List<StandingRow> computeStandings(List<Team> teams, List<MatchGame> matches) {
  final rows = {for (final t in teams) t.id: StandingRow(t)};

  for (final m in matches.where((m) => m.isFinished && !m.isKnockout)) {
    final home = rows[m.homeTeamId];
    final away = rows[m.awayTeamId];
    if (home == null || away == null) continue;

    home.played++;
    away.played++;
    home.goalsFor += m.homeGoals!;
    home.goalsAgainst += m.awayGoals!;
    away.goalsFor += m.awayGoals!;
    away.goalsAgainst += m.homeGoals!;

    if (m.homeGoals! > m.awayGoals!) {
      home.wins++;
      away.losses++;
    } else if (m.homeGoals! < m.awayGoals!) {
      away.wins++;
      home.losses++;
    } else {
      home.draws++;
      away.draws++;
    }
  }

  final list = rows.values.toList()
    ..sort((a, b) {
      var c = b.points.compareTo(a.points);
      if (c != 0) return c;
      c = b.wins.compareTo(a.wins);
      if (c != 0) return c;
      c = b.goalDifference.compareTo(a.goalDifference);
      if (c != 0) return c;
      c = b.goalsFor.compareTo(a.goalsFor);
      if (c != 0) return c;
      return a.team.name.compareTo(b.team.name);
    });
  return list;
}

/// Gera os jogos de turno único: todos contra todos uma vez,
/// organizados em rodadas pelo método do círculo.
/// Com número ímpar de times, um time folga por rodada.
List<MatchGame> generateRoundRobin({
  required String championshipId,
  required List<Team> teams,
  required String Function() newId,
  bool doubleRound = false,
  MatchPhase phase = MatchPhase.liga,
  String? groupName,
}) {
  if (teams.length < 2) return const [];

  final ids = teams.map((t) => t.id).toList();
  if (ids.length.isOdd) ids.add('__folga__');

  final n = ids.length;
  final rounds = n - 1;
  final rotating = List<String>.from(ids);
  final matches = <MatchGame>[];

  for (var round = 1; round <= rounds; round++) {
    for (var i = 0; i < n ~/ 2; i++) {
      final a = rotating[i];
      final b = rotating[n - 1 - i];
      if (a == '__folga__' || b == '__folga__') continue;
      // Alterna mando de campo por rodada para equilibrar.
      final homeFirst = (round + i).isEven;
      matches.add(MatchGame(
        id: newId(),
        championshipId: championshipId,
        homeTeamId: homeFirst ? a : b,
        awayTeamId: homeFirst ? b : a,
        round: round,
        phase: phase,
        groupName: groupName,
      ));
      if (doubleRound) {
        // Returno: mesmo confronto, mando invertido, rodadas seguintes.
        matches.add(MatchGame(
          id: newId(),
          championshipId: championshipId,
          homeTeamId: homeFirst ? b : a,
          awayTeamId: homeFirst ? a : b,
          round: round + rounds,
          phase: phase,
          groupName: groupName,
        ));
      }
    }
    // Gira todos menos o primeiro.
    final last = rotating.removeLast();
    rotating.insert(1, last);
  }
  return matches;
}

/// Nomes dos grupos: A, B, C... (depois de Z, AA, AB...).
String groupNameForIndex(int index) {
  var name = '';
  var i = index;
  do {
    name = String.fromCharCode(65 + (i % 26)) + name;
    i = i ~/ 26 - 1;
  } while (i >= 0);
  return name;
}

/// Sorteia os times nos grupos de forma aleatória e equilibrada:
/// embaralha e distribui um a um, então os grupos diferem de no
/// máximo 1 time (ex.: 20 times em 4 grupos = 5 em cada).
/// Retorna os grupos na ordem A, B, C...
List<List<Team>> drawGroups(
  List<Team> teams,
  int groupCount, {
  Random? random,
}) {
  if (groupCount < 1) return const [];
  final shuffled = List<Team>.from(teams)..shuffle(random ?? Random());
  final groups = List.generate(groupCount, (_) => <Team>[]);
  for (var i = 0; i < shuffled.length; i++) {
    groups[i % groupCount].add(shuffled[i]);
  }
  return groups;
}

/// Quantos grupos saem de um tamanho desejado (ex.: 20 times em
/// grupos de 5 = 4 grupos; 18 em grupos de 5 = 4 grupos, 5/5/4/4).
int groupCountForSize(int teamCount, int groupSize) {
  if (groupSize < 1 || teamCount < 1) return 1;
  return (teamCount + groupSize - 1) ~/ groupSize;
}

/// Valida a configuração de grupos. Retorna a mensagem de erro em
/// pt-BR, ou null se estiver tudo certo.
String? validateGroupConfig({
  required int teamCount,
  required int groupCount,
  required int qualifiersPerGroup,
}) {
  if (groupCount < 2) {
    return 'Escolha pelo menos 2 grupos para o formato grupos + mata-mata.';
  }
  if (teamCount < groupCount * 2) {
    return 'Com $teamCount times não dá para montar $groupCount grupos: '
        'cada grupo precisa de pelo menos 2 times. '
        'Cadastre mais times ou diminua o número de grupos.';
  }
  final smallestGroup = teamCount ~/ groupCount;
  if (qualifiersPerGroup < 1) {
    return 'Pelo menos 1 time por grupo precisa se classificar.';
  }
  if (qualifiersPerGroup > smallestGroup) {
    return 'Não dá para classificar $qualifiersPerGroup por grupo: '
        'o menor grupo terá $smallestGroup times. '
        'Diminua os classificados ou o número de grupos.';
  }
  if (groupCount * qualifiersPerGroup < 2) {
    return 'O mata-mata precisa de pelo menos 2 classificados no total.';
  }
  return null;
}

/// Jogos da fase de grupos: todos contra todos dentro de cada grupo,
/// só ida ou ida e volta conforme [doubleRound].
List<MatchGame> generateGroupFixtures({
  required String championshipId,
  required List<List<Team>> groups,
  required String Function() newId,
  bool doubleRound = false,
}) {
  final matches = <MatchGame>[];
  for (var g = 0; g < groups.length; g++) {
    matches.addAll(generateRoundRobin(
      championshipId: championshipId,
      teams: groups[g],
      newId: newId,
      doubleRound: doubleRound,
      phase: MatchPhase.grupos,
      groupName: groupNameForIndex(g),
    ));
  }
  return matches;
}

/// Tabelas separadas por grupo, na ordem A, B, C...
/// Só contam jogos da fase de grupos.
Map<String, List<StandingRow>> computeGroupStandings(
  List<Team> teams,
  List<MatchGame> matches,
) {
  final byGroup = <String, List<Team>>{};
  for (final t in teams) {
    final g = t.groupName;
    if (g != null) byGroup.putIfAbsent(g, () => []).add(t);
  }
  final names = byGroup.keys.toList()..sort();
  return {
    for (final name in names)
      name: computeStandings(
        byGroup[name]!,
        matches.where((m) => m.phase == MatchPhase.grupos).toList(),
      ),
  };
}

/// Ordem dos "cabeças de chave" no chaveamento: 1ºs de cada grupo
/// primeiro, depois os 2ºs, etc. Com 2 grupos e 2 classificados,
/// isso cruza 1ºA x 2ºB e 1ºB x 2ºA.
List<Team> knockoutSeeds(List<List<Team>> qualifiedByGroup) {
  if (qualifiedByGroup.isEmpty) return const [];
  final maxQualifiers =
      qualifiedByGroup.map((g) => g.length).reduce((a, b) => a > b ? a : b);
  final seeds = <Team>[];
  for (var pos = 0; pos < maxQualifiers; pos++) {
    for (final group in qualifiedByGroup) {
      if (pos < group.length) seeds.add(group[pos]);
    }
  }
  return seeds;
}

/// Ordem padrão de cabeças de chave numa chave de [size] vagas:
/// para 8, [1, 8, 4, 5, 2, 7, 3, 6] — confrontos vizinhos.
List<int> _bracketSeedOrder(int size) {
  var order = [1, 2];
  while (order.length < size) {
    final next = <int>[];
    final sum = order.length * 2 + 1;
    for (final seed in order) {
      next.add(seed);
      next.add(sum - seed);
    }
    order = next;
  }
  return order;
}

/// Monta o chaveamento completo do mata-mata a partir dos classificados
/// por grupo (cada lista em ordem de classificação).
///
/// Se o total de classificados não for potência de 2, os melhores
/// colocados passam direto (folga/bye) para a fase seguinte.
/// As fases seguintes já nascem como "A definir" e são preenchidas
/// conforme os resultados saem (ver [applyKnockoutAdvancement]).
List<MatchGame> generateKnockoutBracket({
  required String championshipId,
  required List<List<Team>> qualifiedByGroup,
  required String Function() newId,
}) {
  final seeds = knockoutSeeds(qualifiedByGroup);
  if (seeds.length < 2) return const [];

  var bracketSize = 2;
  while (bracketSize < seeds.length) {
    bracketSize *= 2;
  }
  final seedOrder = _bracketSeedOrder(bracketSize);
  Team? seedAt(int position) {
    final seed = seedOrder[position];
    return seed <= seeds.length ? seeds[seed - 1] : null;
  }

  final matches = <MatchGame>[];
  var roundMatchCount = bracketSize ~/ 2;
  var isFirstRound = true;
  while (roundMatchCount >= 1) {
    final phase = MatchPhase.forBracketRound(roundMatchCount);
    for (var pos = 0; pos < roundMatchCount; pos++) {
      Team? home;
      Team? away;
      var isBye = false;
      if (isFirstRound) {
        home = seedAt(pos * 2);
        away = seedAt(pos * 2 + 1);
        isBye = (home == null) != (away == null);
      }
      matches.add(MatchGame(
        id: newId(),
        championshipId: championshipId,
        homeTeamId: home?.id,
        awayTeamId: away?.id,
        round: phase.order,
        phase: phase,
        bracketPosition: pos,
        isBye: isBye,
        status: isBye ? MatchStatus.finalizado : MatchStatus.agendado,
      ));
    }
    isFirstRound = false;
    roundMatchCount ~/= 2;
  }
  return applyKnockoutAdvancement(matches);
}

/// Preenche as fases seguintes do mata-mata com os vencedores já
/// definidos (incluindo quem passou direto por folga).
/// Retorna a lista atualizada; jogos sem vencedor ainda ficam "A definir".
List<MatchGame> applyKnockoutAdvancement(List<MatchGame> matches) {
  final result = List<MatchGame>.from(matches);
  // Da primeira fase para a final, para a folga já cair na fase seguinte.
  final knockout = result.where((m) => m.isKnockout).toList()
    ..sort((a, b) {
      final byPhase = a.phase.order.compareTo(b.phase.order);
      if (byPhase != 0) return byPhase;
      return (a.bracketPosition ?? 0).compareTo(b.bracketPosition ?? 0);
    });

  for (final match in knockout) {
    final winner = match.winnerTeamId;
    if (winner == null || match.phase == MatchPhase.finalJogo) continue;
    final position = match.bracketPosition ?? 0;
    final nextIndex = result.indexWhere(
      (m) =>
          m.isKnockout &&
          m.phase.order == match.phase.order + 1 &&
          m.bracketPosition == position ~/ 2,
    );
    if (nextIndex < 0) continue;
    final next = result[nextIndex];
    result[nextIndex] = position.isEven
        ? next.copyWith(homeTeamId: winner)
        : next.copyWith(awayTeamId: winner);
  }
  return result;
}

/// Campeão, se a final já tiver vencedor.
String? championTeamId(List<MatchGame> matches) {
  for (final m in matches) {
    if (m.phase == MatchPhase.finalJogo) return m.winnerTeamId;
  }
  return null;
}

/// Tipo de lance registrado na súmula pós-jogo.
enum MatchEventType {
  gol('Gol'),
  assistencia('Assistência'),
  cartaoAmarelo('Cartão amarelo'),
  cartaoVermelho('Cartão vermelho');

  const MatchEventType(this.label);
  final String label;

  static MatchEventType fromName(String? name) =>
      MatchEventType.values.firstWhere(
        (t) => t.name == name,
        orElse: () => MatchEventType.gol,
      );
}

/// Lance da súmula: gol ou cartão, com atleta e minuto (opcional).
class MatchEvent {
  const MatchEvent({
    required this.id,
    required this.matchId,
    required this.championshipId,
    required this.teamId,
    required this.type,
    this.athleteId,
    this.athleteName = '',
    this.minute,
    this.isDemo = false,
  });

  final String id;
  final String matchId;
  final String championshipId;
  final String teamId;
  final MatchEventType type;
  final String? athleteId;

  /// Nome guardado na súmula mesmo se o atleta sair do cadastro.
  final String athleteName;
  final int? minute;
  final bool isDemo;

  Map<String, dynamic> toMap() => {
        'id': id,
        'match_id': matchId,
        'championship_id': championshipId,
        'team_id': teamId,
        'athlete_id': athleteId,
        'athlete_name': athleteName,
        'type': type.name,
        'minute': minute,
      };

  factory MatchEvent.fromMap(Map<String, dynamic> map) => MatchEvent(
        id: map['id'] as String,
        matchId: map['match_id'] as String? ?? '',
        championshipId: map['championship_id'] as String? ?? '',
        teamId: map['team_id'] as String? ?? '',
        athleteId: map['athlete_id'] as String?,
        athleteName: map['athlete_name'] as String? ?? '',
        type: MatchEventType.fromName(map['type'] as String?),
        minute: (map['minute'] as num?)?.toInt(),
      );
}

/// Placar calculado dos gols registrados na súmula.
({int home, int away}) scoreFromEvents(
  MatchGame match,
  List<MatchEvent> events,
) {
  var home = 0;
  var away = 0;
  for (final e in events
      .where((e) => e.matchId == match.id && e.type == MatchEventType.gol)) {
    if (e.teamId == match.homeTeamId) home++;
    if (e.teamId == match.awayTeamId) away++;
  }
  return (home: home, away: away);
}

class TopScorerRow {
  const TopScorerRow({
    required this.athleteName,
    required this.teamId,
    required this.goals,
  });

  final String athleteName;
  final String teamId;
  final int goals;
}

/// Artilharia do campeonato a partir dos gols da súmula.
List<TopScorerRow> computeTopScorers(List<MatchEvent> events) =>
    computeLeaders(events, MatchEventType.gol);

class CardControlRow {
  const CardControlRow({
    required this.athleteName,
    required this.teamId,
    required this.yellows,
    required this.reds,
    required this.suspendedNextMatch,
  });

  final String athleteName;
  final String teamId;
  final int yellows;
  final int reds;

  /// Suspensão simples: vermelho no jogo mais recente do time ou
  /// terceiro amarelo acumulado. É um alerta para o organizador
  /// conferir o regulamento, não uma punição automática definitiva.
  final bool suspendedNextMatch;
}

/// Controle de cartões por atleta, com a regra de suspensão do
/// campeonato: [yellowsForSuspension] amarelos acumulados suspendem
/// do próximo jogo; vermelho suspende por [redSuspensionMatches]
/// jogo(s). Depois de cumprir, o alerta sai sozinho.
List<CardControlRow> computeCardControl(
  List<MatchEvent> events,
  List<MatchGame> matches, {
  int yellowsForSuspension = 3,
  int redSuspensionMatches = 1,
}) {
  final finished = matches.where((m) => m.isFinished).toList()
    ..sort((a, b) =>
        (a.date ?? DateTime(2000)).compareTo(b.date ?? DateTime(2000)));
  final matchIndex = {
    for (var i = 0; i < finished.length; i++) finished[i].id: i,
  };
  // Jogos finalizados de cada time, em ordem.
  final teamMatchIds = <String, List<String>>{};
  for (final m in finished) {
    if (m.homeTeamId != null) {
      teamMatchIds.putIfAbsent(m.homeTeamId!, () => []).add(m.id);
    }
    if (m.awayTeamId != null) {
      teamMatchIds.putIfAbsent(m.awayTeamId!, () => []).add(m.id);
    }
  }

  bool suspensionPending(String teamId, String triggerMatchId, int games) {
    final teamMatches = teamMatchIds[teamId] ?? const [];
    final triggerPos = teamMatches.indexOf(triggerMatchId);
    if (triggerPos < 0) return true;
    final playedAfter = teamMatches.length - triggerPos - 1;
    return playedAfter < games;
  }

  final byAthlete = <String, List<MatchEvent>>{};
  for (final e in events.where((e) =>
      e.type == MatchEventType.cartaoAmarelo ||
      e.type == MatchEventType.cartaoVermelho)) {
    final name =
        e.athleteName.trim().isEmpty ? 'Não identificado' : e.athleteName;
    final key = '${e.teamId}|${e.athleteId ?? name.toLowerCase()}';
    byAthlete.putIfAbsent(key, () => []).add(e);
  }

  final rows = <CardControlRow>[];
  for (final entry in byAthlete.entries) {
    final athleteEvents = entry.value
      ..sort((a, b) => (matchIndex[a.matchId] ?? 999)
          .compareTo(matchIndex[b.matchId] ?? 999));
    var yellows = 0;
    var reds = 0;
    var suspended = false;
    for (final e in athleteEvents) {
      if (e.type == MatchEventType.cartaoAmarelo) {
        yellows++;
        if (yellowsForSuspension > 0 &&
            yellows % yellowsForSuspension == 0 &&
            suspensionPending(e.teamId, e.matchId, 1)) {
          suspended = true;
        }
      } else {
        reds++;
        if (suspensionPending(e.teamId, e.matchId, redSuspensionMatches)) {
          suspended = true;
        }
      }
    }
    final first = athleteEvents.first;
    rows.add(CardControlRow(
      athleteName: first.athleteName.trim().isEmpty
          ? 'Não identificado'
          : first.athleteName,
      teamId: first.teamId,
      yellows: yellows,
      reds: reds,
      suspendedNextMatch: suspended,
    ));
  }
  return rows
    ..sort((a, b) {
      if (a.suspendedNextMatch != b.suspendedNextMatch) {
        return a.suspendedNextMatch ? -1 : 1;
      }
      final byReds = b.reds.compareTo(a.reds);
      if (byReds != 0) return byReds;
      return b.yellows.compareTo(a.yellows);
    });
}

/// Líderes de um tipo de lance (artilharia, assistências...).
/// A estrutura de eventos já guarda atleta, time, jogo e minuto,
/// pronta para pontuar desempenho no futuro (tipo Cartola) sem
/// mudar o banco — mas o fantasy em si não faz parte desta versão.
List<TopScorerRow> computeLeaders(
  List<MatchEvent> events,
  MatchEventType type,
) {
  final byAthlete = <String, TopScorerRow>{};
  for (final e in events.where((e) => e.type == type)) {
    final name =
        e.athleteName.trim().isEmpty ? 'Não identificado' : e.athleteName;
    final key = '${e.teamId}|${e.athleteId ?? name.toLowerCase()}';
    final old = byAthlete[key];
    byAthlete[key] = TopScorerRow(
      athleteName: name,
      teamId: e.teamId,
      goals: (old?.goals ?? 0) + 1,
    );
  }
  return byAthlete.values.toList()
    ..sort((a, b) {
      final byCount = b.goals.compareTo(a.goals);
      if (byCount != 0) return byCount;
      return a.athleteName.compareTo(b.athleteName);
    });
}

/// Estatísticas de um atleta no campeonato (espaço do jogador).
class AthleteStats {
  const AthleteStats({
    required this.goals,
    required this.assists,
    required this.yellows,
    required this.reds,
    required this.suspendedNextMatch,
  });

  final int goals;
  final int assists;
  final int yellows;
  final int reds;
  final bool suspendedNextMatch;
}

AthleteStats computeAthleteStats({
  required Athlete athlete,
  required List<MatchEvent> events,
  required List<MatchGame> matches,
  int yellowsForSuspension = 3,
}) {
  bool isHis(MatchEvent e) =>
      e.athleteId == athlete.id ||
      (e.athleteId == null &&
          e.teamId == athlete.teamId &&
          e.athleteName.toLowerCase() == athlete.name.toLowerCase());
  final his = events.where(isHis).toList();
  final cards = computeCardControl(
    events,
    matches,
    yellowsForSuspension: yellowsForSuspension,
  ).where((c) =>
      c.teamId == athlete.teamId &&
      c.athleteName.toLowerCase() == athlete.name.toLowerCase());
  return AthleteStats(
    goals: his.where((e) => e.type == MatchEventType.gol).length,
    assists: his.where((e) => e.type == MatchEventType.assistencia).length,
    yellows: his.where((e) => e.type == MatchEventType.cartaoAmarelo).length,
    reds: his.where((e) => e.type == MatchEventType.cartaoVermelho).length,
    suspendedNextMatch: cards.any((c) => c.suspendedNextMatch),
  );
}
