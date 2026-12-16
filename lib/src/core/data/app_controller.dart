import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../models/models.dart';
import 'demo_data.dart';

/// Estado central do app.
///
/// Sem chaves do Supabase: MODO DEMONSTRAÇÃO — dados de exemplo em memória,
/// login de teste com qualquer email/senha e papel escolhido na tela.
/// Com chaves: Supabase de verdade (Auth + banco), sessão persistente.
class AppController extends ChangeNotifier {
  AppController() {
    if (AppConfig.isDemo) {
      _championships = DemoData.championships();
      _teams = DemoData.teams();
      _athletes = DemoData.athletes();
      _matches = DemoData.matches();
      _events = DemoData.events();
    }
  }

  bool get isDemo => AppConfig.isDemo;
  bool loading = false;
  String? errorMessage;

  AppUser? _user;
  AppUser? get user => _user;
  bool get isLoggedIn => _user != null;

  List<Championship> _championships = [];
  List<Team> _teams = [];
  List<Athlete> _athletes = [];
  List<MatchGame> _matches = [];
  List<MatchEvent> _events = [];

  List<Championship> get championships => List.unmodifiable(_championships);
  List<Team> get teams => List.unmodifiable(_teams);
  List<Athlete> get athletes => List.unmodifiable(_athletes);
  List<MatchGame> get matches => List.unmodifiable(_matches);
  List<MatchEvent> get events => List.unmodifiable(_events);

  SupabaseClient get _db => Supabase.instance.client;
  final _random = Random();

  String newId() {
    // UUID v4 simples, suficiente para ids gerados no cliente.
    String hex(int n) =>
        List.generate(n, (_) => _random.nextInt(16).toRadixString(16)).join();
    return '${hex(8)}-${hex(4)}-4${hex(3)}-'
        '${(8 + _random.nextInt(4)).toRadixString(16)}${hex(3)}-${hex(12)}';
  }

  // ---------------------------------------------------------------- consultas
  List<Championship> get publicChampionships => _championships
      .where((c) => c.status != ChampionshipStatus.planejamento)
      .toList();

  List<Championship> get myChampionships =>
      _championships.where((c) => c.ownerId == _user?.id).toList();

  Championship? championshipById(String id) {
    for (final c in _championships) {
      if (c.id == id) return c;
    }
    return null;
  }

  Team? teamById(String? id) {
    if (id == null) return null;
    for (final t in _teams) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Times aprovados: são os que entram em tabela, sorteio e jogos.
  List<Team> teamsOf(String championshipId) => _teams
      .where((t) => t.championshipId == championshipId && t.approved)
      .toList();

  /// Inscrições feitas por dirigentes aguardando aprovação.
  List<Team> pendingTeamsOf(String championshipId) => _teams
      .where((t) => t.championshipId == championshipId && !t.approved)
      .toList();

  /// Equipes do dirigente logado (aprovadas e pendentes).
  List<Team> get myTeams {
    if (_user == null) return const [];
    return _teams
        .where((t) => t.managerId == _user!.id || t.id == _user!.teamId)
        .toList();
  }

  /// Campeonatos abertos para inscrição de equipe por dirigente.
  List<Championship> get enrollableChampionships => _championships
      .where((c) => c.status != ChampionshipStatus.finalizado)
      .toList();

  List<MatchEvent> eventsOfMatch(String matchId) =>
      _events.where((e) => e.matchId == matchId).toList()
        ..sort((a, b) => (a.minute ?? 999).compareTo(b.minute ?? 999));

  List<MatchEvent> eventsOfChampionship(String championshipId) =>
      _events.where((e) => e.championshipId == championshipId).toList();

  List<MatchGame> matchesOf(String championshipId) {
    final list = _matches
        .where((m) => m.championshipId == championshipId)
        .toList()
      ..sort((a, b) {
        final byPhase = a.phase.order.compareTo(b.phase.order);
        if (byPhase != 0) return byPhase;
        final byGroup = (a.groupName ?? '').compareTo(b.groupName ?? '');
        if (byGroup != 0) return byGroup;
        final r = a.round.compareTo(b.round);
        if (r != 0) return r;
        final byBracket =
            (a.bracketPosition ?? 0).compareTo(b.bracketPosition ?? 0);
        if (byBracket != 0) return byBracket;
        return (a.date ?? DateTime(2100)).compareTo(b.date ?? DateTime(2100));
      });
    return list;
  }

  List<Athlete> athletesOf(String teamId) =>
      _athletes.where((a) => a.teamId == teamId).toList();

  /// Time do usuário logado (dirigente/atleta), se houver vínculo.
  Team? get myTeam {
    final teamId = _user?.teamId;
    if (teamId != null) return teamById(teamId);
    if (_user?.role == UserRole.dirigente) {
      for (final t in _teams) {
        if (t.managerId == _user!.id) return t;
      }
    }
    return null;
  }

  bool canManageChampionship(Championship c) =>
      _user != null &&
      _user!.role == UserRole.organizador &&
      c.ownerId == _user!.id;

  bool canManageTeam(Team t) {
    if (_user == null) return false;
    if (_user!.role == UserRole.dirigente &&
        (t.managerId == _user!.id || t.id == _user!.teamId)) {
      return true;
    }
    final champ = championshipById(t.championshipId);
    return champ != null && canManageChampionship(champ);
  }

  // ------------------------------------------------------------------- sessão
  Future<void> init() async {
    if (isDemo) return;
    loading = true;
    notifyListeners();
    try {
      final sessionUser = _db.auth.currentUser;
      if (sessionUser != null) {
        _user = await _fetchProfile(sessionUser.id, sessionUser.email ?? '');
      }
      await refresh();
    } catch (e) {
      errorMessage = 'Não foi possível carregar os dados. Tente de novo.';
      debugPrint('init: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<AppUser?> _fetchProfile(String id, String email) async {
    final row = await _db.from('profiles').select().eq('id', id).maybeSingle();
    if (row == null) {
      // Primeiro login após confirmar o email: cria o perfil com os dados
      // guardados no cadastro (nome e papel).
      final meta = _db.auth.currentUser?.userMetadata ?? const {};
      final name = (meta['name'] as String?)?.trim();
      final role = UserRole.fromName(meta['role'] as String?);
      final displayName =
          (name == null || name.isEmpty) ? email.split('@').first : name;
      try {
        await _db.from('profiles').upsert({
          'id': id,
          'name': displayName,
          'role': role.name,
        });
      } catch (e) {
        debugPrint('criar perfil no primeiro login: $e');
      }
      return AppUser(id: id, name: displayName, email: email, role: role);
    }
    return AppUser(
      id: id,
      name: row['name'] as String? ?? '',
      email: email,
      role: UserRole.fromName(row['role'] as String?),
      teamId: row['team_id'] as String?,
    );
  }

  Future<String?> signIn(String email, String password) async {
    if (isDemo) {
      // Login de teste: papel escolhido depois, na tela de demonstração.
      _user = AppUser(
        id: DemoData.demoOrganizerId,
        name: email.split('@').first,
        email: email,
        role: UserRole.organizador,
      );
      notifyListeners();
      return null;
    }
    try {
      final res =
          await _db.auth.signInWithPassword(email: email, password: password);
      final u = res.user;
      if (u == null) return 'Não foi possível entrar. Confira os dados.';
      _user = await _fetchProfile(u.id, u.email ?? email);
      await refresh();
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return _authErrorPt(e.message);
    } catch (_) {
      return 'Erro de conexão. Verifique sua internet e tente de novo.';
    }
  }

  /// No modo demonstração, troca o papel do login de teste.
  void setDemoRole(UserRole role) {
    if (!isDemo || _user == null) return;
    _user = _user!.copyWith(
      role: role,
      teamId: (role == UserRole.dirigente || role == UserRole.atleta)
          ? 'demo-time-1'
          : null,
    );
    notifyListeners();
  }

  Future<String?> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    if (isDemo) {
      _user = AppUser(
        id: DemoData.demoOrganizerId,
        name: name,
        email: email,
        role: role,
        teamId: (role == UserRole.dirigente || role == UserRole.atleta)
            ? 'demo-time-1'
            : null,
      );
      notifyListeners();
      return null;
    }
    try {
      final res = await _db.auth.signUp(
        email: email,
        password: password,
        data: {'name': name, 'role': role.name},
      );
      final u = res.user;
      if (u == null || res.session == null) {
        // Sem sessão (confirmação de email ligada) ainda não dá para gravar
        // o perfil: o banco barra. O perfil é criado no primeiro login.
        return 'Cadastro criado! Confirme pelo email que enviamos e depois '
            'entre com email e senha.';
      }
      await _db.from('profiles').upsert({
        'id': u.id,
        'name': name,
        'role': role.name,
      });
      _user = AppUser(id: u.id, name: name, email: email, role: role);
      await refresh();
      notifyListeners();
      return null;
    } on AuthException catch (e) {
      return _authErrorPt(e.message);
    } catch (_) {
      return 'Erro de conexão. Verifique sua internet e tente de novo.';
    }
  }

  Future<String?> resetPassword(String email) async {
    if (isDemo) {
      return 'Modo demonstração: a recuperação de senha funciona '
          'quando o backend estiver conectado.';
    }
    try {
      await _db.auth.resetPasswordForEmail(email);
      return null;
    } on AuthException catch (e) {
      return _authErrorPt(e.message);
    } catch (_) {
      return 'Erro de conexão. Tente de novo.';
    }
  }

  Future<void> signOut() async {
    if (!isDemo) {
      await _db.auth.signOut();
    }
    _user = null;
    notifyListeners();
  }

  String _authErrorPt(String message) {
    final m = message.toLowerCase();
    if (m.contains('invalid login')) return 'Email ou senha incorretos.';
    if (m.contains('already registered') || m.contains('already exists')) {
      return 'Este email já tem conta. Tente entrar.';
    }
    if (m.contains('rate limit') || m.contains('too many')) {
      return 'Muitas tentativas seguidas. Espere alguns minutos e tente '
          'de novo.';
    }
    if (m.contains('not confirmed') || m.contains('confirm your email')) {
      return 'Confirme seu email pelo link que enviamos e depois entre.';
    }
    if (m.contains('password')) {
      return 'Senha fraca: use pelo menos 6 caracteres.';
    }
    if (m.contains('invalid') && m.contains('email')) {
      return 'Confira o email informado.';
    }
    if (m.contains('email')) return 'Confira o email informado.';
    return 'Não foi possível concluir. Tente de novo.';
  }

  // ------------------------------------------------------------------- dados
  Future<void> refresh() async {
    if (isDemo) return;
    final champs = await _db
        .from('championships')
        .select()
        .order('created_at', ascending: false);
    final teams = await _db.from('teams').select().order('name');
    final athletes = await _db.from('athletes').select().order('name');
    final matches = await _db.from('matches').select().order('round');
    final events = await _db.from('match_events').select();
    _championships = [
      for (final r in champs) Championship.fromMap(r),
    ];
    _teams = [for (final r in teams) Team.fromMap(r)];
    // Contato privado do responsável (só organizador/dono lê via RLS).
    try {
      final contacts = await _db.from('team_contacts').select();
      final byTeam = {for (final r in contacts) r['team_id'] as String: r};
      _teams = [
        for (final t in _teams)
          byTeam[t.id] == null
              ? t
              : t.copyWith(
                  managerName: byTeam[t.id]!['manager_name'] as String? ?? '',
                  managerPhone:
                      byTeam[t.id]!['manager_phone'] as String? ?? '',
                ),
      ];
    } catch (_) {
      // Tabela ainda não criada (migração pendente): segue sem contato.
    }
    _athletes = [for (final r in athletes) Athlete.fromMap(r)];
    _matches = [for (final r in matches) MatchGame.fromMap(r)];
    _events = [for (final r in events) MatchEvent.fromMap(r)];
    notifyListeners();
  }

  Future<String?> saveChampionship(Championship champ) async {
    final index = _championships.indexWhere((c) => c.id == champ.id);
    if (isDemo) {
      if (index >= 0) {
        _championships[index] = champ;
      } else {
        _championships = [champ, ..._championships];
      }
      notifyListeners();
      return null;
    }
    try {
      try {
        await _db.from('championships').upsert(champ.toMap());
      } catch (_) {
        final legacy = champ.toMap()..remove('logo_url');
        await _db.from('championships').upsert(legacy);
        if (champ.logoUrl.isNotEmpty) {
          await refresh();
          return 'Campeonato salvo, mas a logo precisa da atualização '
              'do banco (SQL novo) para gravar.';
        }
      }
      await refresh();
      return null;
    } catch (e) {
      debugPrint('saveChampionship: $e');
      return 'Não foi possível salvar o campeonato.';
    }
  }

  Future<String?> saveTeam(Team team) async {
    final existing = teamById(team.id);
    final champ = championshipById(team.championshipId);
    final isOrganizer = champ != null && canManageChampionship(champ);
    final isOwnManager = _user?.role == UserRole.dirigente &&
        (team.managerId == _user!.id || team.id == _user!.teamId);
    if (!isOrganizer && !isOwnManager) {
      return 'Você só pode editar a sua própria equipe.';
    }
    // Dirigente não aprova a própria inscrição.
    if (!isOrganizer &&
        existing != null &&
        team.approved != existing.approved) {
      return 'Só o organizador aprova a inscrição da equipe.';
    }
    final index = _teams.indexWhere((t) => t.id == team.id);
    if (isDemo) {
      if (index >= 0) {
        _teams[index] = team;
      } else {
        _teams = [..._teams, team];
      }
      notifyListeners();
      return null;
    }
    try {
      try {
        await _db.from('teams').upsert(team.toMap());
      } catch (_) {
        // Coluna crest_url ainda não existe: salva sem brasão por ora.
        final legacy = team.toMap()..remove('crest_url');
        await _db.from('teams').upsert(legacy);
        if (team.crestUrl.isNotEmpty) {
          await refresh();
          return 'Time salvo, mas o brasão precisa da atualização do '
              'banco (SQL novo) para gravar.';
        }
      }
      if (team.managerName.isNotEmpty || team.managerPhone.isNotEmpty) {
        try {
          await _db.from('team_contacts').upsert({
            'team_id': team.id,
            'manager_name': team.managerName,
            'manager_phone': team.managerPhone,
          });
        } catch (_) {
          await refresh();
          return 'Time salvo, mas responsável/telefone precisam da '
              'atualização do banco (SQL novo) para gravar.';
        }
      }
      await refresh();
      return null;
    } catch (e) {
      debugPrint('saveTeam: $e');
      return 'Não foi possível salvar o time.';
    }
  }

  /// Dirigente cadastra a própria equipe e inscreve num campeonato.
  /// Entra como pendente até o organizador aprovar.
  Future<String?> createTeamByManager({
    required String championshipId,
    required String name,
    required String city,
    String crestUrl = '',
    String managerName = '',
    String managerPhone = '',
  }) async {
    if (_user == null || _user!.role != UserRole.dirigente) {
      return 'Entre com login de dirigente para cadastrar sua equipe.';
    }
    final team = Team(
      id: newId(),
      championshipId: championshipId,
      name: name,
      city: city,
      managerId: _user!.id,
      approved: false,
      crestUrl: crestUrl,
      managerName: managerName,
      managerPhone: managerPhone,
    );
    final error = await saveTeam(team);
    if (error != null) return error;
    _user = _user!.copyWith(teamId: team.id);
    if (!isDemo) {
      try {
        await _db
            .from('profiles')
            .update({'team_id': team.id}).eq('id', _user!.id);
      } catch (e) {
        debugPrint('createTeamByManager profile: $e');
      }
    }
    notifyListeners();
    return null;
  }

  /// Organizador aprova a inscrição feita pelo dirigente.
  Future<String?> approveTeam(String teamId) async {
    final team = teamById(teamId);
    if (team == null) return 'Time não encontrado.';
    return saveTeam(team.copyWith(approved: true));
  }

  /// Organizador recusa a inscrição: apaga equipe e atletas dela.
  Future<String?> rejectTeam(String teamId) async {
    final team = teamById(teamId);
    if (team == null) return 'Time não encontrado.';
    final champ = championshipById(team.championshipId);
    if (champ == null || !canManageChampionship(champ)) {
      return 'Só o organizador do campeonato pode recusar a inscrição.';
    }
    if (isDemo) {
      _teams = _teams.where((t) => t.id != teamId).toList();
      _athletes = _athletes.where((a) => a.teamId != teamId).toList();
      notifyListeners();
      return null;
    }
    try {
      await _db.from('teams').delete().eq('id', teamId);
      await refresh();
      return null;
    } catch (e) {
      debugPrint('rejectTeam: $e');
      return 'Não foi possível recusar a inscrição.';
    }
  }

  Future<String?> saveAthlete(Athlete athlete) async {
    final team = teamById(athlete.teamId);
    if (team == null || !canManageTeam(team)) {
      return 'Você só pode cadastrar atletas da sua equipe '
          '(ou dos times do seu campeonato, se for o organizador).';
    }
    if (isDemo) {
      final index = _athletes.indexWhere((a) => a.id == athlete.id);
      if (index >= 0) {
        _athletes[index] = athlete;
      } else {
        _athletes = [..._athletes, athlete];
      }
      notifyListeners();
      return null;
    }
    try {
      try {
        await _db.from('athletes').upsert(athlete.toMap());
      } catch (_) {
        final legacy = athlete.toMap()..remove('photo_url');
        await _db.from('athletes').upsert(legacy);
        if (athlete.photoUrl.isNotEmpty) {
          await refresh();
          return 'Atleta salvo, mas a foto precisa da atualização do '
              'banco (SQL novo) para gravar.';
        }
      }
      await refresh();
      return null;
    } catch (e) {
      debugPrint('saveAthlete: $e');
      return 'Não foi possível salvar o atleta.';
    }
  }

  Future<String?> deleteAthlete(String athleteId) async {
    final athlete = _athletes.where((a) => a.id == athleteId).firstOrNull;
    final team = athlete == null ? null : teamById(athlete.teamId);
    if (team == null || !canManageTeam(team)) {
      return 'Você só pode remover atletas da sua equipe.';
    }
    if (isDemo) {
      _athletes = _athletes.where((a) => a.id != athleteId).toList();
      notifyListeners();
      return null;
    }
    try {
      await _db.from('athletes').delete().eq('id', athleteId);
      await refresh();
      return null;
    } catch (e) {
      debugPrint('deleteAthlete: $e');
      return 'Não foi possível remover o atleta.';
    }
  }

  Future<String?> saveMatch(MatchGame match) async {
    if (match.isKnockout &&
        match.isFinished &&
        match.homeGoals == match.awayGoals &&
        match.winnerTeamId == null) {
      return 'Mata-mata empatado precisa do placar dos pênaltis '
          'para definir quem avança.';
    }
    final index = _matches.indexWhere((m) => m.id == match.id);
    final updated =
        index >= 0 ? ([..._matches]..[index] = match) : [..._matches, match];
    // Lançou resultado do mata-mata: vencedor já cai na fase seguinte.
    final advanced = applyKnockoutAdvancement(updated);
    final changed = [
      match,
      for (final m in advanced)
        if (m.id != match.id &&
            !_matches.any((old) =>
                old.id == m.id &&
                old.homeTeamId == m.homeTeamId &&
                old.awayTeamId == m.awayTeamId &&
                old.homeGoals == m.homeGoals &&
                old.awayGoals == m.awayGoals &&
                old.status == m.status))
          m,
    ];
    if (isDemo) {
      _matches = advanced;
      notifyListeners();
      return null;
    }
    try {
      await _db.from('matches').upsert([
        for (final m in changed) m.toMap(),
      ]);
      await refresh();
      return null;
    } catch (e) {
      debugPrint('saveMatch: $e');
      return 'Não foi possível salvar o jogo.';
    }
  }

  Future<String?> _persistTeams(List<Team> teams) async {
    if (isDemo) {
      for (final t in teams) {
        final i = _teams.indexWhere((old) => old.id == t.id);
        if (i >= 0) _teams[i] = t;
      }
      notifyListeners();
      return null;
    }
    try {
      await _db.from('teams').upsert([for (final t in teams) t.toMap()]);
      await refresh();
      return null;
    } catch (e) {
      debugPrint('_persistTeams: $e');
      return 'Não foi possível salvar os times.';
    }
  }

  Future<String?> _replaceMatches(
    String championshipId,
    bool Function(MatchGame) remove,
    List<MatchGame> generated,
  ) async {
    if (isDemo) {
      _matches = [
        ..._matches
            .where((m) => m.championshipId != championshipId || !remove(m)),
        ...generated,
      ];
      notifyListeners();
      return null;
    }
    try {
      final oldIds = _matches
          .where((m) => m.championshipId == championshipId && remove(m))
          .map((m) => m.id)
          .toList();
      if (oldIds.isNotEmpty) {
        await _db.from('matches').delete().inFilter('id', oldIds);
      }
      if (generated.isNotEmpty) {
        await _db.from('matches').insert([
          for (final m in generated) m.toMap(),
        ]);
      }
      await refresh();
      return null;
    } catch (e) {
      debugPrint('_replaceMatches: $e');
      return 'Não foi possível gerar os jogos.';
    }
  }

  /// Sorteia os grupos (aleatório e equilibrado) e grava o grupo de
  /// cada time. Refazer o sorteio apaga os jogos de grupos/mata-mata
  /// ainda não jogados; se já houver resultado, bloqueia.
  Future<String?> drawChampionshipGroups(String championshipId) async {
    final champ = championshipById(championshipId);
    if (champ == null) return 'Campeonato não encontrado.';
    final teams = teamsOf(championshipId);
    final groupCount = champ.effectiveGroupCount(teams.length);
    final error = validateGroupConfig(
      teamCount: teams.length,
      groupCount: groupCount,
      qualifiersPerGroup: champ.qualifiersPerGroup,
    );
    if (error != null) return error;
    final existing = matchesOf(championshipId);
    if (existing.any((m) => m.isFinished || m.isBye)) {
      return 'Já existem resultados lançados neste campeonato. '
          'Para refazer o sorteio, seria preciso apagar os resultados.';
    }
    final groups = drawGroups(teams, groupCount, random: _random);
    final updatedTeams = <Team>[];
    for (var g = 0; g < groups.length; g++) {
      for (final t in groups[g]) {
        updatedTeams.add(t.copyWith(groupName: groupNameForIndex(g)));
      }
    }
    final teamError = await _persistTeams(updatedTeams);
    if (teamError != null) return teamError;
    return _replaceMatches(
      championshipId,
      (m) => m.phase == MatchPhase.grupos || m.isKnockout,
      const [],
    );
  }

  /// Troca um time de grupo manualmente (ajuste fino depois do sorteio).
  Future<String?> setTeamGroup(String teamId, String? groupName) async {
    final team = teamById(teamId);
    if (team == null) return 'Time não encontrado.';
    if (matchesOf(team.championshipId).any((m) => m.isFinished)) {
      return 'Já existem resultados lançados; não dá para trocar de grupo.';
    }
    return _persistTeams([team.copyWith(groupName: groupName)]);
  }

  /// Gera os jogos conforme o formato do campeonato:
  /// pontos corridos (todos contra todos), grupos (dentro de cada
  /// grupo) ou mata-mata direto (chaveamento com os times cadastrados).
  Future<String?> generateFixtures(String championshipId) async {
    final champ = championshipById(championshipId);
    if (champ == null) return 'Campeonato não encontrado.';
    final teams = teamsOf(championshipId);
    if (teams.length < 2) {
      return 'Cadastre pelo menos 2 times para gerar os jogos.';
    }

    switch (champ.format) {
      case ChampionshipFormat.pontosCorridos:
        final generated = generateRoundRobin(
          championshipId: championshipId,
          teams: teams,
          newId: newId,
          doubleRound: champ.doubleRound,
        );
        return _replaceMatches(
          championshipId,
          (m) => m.phase == MatchPhase.liga && !m.isFinished,
          generated,
        );
      case ChampionshipFormat.mataMata:
        if (matchesOf(championshipId).any((m) => m.isFinished && !m.isBye)) {
          return 'Já existem resultados do mata-mata lançados.';
        }
        final generated = generateKnockoutBracket(
          championshipId: championshipId,
          qualifiedByGroup: [teams],
          newId: newId,
        );
        return _replaceMatches(
          championshipId,
          (m) => m.isKnockout,
          generated,
        );
      case ChampionshipFormat.grupos:
        final groupCount = champ.effectiveGroupCount(teams.length);
        final error = validateGroupConfig(
          teamCount: teams.length,
          groupCount: groupCount,
          qualifiersPerGroup: champ.qualifiersPerGroup,
        );
        if (error != null) return error;
        if (teams.any((t) => t.groupName == null)) {
          return 'Primeiro toque em "Sortear grupos" na aba Times, '
              'depois gere os jogos.';
        }
        if (matchesOf(championshipId)
            .any((m) => m.phase == MatchPhase.grupos && m.isFinished)) {
          return 'Já existem resultados da fase de grupos lançados.';
        }
        final groups = <List<Team>>[
          for (var g = 0; g < groupCount; g++)
            teams.where((t) => t.groupName == groupNameForIndex(g)).toList(),
        ];
        if (groups.any((g) => g.length < 2)) {
          return 'Algum grupo ficou com menos de 2 times. '
              'Refaça o sorteio ou ajuste os grupos na aba Times.';
        }
        final generated = generateGroupFixtures(
          championshipId: championshipId,
          groups: groups,
          newId: newId,
          doubleRound: champ.doubleRound,
        );
        return _replaceMatches(
          championshipId,
          (m) =>
              (m.phase == MatchPhase.grupos && !m.isFinished) || m.isKnockout,
          generated,
        );
    }
  }

  /// Depois da fase de grupos, monta o mata-mata cruzando os
  /// classificados (1º de um grupo x 2º de outro, etc.).
  Future<String?> generateKnockout(String championshipId) async {
    final champ = championshipById(championshipId);
    if (champ == null) return 'Campeonato não encontrado.';
    if (champ.format != ChampionshipFormat.grupos) {
      return 'Este campeonato não é no formato grupos + mata-mata.';
    }
    final teams = teamsOf(championshipId);
    final matches = matchesOf(championshipId);
    final groupMatches =
        matches.where((m) => m.phase == MatchPhase.grupos).toList();
    if (groupMatches.isEmpty) {
      return 'Gere e jogue a fase de grupos antes do mata-mata.';
    }
    if (groupMatches.any((m) => !m.isFinished)) {
      return 'Ainda faltam jogos da fase de grupos. '
          'Lance todos os resultados e depois gere o mata-mata.';
    }
    if (matches.any((m) => m.isKnockout && m.isFinished && !m.isBye)) {
      return 'O mata-mata já começou; não dá para gerar de novo.';
    }
    final standings = computeGroupStandings(teams, matches);
    final qualified = <List<Team>>[
      for (final rows in standings.values)
        rows.take(champ.qualifiersPerGroup).map((r) => r.team).toList(),
    ];
    if (qualified.any((g) => g.length < champ.qualifiersPerGroup)) {
      return 'Algum grupo não tem classificados suficientes. '
          'Confira os grupos e os resultados.';
    }
    final generated = generateKnockoutBracket(
      championshipId: championshipId,
      qualifiedByGroup: qualified,
      newId: newId,
    );
    return _replaceMatches(championshipId, (m) => m.isKnockout, generated);
  }

  /// Súmula pós-jogo: grava gols e cartões e atualiza o placar do
  /// jogo automaticamente (tabela/artilharia leem daqui).
  Future<String?> saveMatchEvents({
    required MatchGame match,
    required List<MatchEvent> events,
    int? homePenalties,
    int? awayPenalties,
  }) async {
    final champ = championshipById(match.championshipId);
    if (champ == null || !canManageChampionship(champ)) {
      return 'Só o organizador preenche a súmula do jogo.';
    }
    final score = scoreFromEvents(match, events);
    if (match.isKnockout &&
        score.home == score.away &&
        (homePenalties == null ||
            awayPenalties == null ||
            homePenalties == awayPenalties)) {
      return 'Mata-mata empatado: informe os pênaltis na súmula.';
    }
    final updatedMatch = match.copyWith(
      homeGoals: score.home,
      awayGoals: score.away,
      homePenalties:
          match.isKnockout && score.home == score.away ? homePenalties : null,
      awayPenalties:
          match.isKnockout && score.home == score.away ? awayPenalties : null,
      status: MatchStatus.finalizado,
    );
    if (isDemo) {
      _events = [
        ..._events.where((e) => e.matchId != match.id),
        ...events,
      ];
      final index = _matches.indexWhere((m) => m.id == match.id);
      if (index >= 0) _matches[index] = updatedMatch;
      _matches = applyKnockoutAdvancement(_matches);
      notifyListeners();
      return null;
    }
    try {
      await _db.from('match_events').delete().eq('match_id', match.id);
      if (events.isNotEmpty) {
        await _db.from('match_events').insert([
          for (final e in events) e.toMap(),
        ]);
      }
      await refresh();
      final error = await saveMatch(updatedMatch);
      return error;
    } catch (e) {
      debugPrint('saveMatchEvents: $e');
      return 'Não foi possível salvar a súmula.';
    }
  }
}
