import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models/models.dart';
import '../../core/widgets/common.dart';
import 'sumula_page.dart';

/// Criar jogo manual ou editar jogo/lançar resultado (organizador).
class MatchFormPage extends StatefulWidget {
  const MatchFormPage({
    super.key,
    required this.championshipId,
    this.match,
  });

  final String championshipId;

  /// Nulo = novo jogo manual.
  final MatchGame? match;

  @override
  State<MatchFormPage> createState() => _MatchFormPageState();
}

class _MatchFormPageState extends State<MatchFormPage> {
  final _form = GlobalKey<FormState>();
  String? _homeId;
  String? _awayId;
  late final TextEditingController _round;
  late final TextEditingController _venue;
  late final TextEditingController _homeGoals;
  late final TextEditingController _awayGoals;
  late final TextEditingController _homePenalties;
  late final TextEditingController _awayPenalties;
  late final TextEditingController _liveUrl;
  DateTime? _date;
  bool _finished = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final m = widget.match;
    _homeId = m?.homeTeamId;
    _awayId = m?.awayTeamId;
    _round = TextEditingController(text: '${m?.round ?? 1}');
    _venue = TextEditingController(text: m?.venue ?? '');
    _homeGoals = TextEditingController(text: m?.homeGoals?.toString() ?? '');
    _awayGoals = TextEditingController(text: m?.awayGoals?.toString() ?? '');
    _homePenalties =
        TextEditingController(text: m?.homePenalties?.toString() ?? '');
    _awayPenalties =
        TextEditingController(text: m?.awayPenalties?.toString() ?? '');
    _liveUrl = TextEditingController(text: m?.liveUrl ?? '');
    _date = m?.date;
    _finished = m?.isFinished ?? false;
  }

  @override
  void dispose() {
    _round.dispose();
    _venue.dispose();
    _homeGoals.dispose();
    _awayGoals.dispose();
    _homePenalties.dispose();
    _awayPenalties.dispose();
    _liveUrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date ?? now),
    );
    if (time == null) return;
    setState(() => _date =
        DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_homeId == null || _awayId == null) {
      showMessage(context, 'Escolha os dois times.');
      return;
    }
    if (_homeId == _awayId) {
      showMessage(context, 'Um time não joga contra ele mesmo.');
      return;
    }
    final homeGoals = int.tryParse(_homeGoals.text.trim());
    final awayGoals = int.tryParse(_awayGoals.text.trim());
    if (_finished && (homeGoals == null || awayGoals == null)) {
      showMessage(context, 'Informe o placar para finalizar o jogo.');
      return;
    }
    final isKnockout = widget.match?.isKnockout ?? false;
    final homePenalties = int.tryParse(_homePenalties.text.trim());
    final awayPenalties = int.tryParse(_awayPenalties.text.trim());
    final drawnKnockout =
        isKnockout && _finished && homeGoals != null && homeGoals == awayGoals;
    if (drawnKnockout &&
        (homePenalties == null ||
            awayPenalties == null ||
            homePenalties == awayPenalties)) {
      showMessage(
          context, 'Empate no mata-mata: informe os pênaltis, sem empate.');
      return;
    }
    final app = AppScope.of(context);
    final match = MatchGame(
      id: widget.match?.id ?? app.newId(),
      championshipId: widget.championshipId,
      homeTeamId: _homeId!,
      awayTeamId: _awayId!,
      round: int.tryParse(_round.text.trim()) ?? 1,
      date: _date,
      venue: _venue.text.trim(),
      homeGoals: _finished ? homeGoals : null,
      awayGoals: _finished ? awayGoals : null,
      status: _finished ? MatchStatus.finalizado : MatchStatus.agendado,
      liveUrl: _liveUrl.text.trim(),
      phase: widget.match?.phase ?? MatchPhase.liga,
      groupName: widget.match?.groupName,
      bracketPosition: widget.match?.bracketPosition,
      homePenalties: drawnKnockout ? homePenalties : null,
      awayPenalties: drawnKnockout ? awayPenalties : null,
      isBye: widget.match?.isBye ?? false,
      isDemo: widget.match?.isDemo ?? false,
    );
    setState(() => _busy = true);
    final error = await app.saveMatch(match);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showMessage(context, error);
    } else {
      showMessage(context, _finished ? 'Resultado lançado!' : 'Jogo salvo!');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final teams = app.teamsOf(widget.championshipId);
    final isNew = widget.match == null;

    return Scaffold(
      appBar: AppBar(title: Text(isNew ? 'Novo jogo' : 'Editar jogo')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _homeId,
                  decoration: const InputDecoration(labelText: 'Time mandante'),
                  items: [
                    for (final t in teams)
                      DropdownMenuItem(value: t.id, child: Text(t.name)),
                  ],
                  onChanged: (v) => setState(() => _homeId = v),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _awayId,
                  decoration:
                      const InputDecoration(labelText: 'Time visitante'),
                  items: [
                    for (final t in teams)
                      DropdownMenuItem(value: t.id, child: Text(t.name)),
                  ],
                  onChanged: (v) => setState(() => _awayId = v),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _round,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        decoration: const InputDecoration(labelText: 'Rodada'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _venue,
                        decoration: const InputDecoration(
                            labelText: 'Local', hintText: 'Ex.: Sítio Saco'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _pickDateTime,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text('Data e hora: ${formatDateTime(_date)}'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _liveUrl,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Link da transmissão (opcional)',
                    hintText: 'https://youtube.com/live/...',
                    prefixIcon: Icon(Icons.live_tv_outlined),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  value: _finished,
                  onChanged: (v) => setState(() => _finished = v),
                  title: const Text('Jogo finalizado (lançar resultado)'),
                  contentPadding: EdgeInsets.zero,
                ),
                if (widget.match != null &&
                    widget.match!.phase != MatchPhase.liga) ...[
                  Text(
                    widget.match!.phase == MatchPhase.grupos
                        ? 'Fase de grupos • Grupo ${widget.match!.groupName ?? ''}'
                        : widget.match!.phase.label,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                ],
                if (_finished)
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _homeGoals,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          decoration: const InputDecoration(
                              labelText: 'Gols do mandante'),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('x',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800)),
                      ),
                      Expanded(
                        child: TextFormField(
                          controller: _awayGoals,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          decoration: const InputDecoration(
                              labelText: 'Gols do visitante'),
                        ),
                      ),
                    ],
                  ),
                if (_finished && (widget.match?.isKnockout ?? false)) ...[
                  const SizedBox(height: 14),
                  const Text(
                    'Se empatar no tempo normal, informe os pênaltis '
                    'para definir quem avança:',
                    style: TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _homePenalties,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          decoration: const InputDecoration(
                              labelText: 'Pênaltis do mandante'),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('x',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800)),
                      ),
                      Expanded(
                        child: TextFormField(
                          controller: _awayPenalties,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          decoration: const InputDecoration(
                              labelText: 'Pênaltis do visitante'),
                        ),
                      ),
                    ],
                  ),
                ],
                if (widget.match != null) ...[
                  const SizedBox(height: 18),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => SumulaPage(matchId: widget.match!.id),
                      ),
                    ),
                    icon: const Icon(Icons.description_outlined),
                    label: const Text(
                        'Súmula: imprimir PDF e registrar gols/cartões'),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: Text(_busy ? 'Salvando...' : 'Salvar jogo'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
