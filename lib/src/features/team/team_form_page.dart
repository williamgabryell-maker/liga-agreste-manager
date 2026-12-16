import 'package:flutter/material.dart';

import '../../core/widgets/common.dart';
import '../../core/widgets/image_pick.dart';
import 'team_page.dart';

/// Dirigente cadastra a própria equipe e inscreve num campeonato.
/// A inscrição entra pendente até o organizador aprovar.
class TeamFormPage extends StatefulWidget {
  const TeamFormPage({super.key});

  @override
  State<TeamFormPage> createState() => _TeamFormPageState();
}

class _TeamFormPageState extends State<TeamFormPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _managerName = TextEditingController();
  final _managerPhone = TextEditingController();
  String _crest = '';
  String? _championshipId;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _managerName.dispose();
    _managerPhone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_championshipId == null) {
      showMessage(context, 'Escolha o campeonato da inscrição.');
      return;
    }
    final app = AppScope.of(context);
    setState(() => _busy = true);
    final error = await app.createTeamByManager(
      championshipId: _championshipId!,
      name: _name.text.trim(),
      city: _city.text.trim(),
      crestUrl: _crest,
      managerName: _managerName.text.trim(),
      managerPhone: _managerPhone.text.trim(),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showMessage(context, error);
      return;
    }
    final team = app.myTeams.lastOrNull;
    showMessage(
      context,
      'Equipe cadastrada! Inscrição enviada: o organizador precisa '
      'aprovar para ela entrar na tabela e nos jogos. '
      'Enquanto isso, já cadastre seus jogadores.',
    );
    if (team != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => TeamPage(teamId: team.id)),
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final championships = app.enrollableChampionships;
    return Scaffold(
      appBar: AppBar(title: const Text('Cadastrar minha equipe')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Você cadastra sua equipe, inscreve no campeonato e '
                  'cadastra seus jogadores. O organizador aprova a '
                  'inscrição para a equipe entrar na tabela e nos jogos.',
                  style: TextStyle(height: 1.4),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'Nome da equipe',
                    hintText: 'Ex.: Real de Negras',
                  ),
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Informe o nome da equipe'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _city,
                  decoration: const InputDecoration(
                      labelText: 'Cidade', hintText: 'Ex.: Itaíba/PE'),
                ),
                const SizedBox(height: 14),
                ImagePickField(
                  label: 'Brasão / logo da equipe',
                  image: _crest,
                  onChanged: (v) => setState(() => _crest = v),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _managerName,
                  decoration: const InputDecoration(
                      labelText: 'Nome do organizador/responsável do time'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _managerPhone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Telefone/WhatsApp do responsável',
                    helperText: 'Só o organizador do campeonato vê.',
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _championshipId,
                  decoration: const InputDecoration(
                      labelText: 'Campeonato da inscrição'),
                  items: [
                    for (final c in championships)
                      DropdownMenuItem(
                        value: c.id,
                        child: Text('${c.name} • ${c.modality.label}'),
                      ),
                  ],
                  onChanged: (v) => setState(() => _championshipId = v),
                ),
                if (championships.isEmpty) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Nenhum campeonato aberto para inscrição no momento.',
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child:
                      Text(_busy ? 'Cadastrando...' : 'Cadastrar e inscrever'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
