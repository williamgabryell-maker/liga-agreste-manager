import 'package:flutter/material.dart';

import '../../core/models/models.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/image_pick.dart';

/// Criar/editar campeonato (organizador).
class ChampionshipFormPage extends StatefulWidget {
  const ChampionshipFormPage({super.key, this.championship});

  /// Nulo = criar novo.
  final Championship? championship;

  @override
  State<ChampionshipFormPage> createState() => _ChampionshipFormPageState();
}

class _ChampionshipFormPageState extends State<ChampionshipFormPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _city;
  late Modality _modality;
  late ChampionshipFormat _format;
  late ChampionshipStatus _status;
  late int _groupCount;
  late int? _groupSize;
  late bool _byGroupSize;
  late int _qualifiersPerGroup;
  late bool _doubleRound;
  late int _yellowsForSuspension;
  late int _redSuspensionMatches;
  String _logo = '';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final c = widget.championship;
    _name = TextEditingController(text: c?.name ?? '');
    _category = TextEditingController(text: c?.category ?? 'Adulto');
    _city = TextEditingController(text: c?.city ?? '');
    _modality = c?.modality ?? Modality.fut7;
    _format = c?.format ?? ChampionshipFormat.pontosCorridos;
    _status = c?.status ?? ChampionshipStatus.planejamento;
    _groupCount = c?.groupCount ?? 2;
    _groupSize = c?.groupSize ?? 5;
    _byGroupSize = c?.groupSize != null;
    _qualifiersPerGroup = c?.qualifiersPerGroup ?? 2;
    _doubleRound = c?.doubleRound ?? false;
    _yellowsForSuspension = c?.yellowsForSuspension ?? 3;
    _redSuspensionMatches = c?.redSuspensionMatches ?? 1;
    _logo = c?.logoUrl ?? '';
    _startDate = c?.startDate;
    _endDate = c?.endDate;
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _city.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isStart) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startDate : _endDate) ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) {
      setState(() => isStart ? _startDate = picked : _endDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final app = AppScope.of(context);
    final existing = widget.championship;
    final champ = Championship(
      id: existing?.id ?? app.newId(),
      ownerId: existing?.ownerId ?? app.user!.id,
      name: _name.text.trim(),
      modality: _modality,
      category: _category.text.trim(),
      city: _city.text.trim(),
      format: _format,
      status: _status,
      groupCount: _groupCount,
      groupSize: _format == ChampionshipFormat.grupos && _byGroupSize
          ? _groupSize
          : null,
      qualifiersPerGroup: _qualifiersPerGroup,
      doubleRound: _doubleRound,
      yellowsForSuspension: _yellowsForSuspension,
      redSuspensionMatches: _redSuspensionMatches,
      logoUrl: _logo,
      startDate: _startDate,
      endDate: _endDate,
      isDemo: existing?.isDemo ?? false,
    );
    setState(() => _busy = true);
    final error = await app.saveChampionship(champ);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showMessage(context, error);
    } else {
      showMessage(context,
          existing == null ? 'Campeonato criado!' : 'Campeonato salvo!');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.championship == null;
    return Scaffold(
      appBar:
          AppBar(title: Text(isNew ? 'Novo campeonato' : 'Editar campeonato')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ImagePickField(
                  label: 'Imagem / logo do campeonato',
                  image: _logo,
                  onChanged: (v) => setState(() => _logo = v),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'Nome do campeonato',
                    hintText: 'Ex.: Copa Agreste de Fut7 2027',
                  ),
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'Informe o nome do campeonato'
                      : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<Modality>(
                  initialValue: _modality,
                  decoration: InputDecoration(
                    labelText: 'Modalidade',
                    helperText:
                        '${_modality.playersOnField} atletas por equipe em campo/quadra.',
                  ),
                  items: [
                    for (final m in Modality.values)
                      DropdownMenuItem(value: m, child: Text(m.label)),
                  ],
                  onChanged: (v) => setState(() => _modality = v!),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _category,
                  decoration: const InputDecoration(
                      labelText: 'Categoria',
                      hintText: 'Adulto, Master, Sub-20...'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Informe a categoria'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _city,
                  decoration: const InputDecoration(
                      labelText: 'Cidade', hintText: 'Ex.: Itaíba/PE'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Informe a cidade'
                      : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<ChampionshipFormat>(
                  initialValue: _format,
                  decoration: const InputDecoration(
                    labelText: 'Formato',
                    helperText: 'Pontos corridos: tabela única. '
                        'Grupos + mata-mata: sorteio, tabelas por grupo '
                        'e chaveamento depois.',
                  ),
                  items: [
                    for (final f in ChampionshipFormat.values)
                      DropdownMenuItem(value: f, child: Text(f.label)),
                  ],
                  onChanged: (v) => setState(() => _format = v!),
                ),
                if (_format != ChampionshipFormat.mataMata) ...[
                  const SizedBox(height: 6),
                  SwitchListTile(
                    value: _doubleRound,
                    onChanged: (v) => setState(() => _doubleRound = v),
                    title: const Text('Ida e volta'),
                    subtitle: Text(_format == ChampionshipFormat.grupos
                        ? 'Na fase de grupos, cada confronto acontece '
                            'duas vezes, com mando invertido.'
                        : 'Todos contra todos duas vezes, '
                            'com mando invertido no returno.'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
                if (_format == ChampionshipFormat.grupos) ...[
                  const SizedBox(height: 8),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                          value: true, label: Text('Grupos de quantos?')),
                      ButtonSegment(
                          value: false, label: Text('Quantos grupos?')),
                    ],
                    selected: {_byGroupSize},
                    onSelectionChanged: (v) =>
                        setState(() => _byGroupSize = v.first),
                  ),
                  const SizedBox(height: 14),
                  if (_byGroupSize)
                    DropdownButtonFormField<int>(
                      initialValue: _groupSize,
                      decoration: const InputDecoration(
                        labelText: 'Times por grupo',
                        helperText: 'Ex.: 20 times em grupos de 5 '
                            'formam 4 grupos no sorteio.',
                      ),
                      items: [
                        for (final n in [3, 4, 5, 6, 8, 10])
                          DropdownMenuItem(
                              value: n, child: Text('Grupos de $n times')),
                      ],
                      onChanged: (v) => setState(() => _groupSize = v),
                    )
                  else
                    DropdownButtonFormField<int>(
                      initialValue: _groupCount,
                      decoration:
                          const InputDecoration(labelText: 'Número de grupos'),
                      items: [
                        for (final n in [2, 3, 4, 6, 8])
                          DropdownMenuItem(value: n, child: Text('$n grupos')),
                      ],
                      onChanged: (v) => setState(() => _groupCount = v!),
                    ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    initialValue: _qualifiersPerGroup,
                    decoration: const InputDecoration(
                      labelText: 'Classificados por grupo',
                      helperText: 'Quantos de cada grupo avançam '
                          'para o mata-mata.',
                    ),
                    items: [
                      for (final n in [1, 2, 3, 4])
                        DropdownMenuItem(
                            value: n,
                            child: Text(n == 1
                                ? '1 por grupo (só o líder)'
                                : '$n por grupo')),
                    ],
                    onChanged: (v) => setState(() => _qualifiersPerGroup = v!),
                  ),
                ],
                if (_format == ChampionshipFormat.mataMata) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Os times cadastrados entram direto no chaveamento, '
                    'na ordem de cadastro. Quem perde, sai.',
                    style: TextStyle(fontSize: 13),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: _yellowsForSuspension,
                        decoration: const InputDecoration(
                          labelText: 'Amarelos p/ suspender',
                          helperText: 'Acumulados no campeonato.',
                        ),
                        items: [
                          for (final n in [2, 3, 4, 5])
                            DropdownMenuItem(
                                value: n, child: Text('$n amarelos')),
                        ],
                        onChanged: (v) =>
                            setState(() => _yellowsForSuspension = v!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: _redSuspensionMatches,
                        decoration: const InputDecoration(
                          labelText: 'Vermelho tira',
                          helperText: 'Jogos fora após o vermelho.',
                        ),
                        items: [
                          for (final n in [1, 2, 3])
                            DropdownMenuItem(
                                value: n,
                                child: Text(n == 1 ? '1 jogo' : '$n jogos')),
                        ],
                        onChanged: (v) =>
                            setState(() => _redSuspensionMatches = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<ChampionshipStatus>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    helperText: 'Ativo = aparece para o torcedor acompanhar.',
                  ),
                  items: [
                    for (final s in ChampionshipStatus.values)
                      DropdownMenuItem(value: s, child: Text(s.label)),
                  ],
                  onChanged: (v) => setState(() => _status = v!),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(true),
                        icon: const Icon(Icons.calendar_month_outlined),
                        label: Text('Início: ${formatDate(_startDate)}'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(false),
                        icon: const Icon(Icons.event_outlined),
                        label: Text('Fim: ${formatDate(_endDate)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: Text(_busy
                      ? 'Salvando...'
                      : isNew
                          ? 'Criar campeonato'
                          : 'Salvar alterações'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
