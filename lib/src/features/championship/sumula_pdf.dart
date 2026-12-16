import 'dart:typed_data';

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
  );
}

/// Gera o PDF da súmula (A4), preenchido com campeonato, jogo e
/// atletas cadastrados, com espaços para preencher à mão:
/// assinatura, gols, cartões, substituições e observações.
Future<Uint8List> buildSumulaPdf(SumulaData data) async {
  final doc = pw.Document();
  const blankRows = 4;

  pw.Widget teamTable(String teamName, List<Athlete> athletes) {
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
        pw.Text(teamName,
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.Table(
          border: pw.TableBorder.all(width: 0.6),
          columnWidths: const {
            0: pw.FixedColumnWidth(34),
            1: pw.FlexColumnWidth(3),
            2: pw.FlexColumnWidth(2),
            3: pw.FixedColumnWidth(44),
            4: pw.FixedColumnWidth(52),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey200),
              children: [
                cell('Nº', header: true),
                cell('Atleta', header: true),
                cell('Assinatura', header: true),
                cell('Gols', header: true),
                cell('Cartões', header: true),
              ],
            ),
            for (final a in athletes)
              pw.TableRow(children: [
                cell(a.number?.toString() ?? ''),
                cell(a.name),
                cell(''),
                cell(''),
                cell(''),
              ]),
            for (var i = 0; i < blankRows; i++)
              pw.TableRow(children: [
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
                child: pw.Text('Placar final: ${data.homeTeamName} ____ x ____ '
                    '${data.awayTeamName}'),
              ),
            ]),
          ],
        ),
        pw.SizedBox(height: 18),
        teamTable(data.homeTeamName, data.homeAthletes),
        pw.SizedBox(height: 18),
        teamTable(data.awayTeamName, data.awayAthletes),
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
