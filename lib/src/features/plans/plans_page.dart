import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/common.dart';

/// Planos por campeonato (visual nesta versão, sem cobrança real).
///
/// Modelo: o organizador paga por campeonato, sem mensalidade
/// obrigatória; ligas que fazem vários campeonatos podem assinar o
/// ilimitado mensal. Atleta, dirigente e torcida não pagam.
/// Recursos marcados "(em breve)" ainda não existem no app.
class PlansPage extends StatelessWidget {
  const PlansPage({super.key});

  @override
  Widget build(BuildContext context) {
    void soon() => showMessage(
          context,
          'A cobrança ainda não está ativa nesta versão. '
          'Em breve você poderá assinar por aqui.',
        );

    final plans = <Widget>[
      _PlanCard(
        name: 'Grátis',
        price: 'R\$ 0',
        period: 'por campeonato',
        highlight: false,
        features: const [
          'Tabela automática (pontos corridos ou grupos)',
          'Sorteio de grupos e chaveamento do mata-mata',
          'Inscrição de equipes pelo dirigente, com sua aprovação',
          'Cadastro de times e jogadores',
          'Registro de gols e cartões na súmula do app',
          'Página pública para a torcida acompanhar',
        ],
        buttonLabel: 'Plano atual',
        onPressed: () => showMessage(context, 'Você já está no plano grátis.'),
      ),
      _PlanCard(
        name: 'Prata',
        price: 'R\$ 79',
        period: 'por campeonato',
        highlight: true,
        features: const [
          'Tudo do Grátis, sem limite de times',
          'Artilharia, assistências e cartões para a torcida',
          'Súmula impressa em PDF, preenchida com os atletas',
          'Controle de suspensão automática',
          'Espaço do jogador com estatísticas',
          'Link da transmissão na página do jogo',
          'Administração pelo site e pelo aplicativo, mesma conta',
        ],
        buttonLabel: 'Assinar em breve',
        onPressed: soon,
      ),
      _PlanCard(
        name: 'Ouro',
        price: 'R\$ 129',
        period: 'por campeonato',
        highlight: false,
        features: const [
          'Tudo do Prata',
          'Seleção da rodada (em breve)',
          'Ranking de jogadores por desempenho (em breve)',
          'Artes prontas para redes sociais (em breve)',
          'Espaço para patrocinadores (em breve)',
          'Notícias do campeonato (em breve)',
        ],
        buttonLabel: 'Assinar em breve',
        onPressed: soon,
      ),
      _PlanCard(
        name: 'Liga Ilimitado',
        price: 'R\$ 249',
        period: 'por mês',
        highlight: false,
        features: const [
          'Campeonatos ilimitados, todos no nível Ouro',
          'Para ligas e organizadores com vários campeonatos',
          'Administração pelo site e pelo aplicativo, mesma conta',
          'Suporte prioritário (em breve)',
        ],
        buttonLabel: 'Assinar em breve',
        onPressed: soon,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Planos')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Você paga por campeonato, sem mensalidade obrigatória. '
                'Atleta, dirigente e torcida acompanham sem pagar. '
                'A mesma conta administra pelo site e pelo aplicativo.',
                style: TextStyle(color: AppColors.mutedText, height: 1.4),
              ),
              const SizedBox(height: 16),
              if (wide)
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    for (final plan in plans)
                      SizedBox(
                        width: (constraints.maxWidth - 46) / 2,
                        child: plan,
                      ),
                  ],
                )
              else
                for (final plan in plans) ...[
                  plan,
                  const SizedBox(height: 14),
                ],
              const SizedBox(height: 6),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.live_tv_outlined,
                              color: AppColors.primary),
                          SizedBox(width: 10),
                          Text('Transmissões',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Hoje você coloca o link da live (YouTube, por '
                        'exemplo) em cada jogo e o torcedor assiste com um '
                        'toque. Transmissão dentro do próprio aplicativo '
                        'é um passo futuro do projeto.',
                        style:
                            TextStyle(color: AppColors.mutedText, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.name,
    required this.price,
    required this.period,
    required this.highlight,
    required this.features,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String name;
  final String price;
  final String period;
  final bool highlight;
  final List<String> features;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: highlight ? AppColors.primary : AppColors.border,
          width: highlight ? 1.6 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(name,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const Spacer(),
                if (highlight)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text('Recomendado',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.background)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(price,
                    style: const TextStyle(
                        fontSize: 30, fontWeight: FontWeight.w900)),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(period,
                      style: const TextStyle(color: AppColors.mutedText)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final f in features)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      f.contains('(em breve)')
                          ? Icons.schedule_outlined
                          : Icons.check_circle_outline,
                      size: 19,
                      color: f.contains('(em breve)')
                          ? AppColors.mutedText
                          : AppColors.success,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(f)),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            if (highlight)
              FilledButton(onPressed: onPressed, child: Text(buttonLabel))
            else
              OutlinedButton(onPressed: onPressed, child: Text(buttonLabel)),
          ],
        ),
      ),
    );
  }
}
