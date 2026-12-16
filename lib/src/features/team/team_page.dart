import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/image_pick.dart';
import 'athlete_page.dart';

/// Página do time: atletas e jogos. Dirigente/organizador edita.
class TeamPage extends StatelessWidget {
  const TeamPage({super.key, required this.teamId});

  final String teamId;

  Future<void> _addAthlete(BuildContext context) async {
    final app = AppScope.of(context);
    final name = TextEditingController();
    final position = TextEditingController();
    final number = TextEditingController();
    var photo = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
        title: const Text('Cadastrar atleta'),
        content: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ImagePickField(
              label: 'Foto do jogador',
              image: photo,
              round: true,
              onChanged: (v) => setDialogState(() => photo = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nome do atleta'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: position,
              decoration: const InputDecoration(
                  labelText: 'Posição', hintText: 'Goleiro, atacante...'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: number,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Número da camisa'),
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
    final error = await app.saveAthlete(Athlete(
      id: app.newId(),
      teamId: teamId,
      name: name.text.trim(),
      position: position.text.trim(),
      number: int.tryParse(number.text.trim()),
      photoUrl: photo,
    ));
    if (context.mounted) {
      showMessage(context, error ?? 'Atleta cadastrado!');
    }
  }

  Future<void> _editTeam(BuildContext context, Team team) async {
    final app = AppScope.of(context);
    final name = TextEditingController(text: team.name);
    final city = TextEditingController(text: team.city);
    final managerName = TextEditingController(text: team.managerName);
    final managerPhone = TextEditingController(text: team.managerPhone);
    var crest = team.crestUrl;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
        title: const Text('Editar time'),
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
              decoration: const InputDecoration(labelText: 'Cidade'),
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
              child: const Text('Salvar')),
        ],
        ),
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    final error = await app.saveTeam(
        team.copyWith(
          name: name.text.trim(),
          city: city.text.trim(),
          crestUrl: crest,
          managerName: managerName.text.trim(),
          managerPhone: managerPhone.text.trim(),
        ));
    if (context.mounted) {
      showMessage(context, error ?? 'Time salvo!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final team = app.teamById(teamId);
    if (team == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Time')),
        body: const EmptyState(
          icon: Icons.shield_outlined,
          title: 'Time não encontrado',
          message: 'Este time não está mais disponível.',
        ),
      );
    }
    final champ = app.championshipById(team.championshipId);
    final athletes = app.athletesOf(team.id);
    final matches = app
        .matchesOf(team.championshipId)
        .where((m) => m.homeTeamId == team.id || m.awayTeamId == team.id)
        .toList();
    final canEdit = app.canManageTeam(team);

    return Scaffold(
      appBar: AppBar(
        title: Text(team.name),
        actions: [
          if (canEdit)
            IconButton(
              tooltip: 'Editar time',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _editTeam(context, team),
            ),
        ],
      ),
      floatingActionButton: canEdit
          ? FloatingActionButton.extended(
              onPressed: () => _addAthlete(context),
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Atleta'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CrestImage(image: team.crestUrl, size: 52, name: team.name),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(team.name,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.w800)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${team.city.isEmpty ? '' : '${team.city} • '}'
                    '${champ?.name ?? ''}',
                    style: const TextStyle(color: AppColors.mutedText),
                  ),
                  if (canEdit && team.managerName.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Responsável: ${team.managerName}'
                        '${team.managerPhone.isEmpty ? '' : ' • ${team.managerPhone}'}',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  if (!team.approved)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text(
                        'Inscrição aguardando aprovação do organizador. '
                        'Você já pode cadastrar seus jogadores.',
                        style: TextStyle(
                            fontSize: 13,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  if (team.isDemo)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Text('Exemplo de demonstração',
                          style: TextStyle(
                              fontSize: 12,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Atletas',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (athletes.isEmpty)
            const Text('Nenhum atleta cadastrado ainda.',
                style: TextStyle(color: AppColors.mutedText))
          else
            for (final a in athletes)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: a.photoUrl.isNotEmpty
                      ? CrestImage(image: a.photoUrl, size: 44, round: true, name: a.name)
                      : CircleAvatar(
                          backgroundColor:
                              AppColors.primary.withValues(alpha: 0.18),
                          child: Text(a.number?.toString() ?? '-',
                              style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800)),
                        ),
                  title: Text(a.name),
                  subtitle: Text(
                    '${a.position.isEmpty ? 'Sem posição' : a.position}'
                    ' • Toque para ver o espaço do jogador',
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => AthletePage(athleteId: a.id)),
                  ),
                  trailing: canEdit
                      ? IconButton(
                          tooltip: 'Remover atleta',
                          icon: const Icon(Icons.delete_outline,
                              color: AppColors.danger),
                          onPressed: () async {
                            final error = await app.deleteAthlete(a.id);
                            if (context.mounted) {
                              showMessage(context, error ?? 'Atleta removido.');
                            }
                          },
                        )
                      : null,
                ),
              ),
          const SizedBox(height: 20),
          const Text('Jogos do time',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (matches.isEmpty)
            const Text('Nenhum jogo marcado ainda.',
                style: TextStyle(color: AppColors.mutedText))
          else
            for (final m in matches)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MatchTile(
                  match: m,
                  homeName: app.teamById(m.homeTeamId)?.name ?? 'A definir',
                  awayName: app.teamById(m.awayTeamId)?.name ?? 'A definir',
                ),
              ),
          const SizedBox(height: 72),
        ],
      ),
    );
  }
}
