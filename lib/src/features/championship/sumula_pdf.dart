import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/models/models.dart';
import '../../core/widgets/common.dart';

/// Dados da súmula de um jogo, já organizados para imprimir.
class SumulaData {
  const SumulaData({
    required this.championshipName,
    required this.modalityLabel,
    required this.phaseLabel,
    required this.dateLabel,
    required this.venue,
    required this.homeTeamName,
    required this.awayTeamName,
    required this.homeAthletes,
    required this.awayAthletes,
    this.events = const [],
    this.homeTeamId,
    this.awayTeamId,
    this.homeScore,
    this.awayScore,
    this.homePenalties,
    this.awayPenalties,
    this.championshipLogo = '',
    this.homeCrest = '',
    this.awayCrest = '',
  });

  final String championshipName;
  final String modalityLabel;
  final String phaseLabel;
  final String dateLabel;
  final String venue;
  final String homeTeamName;
  final String awayTeamName;
  final List<Athlete> homeAthletes;
  final List<Athlete> awayAthletes;

  /// Lances lançados na súmula pós-jogo (gols, assistências, cartões).
  /// Vazios na súmula pré-jogo, que sai em branco para preencher à mão.
  final List<MatchEvent> events;
  final String? homeTeamId;
  final String? awayTeamId;
  final int? homeScore;
  final int? awayScore;
  final int? homePenalties;
  final int? awayPenalties;

  /// Brasões (URL ou data URI base64) impressos ao lado dos nomes.
  final String championshipLogo;
  final String homeCrest;
  final String awayCrest;

  bool get hasEvents => events.isNotEmpty;

  /// Marcações de um atleta: ex. gols "2 (23', 45')", ou vazio.
  String marksFor(Athlete athlete, MatchEventType type) {
    final mine = events.where((e) =>
        e.type == type &&
        (e.athleteId == athlete.id ||
            (e.athleteId == null &&
                e.teamId == athlete.teamId &&
                e.athleteName.trim().toLowerCase() ==
                    athlete.name.trim().toLowerCase())));
    return _formatMarks(mine);
  }

  /// Lances de atletas fora da lista (nome manual/não identificado).
  List<({String name, String goals, String assists, String yellows, String reds})>
      extraRows(String? teamId, List<Athlete> athletes) {
    final ids = athletes.map((a) => a.id).toSet();
    final names =
        athletes.map((a) => a.name.trim().toLowerCase()).toSet();
    final byName = <String, List<MatchEvent>>{};
    for (final e in events.where((e) => e.teamId == teamId)) {
      final known = (e.athleteId != null && ids.contains(e.athleteId)) ||
          (e.athleteId == null &&
              names.contains(e.athleteName.trim().toLowerCase()));
      if (known) continue;
      final name =
          e.athleteName.trim().isEmpty ? 'Não identificado' : e.athleteName;
      byName.putIfAbsent(name, () => []).add(e);
    }
    return [
      for (final entry in byName.entries)
        (
          name: entry.key,
          goals: _formatMarks(
              entry.value.where((e) => e.type == MatchEventType.gol)),
          assists: _formatMarks(entry.value
              .where((e) => e.type == MatchEventType.assistencia)),
          yellows: _formatMarks(entry.value
              .where((e) => e.type == MatchEventType.cartaoAmarelo)),
          reds: _formatMarks(entry.value
              .where((e) => e.type == MatchEventType.cartaoVermelho)),
        ),
    ];
  }

  static String _formatMarks(Iterable<MatchEvent> marks) {
    final list = marks.toList();
    if (list.isEmpty) return '';
    final minutes = [
      for (final e in list)
        if (e.minute != null) "${e.minute}'",
    ];
    if (minutes.isEmpty) return '${list.length}';
    return '${list.length} (${minutes.join(', ')})';
  }
}

List<Athlete> _sortedAthletes(List<Athlete> athletes) =>
    List<Athlete>.from(athletes)
      ..sort((a, b) {
        final byNumber = (a.number ?? 999).compareTo(b.number ?? 999);
        if (byNumber != 0) return byNumber;
        return a.name.compareTo(b.name);
      });

/// Monta os dados da súmula a partir do jogo e dos cadastros.
SumulaData buildSumulaData({
  required Championship championship,
  required MatchGame match,
  required Team? homeTeam,
  required Team? awayTeam,
  required List<Athlete> homeAthletes,
  required List<Athlete> awayAthletes,
  List<MatchEvent> events = const [],
}) {
  final phase = match.phase == MatchPhase.grupos && match.groupName != null
      ? 'Fase de grupos - Grupo ${match.groupName} - Rodada ${match.round}'
      : match.isKnockout
          ? match.phase.label
          : 'Rodada ${match.round}';
  return SumulaData(
    championshipName: championship.name,
    modalityLabel: championship.modality.label,
    phaseLabel: phase,
    dateLabel: formatDateTime(match.date),
    venue: match.venue.isEmpty ? 'Local a definir' : match.venue,
    homeTeamName: homeTeam?.name ?? 'A definir',
    awayTeamName: awayTeam?.name ?? 'A definir',
    homeAthletes: _sortedAthletes(homeAthletes),
    awayAthletes: _sortedAthletes(awayAthletes),
    events: events.where((e) => e.matchId == match.id).toList(),
    homeTeamId: match.homeTeamId,
    awayTeamId: match.awayTeamId,
    homeScore: match.homeGoals ??
        (events.isEmpty ? null : scoreFromEvents(match, events).home),
    awayScore: match.awayGoals ??
        (events.isEmpty ? null : scoreFromEvents(match, events).away),
    homePenalties: match.homePenalties,
    awayPenalties: match.awayPenalties,
    championshipLogo: championship.logoUrl,
    homeCrest: homeTeam?.crestUrl ?? '',
    awayCrest: awayTeam?.crestUrl ?? '',
  );
}

/// Gera o PDF da súmula (A4), preenchido com campeonato, jogo e
/// atletas cadastrados, com espaços para preencher à mão:
/// assinatura, gols, cartões, substituições e observações.
Future<pw.MemoryImage?> _crestImage(String image) async {
  if (image.isEmpty) return null;
  try {
    if (image.startsWith('data:')) {
      return pw.MemoryImage(base64Decode(image.split(',').last));
    }
    final response = await http
        .get(Uri.parse(image))
        .timeout(const Duration(seconds: 8));
    if (response.statusCode == 200) {
      return pw.MemoryImage(response.bodyBytes);
    }
  } catch (_) {
    // Sem brasão acessível: súmula sai só com o nome.
  }
  return null;
}

Future<Uint8List> buildSumulaPdf(SumulaData data) async {
  final doc = pw.Document();
  final champLogo = await _crestImage(data.championshipLogo);
  final homeCrest = await _crestImage(data.homeCrest);
  final awayCrest = await _crestImage(data.awayCrest);
  const blankRows = 4;

  pw.Widget teamTable(String teamName, String? teamId, List<Athlete> athletes, pw.MemoryImage? crest) {
    pw.Widget cell(String text, {bool header = false}) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          child: pw.Text(
            text,
            style: pw.TextStyle(
              fontSize: header ? 8 : 9,
              fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        );

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(children: [
          if (crest != null) ...[
            pw.Image(crest, width: 36, height: 36, fit: pw.BoxFit.contain),
            pw.SizedBox(width: 8),
          ],
          pw.Text(teamName,
              style:
                  pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
        ]),
        pw.SizedBox(height: 4),
        pw.Table(
          border: pw.TableBorder.all(width: 0.6),
          columnWidths: const {
            0: pw.FixedColumnWidth(30),
            1: pw.FlexColumnWidth(3),
            2: pw.FlexColumnWidth(2),
            3: pw.FixedColumnWidth(62),
            4: pw.FixedColumnWidth(52),
            5: pw.FixedColumnWidth(44),
            6: pw.FixedColumnWidth(44),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey200),
              children: [
                cell('Nº', header: true),
                cell('Atleta', header: true),
                cell('Assinatura', header: true),
                cell('Gols', header: true),
                cell('Assist.', header: true),
                cell('Amarelo', header: true),
                cell('Vermelho', header: true),
              ],
            ),
            for (final a in athletes)
              pw.TableRow(children: [
                cell(a.number?.toString() ?? ''),
                cell(a.name),
                cell(''),
                cell(data.marksFor(a, MatchEventType.gol)),
                cell(data.marksFor(a, MatchEventType.assistencia)),
                cell(data.marksFor(a, MatchEventType.cartaoAmarelo)),
                cell(data.marksFor(a, MatchEventType.cartaoVermelho)),
              ]),
            for (final extra in data.extraRows(teamId, athletes))
              pw.TableRow(children: [
                cell(''),
                cell(extra.name),
                cell(''),
                cell(extra.goals),
                cell(extra.assists),
                cell(extra.yellows),
                cell(extra.reds),
              ]),
            for (var i = 0; i < blankRows; i++)
              pw.TableRow(children: [
                cell(''),
                cell(''),
                cell(''),
                cell(''),
                cell(''),
                cell(''),
                cell(''),
              ]),
          ],
        ),
      ],
    );
  }

  pw.Widget lines(String title, int count) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title,
              style:
                  pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
          for (var i = 0; i < count; i++) ...[
            pw.SizedBox(height: 16),
            pw.Divider(thickness: 0.6),
          ],
        ],
      );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (context) => [
        if (champLogo != null)
          pw.Center(
              child: pw.Image(champLogo,
                  width: 64, height: 64, fit: pw.BoxFit.contain)),
        if (champLogo != null) pw.SizedBox(height: 6),
        pw.Center(
          child: pw.Text('SÚMULA DO JOGO',
              style:
                  pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        ),
        pw.SizedBox(height: 6),
        pw.Center(
          child: pw.Text(
            '${data.championshipName} - ${data.modalityLabel}',
            style: const pw.TextStyle(fontSize: 12),
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.center,
          children: [
            if (homeCrest != null)
              pw.Image(homeCrest, width: 44, height: 44, fit: pw.BoxFit.contain),
            pw.SizedBox(width: 10),
            pw.Text(
              data.homeScore == null
                  ? '${data.homeTeamName}  x  ${data.awayTeamName}'
                  : '${data.homeTeamName}  ${data.homeScore} x ${data.awayScore}  ${data.awayTeamName}',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(width: 10),
            if (awayCrest != null)
              pw.Image(awayCrest, width: 44, height: 44, fit: pw.BoxFit.contain),
          ],
        ),
        pw.SizedBox(height: 14),
        pw.Table(
          border: pw.TableBorder.all(width: 0.6),
          children: [
            pw.TableRow(children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text('Fase: ${data.phaseLabel}'),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text('Data/hora: ${data.dateLabel}'),
              ),
            ]),
            pw.TableRow(children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text('Local: ${data.venue}'),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(6),
                child: pw.Text(data.homeScore == null
                    ? 'Placar final: ${data.homeTeamName} ____ x ____ '
                        '${data.awayTeamName}'
                    : 'Placar final: ${data.homeTeamName} ${data.homeScore} x '
                        '${data.awayScore} ${data.awayTeamName}'
                        '${data.homePenalties != null ? ' (pênaltis ${data.homePenalties} x ${data.awayPenalties})' : ''}'),
              ),
            ]),
          ],
        ),
        pw.SizedBox(height: 18),
        teamTable(data.homeTeamName, data.homeTeamId, data.homeAthletes, homeCrest),
        pw.SizedBox(height: 18),
        teamTable(data.awayTeamName, data.awayTeamId, data.awayAthletes, awayCrest),
        pw.SizedBox(height: 18),
        lines('Substituições (equipe, sai, entra, minuto)', 4),
        pw.SizedBox(height: 14),
        lines('Observações', 3),
        pw.SizedBox(height: 26),
        pw.Row(
          children: [
            pw.Expanded(child: lines('Árbitro (nome e assinatura)', 1)),
            pw.SizedBox(width: 24),
            pw.Expanded(child: lines('Capitão ${data.homeTeamName}', 1)),
            pw.SizedBox(width: 24),
            pw.Expanded(child: lines('Capitão ${data.awayTeamName}', 1)),
          ],
        ),
      ],
    ),
  );
  return doc.save();
}
