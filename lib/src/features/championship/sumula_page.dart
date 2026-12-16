import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import 'sumula_pdf.dart';

/// Súmula do jogo: imprimir PDF preenchido e, depois do jogo,
/// registrar gols e cartões. O placar sai dos gols registrados.
class SumulaPage extends StatefulWidget {
  const SumulaPage({super.key, required this.matchId});

  final String matchId;

  @override
  State<SumulaPage> createState() => _SumulaPageState();
}

class _SumulaPageState extends State<SumulaPage> {
  List<MatchEvent>? _events;
  final _homePenalties = TextEditingController();
  final _awayPenalties = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _homePenalties.dispose();
    _awayPenalties.dispose();
    super.dispose();
  }

  Future<void> _printPdf(BuildContext context, MatchGame match) async {
    final app = AppScope.of(context);
    final champ = app.championshipById(match.championshipId);
    if (champ == null) return;
    final data = buildSumulaData(
      championship: champ,
      match: match,
      homeTeam: app.teamById(match.homeTeamId),
      awayTeam: app.teamById(match.awayTeamId),
      homeAthletes:
          match.homeTeamId == null ? [] : app.athletesOf(match.homeTeamId!),
      awayAthletes:
          match.awayTeamId == null ? [] : app.athletesOf(match.awayTeamId!),
      // Lances já lançados (inclusive os ainda não salvos nesta tela)
      // entram no PDF: gol/assistência/cartão ao lado do nome.
      events: _events ?? app.eventsOfMatch(match.id),
    );
    await Printing.layoutPdf(
      name: 'sumula-${data.homeTeamName}-x-${data.awayTeamName}.pdf',
      onLayout: (_) => buildSumulaPdf(data),
    );
  }

  Future<void> _addEvent(BuildContext context, MatchGame match) async {
    final app = AppScope.of(context);
    final home = app.teamById(match.homeTeamId);
    final away = app.teamById(match.awayTeamId);
    if (home == null || away == null) {
      showMessage(context, 'Confronto ainda a definir.');
      return;
    }
    var teamId = home.id;
    var type = MatchEventType.gol;
    Athlete? athlete;
    final manualName = TextEditingController();
    final minute = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final athletes = app.athletesOf(teamId);
          return AlertDialog(
            title: const Text('Registrar lance'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in MatchEventType.values)
                        ChoiceChip(
                          label: Text(t.label),
                          selected: type == t,
                          onSelected: (_) => setDialogState(() => type = t),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: teamId,
                    decoration: const InputDecoration(labelText: 'Equipe'),
                    items: [
                      DropdownMenuItem(value: home.id, child: Text(home.name)),
                      DropdownMenuItem(value: away.id, child: Text(away.name)),
                    ],
                    onChanged: (v) => setDialogState(() {
                      teamId = v!;
                      athlete = null;
                    }),
                  ),
                  const SizedBox(height: 14),
                  if (athletes.isNotEmpty)
                    DropdownButtonFormField<Athlete?>(
                      initialValue: athlete,
                      decoration: const InputDecoration(labelText: 'Atleta'),
                      items: [
                        const DropdownMenuItem(
                            value: null, child: Text('Não identificado')),
                        for (final a in athletes)
                          DropdownMenuItem(
                            value: a,
                            child: Text(
                                '${a.number != null ? '${a.number} • ' : ''}${a.name}'),
                          ),
                      ],
                      onChanged: (v) => setDialogState(() => athlete = v),
                    )
                  else
                    TextField(
                      controller: manualName,
                      decoration:
                          const InputDecoration(labelText: 'Nome do atleta'),
                    ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: minute,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                        labelText: 'Minuto (opcional)', hintText: 'Ex.: 23'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancelar')),
              FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Adicionar')),
            ],
          );
        },
      ),
    );
    if (ok != true) return;
    final event = MatchEvent(
      id: app.newId(),
      matchId: match.id,
      championshipId: match.championshipId,
      teamId: teamId,
      type: type,
      athleteId: athlete?.id,
      athleteName: athlete?.name ?? manualName.text.trim(),
      minute: int.tryParse(minute.text.trim()),
    );
    setState(() => _events = [...?_events, event]);
  }

  Future<void> _save(BuildContext context, MatchGame match) async {
    final app = AppScope.of(context);
    setState(() => _busy = true);
    final error = await app.saveMatchEvents(
      match: match,
      events: _events ?? const [],
      homePenalties: int.tryParse(_homePenalties.text.trim()),
      awayPenalties: int.tryParse(_awayPenalties.text.trim()),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showMessage(context, error);
    } else {
      showMessage(context, 'Súmula salva! Placar e tabela atualizados.');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final match = app.matches.where((m) => m.id == widget.matchId).firstOrNull;
    if (match == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Súmula')),
        body: const EmptyState(
          icon: Icons.description_outlined,
          title: 'Jogo não encontrado',
          message: 'Este jogo não está mais disponível.',
        ),
      );
    }
    _events ??= app.eventsOfMatch(match.id);
    if (_homePenalties.text.isEmpty && match.homePenalties != null) {
      _homePenalties.text = '${match.homePenalties}';
      _awayPenalties.text = '${match.awayPenalties}';
    }
    final champ = app.championshipById(match.championshipId);
    final canEdit = champ != null && app.canManageChampionship(champ);
    final homeName = app.teamById(match.homeTeamId)?.name ?? 'A definir';
    final awayName = app.teamById(match.awayTeamId)?.name ?? 'A definir';
    final score = scoreFromEvents(match, _events!);
    final drawnKnockout = match.isKnockout && score.home == score.away;

    IconData iconFor(MatchEventType type) => switch (type) {
          MatchEventType.gol => Icons.sports_soccer,
          MatchEventType.assistencia => Icons.handshake_outlined,
          MatchEventType.cartaoAmarelo => Icons.square,
          MatchEventType.cartaoVermelho => Icons.square,
        };
    Color colorFor(MatchEventType type) => switch (type) {
          MatchEventType.gol => AppColors.success,
          MatchEventType.assistencia => AppColors.primary,
          MatchEventType.cartaoAmarelo => Colors.amber,
          MatchEventType.cartaoVermelho => AppColors.danger,
        };

    return Scaffold(
      appBar: AppBar(title: const Text('Súmula do jogo')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (app.isDemo) ...[const DemoBanner(), const SizedBox(height: 14)],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    '${champ?.name ?? ''} • ${champ?.modality.label ?? ''}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.mutedText),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$homeName  ${score.home} x ${score.away}  $awayName',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${formatDateTime(match.date)}'
                    '${match.venue.isEmpty ? '' : ' • ${match.venue}'}',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.mutedText),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () => _printPdf(context, match),
                    icon: const Icon(Icons.print_outlined),
                    label: const Text('Imprimir súmula em PDF'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text('Gols, assistências e cartões',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              ),
              if (canEdit)
                FilledButton.tonalIcon(
                  onPressed: () => _addEvent(context, match),
                  icon: const Icon(Icons.add),
                  label: const Text('Lance'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (_events!.isEmpty)
            const Text(
              'Nenhum lance registrado ainda. Depois do jogo, o '
              'organizador registra os gols e cartões aqui e o placar '
              'é atualizado automaticamente.',
              style: TextStyle(color: AppColors.mutedText),
            )
          else
            for (final e in _events!)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(iconFor(e.type), color: colorFor(e.type)),
                  title: Text(
                    '${e.type.label} • '
                    '${e.athleteName.isEmpty ? 'Não identificado' : e.athleteName}',
                  ),
                  subtitle: Text(
                    '${app.teamById(e.teamId)?.name ?? ''}'
                    '${e.minute != null ? ' • ${e.minute}\'' : ''}',
                  ),
                  trailing: canEdit
                      ? IconButton(
                          tooltip: 'Remover lance',
                          icon: const Icon(Icons.delete_outline,
                              color: AppColors.danger),
                          onPressed: () => setState(() => _events =
                              _events!.where((x) => x.id != e.id).toList()),
                        )
                      : null,
                ),
              ),
          if (canEdit && drawnKnockout) ...[
            const SizedBox(height: 14),
            const Text('Empate no mata-mata: placar dos pênaltis',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _homePenalties,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration:
                        InputDecoration(labelText: 'Pênaltis $homeName'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _awayPenalties,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration:
                        InputDecoration(labelText: 'Pênaltis $awayName'),
                  ),
                ),
              ],
            ),
          ],
          if (canEdit) ...[
            const SizedBox(height: 22),
            FilledButton(
              onPressed: _busy ? null : () => _save(context, match),
              child: Text(_busy ? 'Salvando...' : 'Salvar súmula e placar'),
            ),
          ],
        ],
      ),
    );
  }
}
