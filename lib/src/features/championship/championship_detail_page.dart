import 'package:flutter/material.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/image_pick.dart';
import '../team/team_page.dart';
import 'championship_form_page.dart';
import 'match_form_page.dart';
import 'sumula_page.dart';

/// Página do campeonato: tabela(s), mata-mata, jogos e times.
/// Torcedor vê sem login; organizador gerencia tudo aqui.
class ChampionshipDetailPage extends StatelessWidget {
  const ChampionshipDetailPage({super.key, required this.championshipId});

  final String championshipId;

  Future<void> _addTeam(BuildContext context) async {
    final app = AppScope.of(context);
    final name = TextEditingController();
    final city = TextEditingController();
    final managerName = TextEditingController();
    final managerPhone = TextEditingController();
    var crest = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
        title: const Text('Cadastrar time'),
        content: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ImagePickField(
              label: 'Brasão / logo da equipe',
              image: crest,
              onChanged: (v) => setDialogState(() => crest = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nome do time'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: city,
              decoration: const InputDecoration(
                  labelText: 'Cidade', hintText: 'Ex.: Itaíba/PE'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: managerName,
              decoration: const InputDecoration(
                  labelText: 'Nome do organizador/responsável do time'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: managerPhone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Telefone/WhatsApp do responsável',
                helperText: 'Só o organizador do campeonato vê.',
              ),
            ),
          ],
        )),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Cadastrar')),
        ],
        ),
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    final error = await app.saveTeam(Team(
      id: app.newId(),
      championshipId: championshipId,
      name: name.text.trim(),
      city: city.text.trim(),
      crestUrl: crest,
      managerName: managerName.text.trim(),
      managerPhone: managerPhone.text.trim(),
    ));
    if (context.mounted) {
      showMessage(context, error ?? 'Time cadastrado!');
    }
  }

  Future<bool> _confirm(
    BuildContext context,
    String title,
    String message,
    String action,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(action)),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _drawGroups(BuildContext context, Championship champ) async {
    final app = AppScope.of(context);
    final teams = app.teamsOf(champ.id);
    final groupCount = champ.effectiveGroupCount(teams.length);
    final alreadyDrawn = teams.any((t) => t.groupName != null);
    final ok = await _confirm(
      context,
      alreadyDrawn ? 'Refazer sorteio' : 'Sortear grupos',
      'Sortear os ${teams.length} times em $groupCount grupos, '
          'de forma aleatória e equilibrada?\n\n'
          '${alreadyDrawn ? 'Os jogos de grupos e mata-mata ainda não jogados serão apagados. ' : ''}'
          'Depois do sorteio você ainda pode trocar um time de grupo '
          'manualmente antes de gerar os jogos.',
      'Sortear',
    );
    if (!ok) return;
    final error = await app.drawChampionshipGroups(champ.id);
    if (context.mounted) {
      showMessage(context, error ?? 'Grupos sorteados! Confira na aba Times.');
    }
  }

  Future<void> _generateFixtures(
      BuildContext context, Championship champ) async {
    final app = AppScope.of(context);
    final (title, message) = switch (champ.format) {
      ChampionshipFormat.pontosCorridos => (
          'Gerar jogos',
          'Gerar todos contra todos'
              '${champ.doubleRound ? ', ida e volta' : ', turno único'}?\n\n'
              'Jogos já finalizados são mantidos; os agendados gerados '
              'antes serão substituídos.'
        ),
      ChampionshipFormat.grupos => (
          'Gerar jogos dos grupos',
          'Gerar todos contra todos dentro de cada grupo'
              '${champ.doubleRound ? ', ida e volta' : ', só ida'}?'
        ),
      ChampionshipFormat.mataMata => (
          'Gerar chaveamento',
          'Montar o mata-mata com os times cadastrados, '
              'na ordem de cadastro?'
        ),
    };
    if (!await _confirm(context, title, message, 'Gerar')) return;
    final error = await app.generateFixtures(champ.id);
    if (context.mounted) {
      showMessage(context, error ?? 'Pronto! Confira na aba Jogos.');
    }
  }

  Future<void> _generateKnockout(BuildContext context) async {
    final app = AppScope.of(context);
    final ok = await _confirm(
      context,
      'Gerar mata-mata',
      'Montar o chaveamento com os classificados de cada grupo, '
          'cruzando 1º de um grupo com 2º de outro?',
      'Gerar',
    );
    if (!ok) return;
    final error = await app.generateKnockout(championshipId);
    if (context.mounted) {
      showMessage(
          context, error ?? 'Mata-mata gerado! Confira na aba Mata-mata.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final champ = app.championshipById(championshipId);
    if (champ == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Campeonato')),
        body: const EmptyState(
          icon: Icons.emoji_events_outlined,
          title: 'Campeonato não encontrado',
          message: 'Este campeonato não está mais disponível.',
        ),
      );
    }
    final canManage = app.canManageChampionship(champ);
    final teams = app.teamsOf(champ.id);
    final matches = app.matchesOf(champ.id);
    final isGroups = champ.format == ChampionshipFormat.grupos;
    final isKnockoutOnly = champ.format == ChampionshipFormat.mataMata;

    final tabs = <Tab>[
      Tab(
        icon: const Icon(Icons.leaderboard_outlined),
        text: isGroups
            ? 'Grupos'
            : isKnockoutOnly
                ? 'Chaveamento'
                : 'Tabela',
      ),
      if (isGroups)
        const Tab(icon: Icon(Icons.emoji_events_outlined), text: 'Mata-mata'),
      const Tab(icon: Icon(Icons.sports_soccer_outlined), text: 'Jogos'),
      const Tab(icon: Icon(Icons.shield_outlined), text: 'Times'),
    ];

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Row(children: [
            CrestImage(image: champ.logoUrl, size: 32, name: champ.name),
            const SizedBox(width: 10),
            Expanded(
                child: Text(champ.name, overflow: TextOverflow.ellipsis)),
          ]),
          actions: [
            if (canManage)
              IconButton(
                tooltip: 'Editar campeonato',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChampionshipFormPage(championship: champ),
                  ),
                ),
              ),
          ],
          bottom: TabBar(isScrollable: tabs.length > 3, tabs: tabs),
        ),
        body: Column(
          children: [
            if (app.isDemo) const DemoBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${champ.modality.label} • ${champ.category} • '
                      '${champ.city} • ${champ.format.label}'
                      '${champ.doubleRound && !isKnockoutOnly ? ' • ida e volta' : ''}',
                      style: const TextStyle(color: AppColors.mutedText),
                    ),
                  ),
                  StatusChip(status: champ.status),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  if (isGroups)
                    _GroupStandingsTab(
                      champ: champ,
                      teams: teams,
                      matches: matches,
                      canManage: canManage,
                      onGenerateKnockout: () => _generateKnockout(context),
                    )
                  else if (isKnockoutOnly)
                    _BracketTab(
                      championshipId: champ.id,
                      matches: matches,
                      canManage: canManage,
                    )
                  else
                    _StandingsTab(champ: champ, teams: teams, matches: matches),
                  if (isGroups)
                    _BracketTab(
                      championshipId: champ.id,
                      matches: matches,
                      canManage: canManage,
                    ),
                  _MatchesTab(
                    champ: champ,
                    matches: matches,
                    canManage: canManage,
                    onGenerate: () => _generateFixtures(context, champ),
                    onGenerateKnockout: () => _generateKnockout(context),
                  ),
                  _TeamsTab(
                    champ: champ,
                    teams: teams,
                    canManage: canManage,
                    onAdd: () => _addTeam(context),
                    onDraw: () => _drawGroups(context, champ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tabela única (pontos corridos).
class _StandingsTab extends StatelessWidget {
  const _StandingsTab(
      {required this.champ, required this.teams, required this.matches});

  final Championship champ;
  final List<Team> teams;
  final List<MatchGame> matches;

  @override
  Widget build(BuildContext context) {
    if (teams.isEmpty) {
      return const EmptyState(
        icon: Icons.leaderboard_outlined,
        title: 'Tabela vazia',
        message: 'Cadastre os times para a classificação aparecer aqui.',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _StandingsCard(rows: computeStandings(teams, matches)),
        const SizedBox(height: 10),
        const _StandingsLegend(),
        _ScorersAndCards(champ: champ, matches: matches),
      ],
    );
  }
}

class _StandingsLegend extends StatelessWidget {
  const _StandingsLegend();

  @override
  Widget build(BuildContext context) => const Text(
        'P pontos • J jogos • V vitórias • E empates • D derrotas • '
        'SG saldo de gols. Desempate: vitórias, saldo e gols marcados.',
        style: TextStyle(fontSize: 12, color: AppColors.mutedText),
      );
}

class _StandingsCard extends StatelessWidget {
  const _StandingsCard({required this.rows, this.qualifiedCount = 0});

  final List<StandingRow> rows;

  /// Quantos primeiros estão na zona de classificação (verde).
  final int qualifiedCount;

  @override
  Widget build(BuildContext context) {
    const headerStyle = TextStyle(
        fontSize: 12, color: AppColors.mutedText, fontWeight: FontWeight.w700);

    Widget cell(String text, {bool bold = false, Color? color}) => SizedBox(
          width: 34,
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
              color: color,
            ),
          ),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  const SizedBox(
                      width: 30, child: Text('#', style: headerStyle)),
                  const Expanded(child: Text('Time', style: headerStyle)),
                  cell('P', bold: true),
                  cell('J'),
                  cell('V'),
                  cell('E'),
                  cell('D'),
                  cell('SG'),
                ],
              ),
            ),
            const Divider(height: 1),
            for (var i = 0; i < rows.length; i++) ...[
              InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TeamPage(teamId: rows[i].team.id),
                  ),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 30,
                        child: Text('${i + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: i < qualifiedCount
                                  ? AppColors.success
                                  : AppColors.mutedText,
                            )),
                      ),
                      CrestImage(
                          image: rows[i].team.crestUrl,
                          size: 28,
                          name: rows[i].team.name),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(rows[i].team.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      cell('${rows[i].points}',
                          bold: true, color: AppColors.primary),
                      cell('${rows[i].played}'),
                      cell('${rows[i].wins}'),
                      cell('${rows[i].draws}'),
                      cell('${rows[i].losses}'),
                      cell('${rows[i].goalDifference}'),
                    ],
                  ),
                ),
              ),
              if (i < rows.length - 1)
                Divider(
                  height: 1,
                  thickness: i + 1 == qualifiedCount ? 2 : 1,
                  color: i + 1 == qualifiedCount
                      ? AppColors.success.withValues(alpha: 0.6)
                      : null,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tabelas separadas por grupo + botão de gerar o mata-mata.
class _GroupStandingsTab extends StatelessWidget {
  const _GroupStandingsTab({
    required this.champ,
    required this.teams,
    required this.matches,
    required this.canManage,
    required this.onGenerateKnockout,
  });

  final Championship champ;
  final List<Team> teams;
  final List<MatchGame> matches;
  final bool canManage;
  final VoidCallback onGenerateKnockout;

  @override
  Widget build(BuildContext context) {
    final standings = computeGroupStandings(teams, matches);
    if (standings.isEmpty) {
      return const EmptyState(
        icon: Icons.groups_outlined,
        title: 'Grupos ainda não sorteados',
        message: 'Quando o organizador sortear os grupos, '
            'as tabelas de cada grupo aparecem aqui.',
      );
    }
    final groupMatches =
        matches.where((m) => m.phase == MatchPhase.grupos).toList();
    final groupsDone =
        groupMatches.isNotEmpty && groupMatches.every((m) => m.isFinished);
    final knockoutStarted = matches.any((m) => m.isKnockout);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final entry in standings.entries) ...[
          Text('Grupo ${entry.key}',
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          _StandingsCard(
            rows: entry.value,
            qualifiedCount: champ.qualifiersPerGroup,
          ),
          const SizedBox(height: 18),
        ],
        Text(
          'Os ${champ.qualifiersPerGroup} primeiros de cada grupo '
          '(em verde) avançam para o mata-mata.',
          style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
        ),
        const SizedBox(height: 6),
        const _StandingsLegend(),
        _ScorersAndCards(champ: champ, matches: matches),
        if (canManage && !knockoutStarted) ...[
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: groupsDone ? onGenerateKnockout : null,
            icon: const Icon(Icons.emoji_events_outlined),
            label: const Text('Gerar mata-mata'),
          ),
          if (!groupsDone) ...[
            const SizedBox(height: 8),
            const Text(
              'O botão libera quando todos os jogos dos grupos '
              'tiverem resultado lançado.',
              style: TextStyle(fontSize: 12, color: AppColors.mutedText),
            ),
          ],
        ],
      ],
    );
  }
}

/// Chaveamento do mata-mata, fase por fase até a final.
class _BracketTab extends StatelessWidget {
  const _BracketTab({
    required this.championshipId,
    required this.matches,
    required this.canManage,
  });

  final String championshipId;
  final List<MatchGame> matches;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final knockout = matches.where((m) => m.isKnockout).toList();
    if (knockout.isEmpty) {
      return const EmptyState(
        icon: Icons.emoji_events_outlined,
        title: 'Mata-mata ainda não gerado',
        message: 'Quando a fase de grupos terminar, o chaveamento '
            'aparece aqui, do primeiro confronto até a final.',
      );
    }
    final champion = app.teamById(championTeamId(matches));
    final phases = <MatchPhase>[];
    for (final m in knockout) {
      if (!phases.contains(m.phase)) phases.add(m.phase);
    }
    phases.sort((a, b) => a.order.compareTo(b.order));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (champion != null) ...[
          Card(
            color: AppColors.primary.withValues(alpha: 0.16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events,
                      color: AppColors.primary, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text('Campeão: ${champion.name} 🏆',
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],
        for (final phase in phases) ...[
          Text(phase.label,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          for (final m in knockout.where((m) => m.phase == phase))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MatchTile(
                match: m,
                homeName: app.teamById(m.homeTeamId)?.name ?? 'A definir',
                awayName: app.teamById(m.awayTeamId)?.name ?? 'A definir',
                onTap: canManage && !m.isBye
                    ? () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MatchFormPage(
                              championshipId: championshipId,
                              match: m,
                            ),
                          ),
                        )
                    : null,
              ),
            ),
          const SizedBox(height: 10),
        ],
        _ScorersAndCards(
          champ: AppScope.of(context).championshipById(championshipId)!,
          matches: matches,
        ),
        if (canManage)
          const Text(
            'Toque em um confronto para lançar o resultado. '
            'Empate no mata-mata pede o placar dos pênaltis, '
            'e o vencedor avança sozinho para a fase seguinte.',
            style: TextStyle(fontSize: 12, color: AppColors.mutedText),
          ),
      ],
    );
  }
}

/// Artilharia e controle de cartões, a partir da súmula pós-jogo.
class _ScorersAndCards extends StatelessWidget {
  const _ScorersAndCards({required this.champ, required this.matches});

  final Championship champ;
  final List<MatchGame> matches;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final events = app.eventsOfChampionship(champ.id);
    final scorers = computeTopScorers(events).take(10).toList();
    final assists =
        computeLeaders(events, MatchEventType.assistencia).take(10).toList();
    final cards = computeCardControl(
      events,
      matches,
      yellowsForSuspension: champ.yellowsForSuspension,
      redSuspensionMatches: champ.redSuspensionMatches,
    );
    if (scorers.isEmpty && assists.isEmpty && cards.isEmpty) {
      return const SizedBox.shrink();
    }
    String teamName(String id) => app.teamById(id)?.name ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (scorers.isNotEmpty) ...[
          const SizedBox(height: 22),
          const Text('Artilharia',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < scorers.length; i++)
                  ListTile(
                    dense: true,
                    leading: Text('${i + 1}',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    title: Text(scorers[i].athleteName),
                    subtitle: Text(teamName(scorers[i].teamId)),
                    trailing: Text('${scorers[i].goals} gols',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary)),
                  ),
              ],
            ),
          ),
        ],
        if (assists.isNotEmpty) ...[
          const SizedBox(height: 22),
          const Text('Assistências',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < assists.length; i++)
                  ListTile(
                    dense: true,
                    leading: Text('${i + 1}',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    title: Text(assists[i].athleteName),
                    subtitle: Text(teamName(assists[i].teamId)),
                    trailing: Text('${assists[i].goals} assist.',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary)),
                  ),
              ],
            ),
          ),
        ],
        if (cards.isNotEmpty) ...[
          const SizedBox(height: 22),
          const Text('Cartões e suspensões',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final c in cards)
                  ListTile(
                    dense: true,
                    leading: Icon(
                      c.suspendedNextMatch
                          ? Icons.block_outlined
                          : Icons.square_outlined,
                      color: c.suspendedNextMatch
                          ? AppColors.danger
                          : Colors.amber,
                    ),
                    title: Text(c.athleteName),
                    subtitle: Text(
                      '${teamName(c.teamId)} • ${c.yellows} amarelo(s) • '
                      '${c.reds} vermelho(s)'
                      '${c.suspendedNextMatch ? '\nSuspenso no próximo jogo (confira o regulamento)' : ''}',
                    ),
                    isThreeLine: c.suspendedNextMatch,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Regra deste campeonato: ${champ.yellowsForSuspension} amarelos '
            'acumulados suspendem do próximo jogo; vermelho tira '
            '${champ.redSuspensionMatches} jogo(s).',
            style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
          ),
        ],
      ],
    );
  }
}

class _MatchesTab extends StatelessWidget {
  const _MatchesTab({
    required this.champ,
    required this.matches,
    required this.canManage,
    required this.onGenerate,
    required this.onGenerateKnockout,
  });

  final Championship champ;
  final List<MatchGame> matches;
  final bool canManage;
  final VoidCallback onGenerate;
  final VoidCallback onGenerateKnockout;

  String get _generateLabel => switch (champ.format) {
        ChampionshipFormat.pontosCorridos => 'Gerar jogos',
        ChampionshipFormat.grupos => 'Jogos dos grupos',
        ChampionshipFormat.mataMata => 'Gerar chaveamento',
      };

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final upcoming = matches.where((m) => !m.isFinished && !m.isBye).toList();
    final finished =
        matches.where((m) => m.isFinished).toList().reversed.toList();

    Widget section(String title, List<MatchGame> list) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Text('Nenhum jogo aqui ainda.',
                    style: TextStyle(color: AppColors.mutedText)),
              )
            else
              for (final m in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MatchTile(
                    match: m,
                    homeName: app.teamById(m.homeTeamId)?.name ?? 'A definir',
                    awayName: app.teamById(m.awayTeamId)?.name ?? 'A definir',
                    onTap: m.isBye
                        ? null
                        : () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => canManage
                                    ? MatchFormPage(
                                        championshipId: champ.id,
                                        match: m,
                                      )
                                    : SumulaPage(matchId: m.id),
                              ),
                            ),
                  ),
                ),
          ],
        );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (canManage) ...[
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onGenerate,
                  icon: const Icon(Icons.auto_awesome_outlined),
                  label: Text(_generateLabel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MatchFormPage(championshipId: champ.id),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Jogo manual'),
                ),
              ),
            ],
          ),
          if (champ.format == ChampionshipFormat.grupos) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onGenerateKnockout,
              icon: const Icon(Icons.emoji_events_outlined),
              label: const Text('Gerar mata-mata (após os grupos)'),
            ),
          ],
          const SizedBox(height: 8),
          const Text(
            'Toque em um jogo para editar, colocar o link da transmissão '
            'ou lançar o resultado.',
            style: TextStyle(fontSize: 12, color: AppColors.mutedText),
          ),
          const SizedBox(height: 18),
        ],
        section('Próximos jogos', upcoming),
        const SizedBox(height: 8),
        section('Resultados', finished),
      ],
    );
  }
}

class _TeamsTab extends StatelessWidget {
  const _TeamsTab({
    required this.champ,
    required this.teams,
    required this.canManage,
    required this.onAdd,
    required this.onDraw,
  });

  final Championship champ;
  final List<Team> teams;
  final bool canManage;
  final VoidCallback onAdd;
  final VoidCallback onDraw;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final isGroups = champ.format == ChampionshipFormat.grupos;
    final groupCount = champ.effectiveGroupCount(teams.length);
    final drawn = teams.any((t) => t.groupName != null);

    Future<void> moveTeam(Team team, String? group) async {
      final error = await app.setTeamGroup(team.id, group);
      if (context.mounted && error != null) showMessage(context, error);
    }

    Widget teamTile(Team t) => Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CrestImage(image: t.crestUrl, size: 40, name: t.name),
            title: Text(t.name,
                style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(
              '${t.city.isEmpty ? '' : '${t.city} • '}'
              '${app.athletesOf(t.id).length} atletas'
              '${isGroups && t.groupName != null ? ' • Grupo ${t.groupName}' : ''}',
            ),
            trailing: canManage && isGroups
                ? DropdownButton<String?>(
                    value: t.groupName,
                    hint: const Text('Grupo'),
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem(
                          value: null, child: Text('Sem grupo')),
                      for (var g = 0; g < groupCount; g++)
                        DropdownMenuItem(
                          value: groupNameForIndex(g),
                          child: Text('Grupo ${groupNameForIndex(g)}'),
                        ),
                    ],
                    onChanged: (v) => moveTeam(t, v),
                  )
                : const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => TeamPage(teamId: t.id)),
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (canManage) ...[
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Cadastrar time'),
          ),
          if (isGroups) ...[
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: teams.length >= 4 ? onDraw : null,
              icon: const Icon(Icons.shuffle_outlined),
              label:
                  Text(drawn ? 'Refazer sorteio dos grupos' : 'Sortear grupos'),
            ),
            const SizedBox(height: 8),
            Text(
              champ.groupSize != null
                  ? 'Sorteio aleatório: ${teams.length} times em grupos '
                      'de ${champ.groupSize} ($groupCount grupos). '
                      'Depois dá para trocar um time de grupo no seletor '
                      'ao lado do nome.'
                  : 'Sorteio aleatório e equilibrado em $groupCount grupos. '
                      'Depois dá para trocar um time de grupo no seletor '
                      'ao lado do nome.',
              style: const TextStyle(fontSize: 12, color: AppColors.mutedText),
            ),
          ],
          const SizedBox(height: 16),
        ],
        if (canManage && app.pendingTeamsOf(champ.id).isNotEmpty) ...[
          const Text('Inscrições aguardando aprovação',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final t in app.pendingTeamsOf(champ.id))
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.hourglass_top_outlined,
                    color: AppColors.primary),
                title: Text(t.name,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${t.city.isEmpty ? '' : '${t.city} • '}'
                    '${app.athletesOf(t.id).length} atletas cadastrados'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Aprovar inscrição',
                      icon: const Icon(Icons.check_circle_outline,
                          color: AppColors.success),
                      onPressed: () async {
                        final error = await app.approveTeam(t.id);
                        if (context.mounted) {
                          showMessage(context,
                              error ?? 'Inscrição de ${t.name} aprovada!');
                        }
                      },
                    ),
                    IconButton(
                      tooltip: 'Recusar inscrição',
                      icon: const Icon(Icons.cancel_outlined,
                          color: AppColors.danger),
                      onPressed: () async {
                        final error = await app.rejectTeam(t.id);
                        if (context.mounted) {
                          showMessage(context,
                              error ?? 'Inscrição de ${t.name} recusada.');
                        }
                      },
                    ),
                  ],
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => TeamPage(teamId: t.id)),
                ),
              ),
            ),
          const SizedBox(height: 14),
        ],
        if (teams.isEmpty)
          const EmptyState(
            icon: Icons.shield_outlined,
            title: 'Nenhum time cadastrado',
            message: 'Os times deste campeonato aparecem aqui.',
          )
        else if (isGroups && drawn) ...[
          for (var g = 0; g < groupCount; g++) ...[
            Text('Grupo ${groupNameForIndex(g)}',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final t
                in teams.where((t) => t.groupName == groupNameForIndex(g)))
              teamTile(t),
            const SizedBox(height: 12),
          ],
          if (teams.any((t) => t.groupName == null)) ...[
            const Text('Sem grupo',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final t in teams.where((t) => t.groupName == null))
              teamTile(t),
          ],
        ] else
          for (final t in teams) teamTile(t),
      ],
    );
  }
}
