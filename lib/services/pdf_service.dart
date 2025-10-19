import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

class PdfService {
  Future<Uint8List> generateOrderPdf(List<Map<String, dynamic>> items, double total) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('Commande Restaurant', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                headers: ['Produit', 'Prix', 'Quantité', 'Sous-total'],
                data: items.map((item) {
                  final subtotal = item['price'] * item['quantity'];
                  return [
                    item['name'],
                    '${item['price']} DT',
                    '${item['quantity']}',
                    '${subtotal.toStringAsFixed(2)} DT'
                  ];
                }).toList(),
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.Text('Total : ${total.toStringAsFixed(2)} DT',
                  style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              pw.Text('Merci pour votre commande ! 😊'),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}
