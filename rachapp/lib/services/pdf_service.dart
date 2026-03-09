import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {
  static String _formatDate() {
    final now = DateTime.now();
    final day = now.day.toString().padLeft(2, '0');
    final month = now.month.toString().padLeft(2, '0');
    final year = now.year.toString();
    final hour = now.hour.toString().padLeft(2, '0');
    final min = now.minute.toString().padLeft(2, '0');
    return '$day/$month/$year à $hour:$min';
  }

  static Future<void> generateAndShareReceipt({
    required String numeroSuivi,
    required Map<String, dynamic> colisData,
    required String paysDepart,
    required String paysDestination,
  }) async {
    final pdf = pw.Document();
    final now = _formatDate();
    final primaryColor = PdfColor.fromHex('#1a2980');
    final accentColor = PdfColor.fromHex('#26d0ce');
    final orangeColor = PdfColor.fromHex('#FF8C00');
    final greenColor = PdfColor.fromHex('#2E7D32');
    final whiteOpacity = const PdfColor(1, 1, 1, 0.75);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // ── Header ──
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                decoration: pw.BoxDecoration(
                  color: primaryColor,
                  borderRadius: pw.BorderRadius.circular(12),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                      pw.Text('RACHCARGO', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                      pw.SizedBox(height: 4),
                      pw.Text("L'Excellence Logistique", style: pw.TextStyle(color: accentColor, fontSize: 10)),
                    ]),
                    pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
                      pw.Text("REÇU D'EXPÉDITION", style: pw.TextStyle(color: PdfColors.white, fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 4),
                      pw.Text(now, style: pw.TextStyle(color: whiteOpacity, fontSize: 9)),
                    ]),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              // ── Tracking Number ──
              pw.Center(
                child: pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 30, vertical: 16),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: accentColor, width: 2),
                    borderRadius: pw.BorderRadius.circular(10),
                  ),
                  child: pw.Column(children: [
                    pw.Text('NUMÉRO DE SUIVI', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600, letterSpacing: 2)),
                    pw.SizedBox(height: 8),
                    pw.Text(numeroSuivi, style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold, color: primaryColor, letterSpacing: 3)),
                    pw.SizedBox(height: 4),
                    pw.Text('À communiquer au destinataire pour le suivi en ligne', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey)),
                  ]),
                ),
              ),

              pw.SizedBox(height: 20),

              // ── Expéditeur & Destinataire ──
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(child: _infoSection("EXPÉDITEUR", primaryColor, [
                    _line("Nom", colisData['expediteur_nom']?.toString() ?? 'N/A'),
                    _line("Téléphone", colisData['expediteur_telephone']?.toString() ?? 'N/A'),
                    if ((colisData['expediteur_email']?.toString() ?? '').isNotEmpty)
                      _line("Email", colisData['expediteur_email'].toString()),
                    _line("Pays de départ", paysDepart),
                  ])),
                  pw.SizedBox(width: 14),
                  pw.Expanded(child: _infoSection("DESTINATAIRE", accentColor, [
                    _line("Nom", colisData['destinataire_nom']?.toString() ?? 'N/A'),
                    _line("Téléphone", colisData['destinataire_telephone']?.toString() ?? 'N/A'),
                    if ((colisData['destinataire_email']?.toString() ?? '').isNotEmpty)
                      _line("Email", colisData['destinataire_email'].toString()),
                    _line("Pays de destination", paysDestination),
                  ])),
                ],
              ),

              pw.SizedBox(height: 14),

              // ── Détails du colis ──
              _infoSection("DÉTAILS DU COLIS", orangeColor, [
                pw.Row(children: [
                  pw.Expanded(child: _line("Type", colisData['type_contenu']?.toString() ?? 'Autre')),
                  pw.Expanded(child: _line("Poids", colisData['poids_kg'] != null ? '${colisData['poids_kg']} kg' : 'N/A')),
                  pw.Expanded(child: _line("Fragile", colisData['est_fragile'] == true ? 'OUI ⚠' : 'Non')),
                ]),
                if ((colisData['longueur_cm']?.toString() ?? '').isNotEmpty)
                  _line("Dimensions", "${colisData['longueur_cm']} × ${colisData['largeur_cm']} × ${colisData['hauteur_cm']} cm"),
                if ((colisData['description']?.toString() ?? '').isNotEmpty)
                  _line("Notes", colisData['description'].toString()),
              ]),

              pw.SizedBox(height: 14),

              // ── Prix ──
              _infoSection("TARIFICATION", greenColor, [
                _line("Coût prévu", (colisData['cout_prevu']?.toString() ?? '').isNotEmpty ? "${colisData['cout_prevu']} €" : 'À définir'),
                _line("Statut initial", "Enregistré"),
              ]),

              pw.Spacer(),

              // ── Footer ──
              pw.Divider(color: PdfColors.grey300),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text(
                  'Rachcargo — Pour suivre votre colis, rendez-vous sur notre application mobile.',
                  style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey),
                  textAlign: pw.TextAlign.center,
                ),
              ),
            ],
          );
        },
      ),
    );

    final Uint8List bytes = await pdf.save();
    await Printing.sharePdf(bytes: bytes, filename: 'rachcargo_$numeroSuivi.pdf');
  }

  static pw.Widget _infoSection(String title, PdfColor color, List<pw.Widget> children) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(title, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: color, letterSpacing: 1)),
        pw.SizedBox(height: 6),
        pw.Divider(color: PdfColors.grey200, height: 1),
        pw.SizedBox(height: 6),
        ...children,
      ]),
    );
  }

  static pw.Widget _line(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.SizedBox(
          width: 80,
          child: pw.Text('$label :', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
        ),
        pw.Expanded(
          child: pw.Text(value, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
        ),
      ]),
    );
  }
}
