import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/app_controller.dart';
import '../models/models.dart';
import '../theme/app_colors.dart';

/// Acesso ao controlador sem pacote externo.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado na árvore');
    return scope!.notifier!;
  }
}

String formatDate(DateTime? date) {
  if (date == null) return 'Data a definir';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(date.day)}/${two(date.month)}/${date.year}';
}

String formatDateTime(DateTime? date) {
  if (date == null) return 'Data a definir';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${formatDate(date)} às ${two(date.hour)}:${two(date.minute)}';
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.primary.withValues(alpha: 0.16),
      child: const Row(
        children: [
          Icon(Icons.science_outlined, size: 18, color: AppColors.primary),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Modo demonstração: dados de exemplo, nada é salvo de verdade.',
              style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final ChampionshipStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ChampionshipStatus.ativo => AppColors.success,
      ChampionshipStatus.planejamento => AppColors.primary,
      ChampionshipStatus.finalizado => AppColors.mutedText,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(status.label,
          style: TextStyle(
              fontSize: 12, color: color, fontWeight: FontWeight.w600)),
    );
  }
}

class ChampionshipCard extends StatelessWidget {
  const ChampionshipCard({
    super.key,
    required this.championship,
    required this.teamsCount,
    required this.onTap,
  });

  final Championship championship;
  final int teamsCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = championship;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.emoji_events_outlined,
                      color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(c.name,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                  StatusChip(status: c.status),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '${c.modality.label} • ${c.category} • ${c.city}\n'
                '${c.format.label} • $teamsCount times • '
                'Início: ${formatDate(c.startDate)}',
                style: const TextStyle(color: AppColors.mutedText, height: 1.4),
              ),
              if (c.isDemo) ...[
                const SizedBox(height: 8),
                const Text('Exemplo de demonstração',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Linha de jogo: mandante x visitante, placar ou data, botão da live.
class MatchTile extends StatelessWidget {
  const MatchTile({
    super.key,
    required this.match,
    required this.homeName,
    required this.awayName,
    this.onTap,
  });

  final MatchGame match;
  final String homeName;
  final String awayName;
  final VoidCallback? onTap;

  Future<void> _openLive(BuildContext context) async {
    final uri = Uri.tryParse(match.liveUrl);
    if (uri == null || !uri.hasScheme) {
      showMessage(context, 'Link da transmissão inválido.');
      return;
    }
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      showMessage(context, 'Não foi possível abrir a transmissão.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = match;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  CrestImage(
                      image: AppScope.of(context)
                              .teamById(m.homeTeamId)
                              ?.crestUrl ??
                          '',
                      size: 30,
                      name: homeName),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(homeName,
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      m.isFinished ? '${m.homeGoals} x ${m.awayGoals}' : 'x',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary),
                    ),
                  ),
                  Expanded(
                    child: Text(awayName,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 8),
                  CrestImage(
                      image: AppScope.of(context)
                              .teamById(m.awayTeamId)
                              ?.crestUrl ??
                          '',
                      size: 30,
                      name: awayName),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                m.isBye
                    ? '${m.phase.label} • Passou direto (folga)'
                    : '${m.phase == MatchPhase.grupos && m.groupName != null ? 'Grupo ${m.groupName} • ' : m.isKnockout ? '${m.phase.label} • ' : ''}'
                        'Rodada ${m.round} • ${formatDateTime(m.date)}'
                        '${m.venue.isEmpty ? '' : ' • ${m.venue}'}'
                        '${m.homePenalties != null && m.awayPenalties != null ? ' • Pênaltis: ${m.homePenalties} x ${m.awayPenalties}' : ''}'
                        '${m.isFinished ? ' • Finalizado' : ''}',
                style:
                    const TextStyle(fontSize: 12, color: AppColors.mutedText),
              ),
              if (m.liveUrl.isNotEmpty) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _openLive(context),
                  icon: const Icon(Icons.live_tv, size: 18),
                  label: const Text('Assistir transmissão'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 52, color: AppColors.mutedText),
            const SizedBox(height: 14),
            Text(title,
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.mutedText)),
          ],
        ),
      ),
    );
  }
}

/// Imagem de brasão/foto: aceita URL http ou data URI base64 pequena.
class CrestImage extends StatelessWidget {
  const CrestImage({super.key, required this.image, this.size = 40, this.round = false, this.name = ''});
  final String image;
  final double size;
  final bool round;
  final String name;
  @override
  Widget build(BuildContext context) {
    Widget fallback() => Container(
          width: size, height: size,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.16),
            shape: round ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: round ? null : BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: name.trim().isEmpty
              ? Icon(round ? Icons.person : Icons.shield,
                  color: AppColors.primary, size: size * 0.6)
              : Text(
                  name.trim().split(RegExp(r'\s+')).take(2).map((w) => w[0].toUpperCase()).join(),
                  style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: size * 0.36),
                ),
        );
    if (image.isEmpty) return fallback();
    Widget img;
    if (image.startsWith('data:')) {
      try {
        img = Image.memory(
          Uri.parse(image).data!.contentAsBytes(),
          width: size, height: size, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback(),
        );
      } catch (_) {
        return fallback();
      }
    } else {
      img = Image.network(image, width: size, height: size, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback());
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(round ? size / 2 : 8),
      child: img,
    );
  }
}
