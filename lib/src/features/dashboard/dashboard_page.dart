import 'package:flutter/material.dart';

import '../../core/data/app_controller.dart';
import '../../core/models/models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';
import '../auth/auth_pages.dart';
import '../championship/championship_detail_page.dart';
import '../championship/championship_form_page.dart';
import '../team/team_form_page.dart';
import '../team/team_page.dart';

/// Área do usuário: a visão muda conforme o papel do login.
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final user = app.user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Minha área')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.sports_soccer,
                  size: 56, color: AppColors.primary),
              const SizedBox(height: 16),
              const Text(
                'Entre para gerenciar seu campeonato, seu time '
                'ou acompanhar como atleta.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, height: 1.4),
              ),
              const SizedBox(height: 8),
              const Text(
                'Torcedor não precisa de conta: tabela, resultados e '
                'próximos jogos ficam abertos na tela inicial.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.mutedText),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                ),
                child: const Text('Entrar'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RegisterPage()),
                ),
                child: const Text('Criar conta'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Minha área')),
      floatingActionButton: user.role == UserRole.organizador
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ChampionshipFormPage()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Campeonato'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (app.isDemo) ...[
            const DemoBanner(),
            const SizedBox(height: 14),
            const Text('Testar visão de cada papel:',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final role in UserRole.values)
                  ChoiceChip(
                    label: Text(role.label),
                    selected: user.role == role,
                    onSelected: (_) => app.setDemoRole(role),
                  ),
              ],
            ),
            const SizedBox(height: 18),
          ],
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.primary,
                child: Icon(Icons.person, color: AppColors.background),
              ),
              title: Text(user.name,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${user.email}\n${user.role.label}'),
              isThreeLine: true,
              trailing: IconButton(
                tooltip: 'Sair',
                icon: const Icon(Icons.logout),
                onPressed: () async {
                  await app.signOut();
                  if (context.mounted) {
                    showMessage(context, 'Você saiu da conta.');
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          ..._roleSection(context, app, user),
          const SizedBox(height: 72),
        ],
      ),
    );
  }

  List<Widget> _roleSection(
      BuildContext context, AppController app, AppUser user) {
    switch (user.role) {
      case UserRole.organizador:
        final mine = app.myChampionships;
        return [
          const Text('Meus campeonatos',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (mine.isEmpty)
            const Text(
              'Você ainda não criou nenhum campeonato. '
              'Toque em “Campeonato” para criar o primeiro.',
              style: TextStyle(color: AppColors.mutedText),
            )
          else
            for (final c in mine)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ChampionshipCard(
                  championship: c,
                  teamsCount: app.teamsOf(c.id).length,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ChampionshipDetailPage(championshipId: c.id),
                    ),
                  ),
                ),
              ),
        ];
      case UserRole.dirigente:
        final myTeams = app.myTeams;
        return [
          const Text('Minhas equipes',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (myTeams.isEmpty)
            const Text(
              'Você ainda não cadastrou sua equipe. Cadastre, inscreva '
              'num campeonato e adicione seus jogadores.',
              style: TextStyle(color: AppColors.mutedText),
            )
          else
            for (final team in myTeams)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.shield, color: AppColors.primary),
                  title: Text(team.name,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(
                    '${app.championshipById(team.championshipId)?.name ?? ''}\n'
                    '${team.approved ? 'Inscrição aprovada' : 'Aguardando aprovação do organizador'}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => TeamPage(teamId: team.id)),
                  ),
                ),
              ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TeamFormPage()),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Cadastrar minha equipe'),
          ),
        ];
      case UserRole.atleta:
        final team = app.myTeam;
        if (team == null) {
          return const [
            EmptyState(
              icon: Icons.shield_outlined,
              title: 'Nenhum time vinculado',
              message: 'Peça ao organizador do campeonato para vincular '
                  'seu login ao seu time.',
            ),
          ];
        }
        final champ = app.championshipById(team.championshipId);
        return [
          Text('Meu time e jogos',
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.shield, color: AppColors.primary),
              title: Text(team.name,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(champ?.name ?? ''),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => TeamPage(teamId: team.id)),
              ),
            ),
          ),
          if (champ != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      ChampionshipDetailPage(championshipId: champ.id),
                ),
              ),
              icon: const Icon(Icons.leaderboard_outlined),
              label: const Text('Ver tabela do campeonato'),
            ),
          ],
        ];
      case UserRole.torcedor:
        final list = app.publicChampionships;
        return [
          const Text('Campeonatos para acompanhar',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (list.isEmpty)
            const Text('Nenhum campeonato ativo no momento.',
                style: TextStyle(color: AppColors.mutedText))
          else
            for (final c in list)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ChampionshipCard(
                  championship: c,
                  teamsCount: app.teamsOf(c.id).length,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ChampionshipDetailPage(championshipId: c.id),
                    ),
                  ),
                ),
              ),
        ];
    }
  }
}
