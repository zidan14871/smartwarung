import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';

class PdfExportService {
  Future<Uint8List> generateSalesReport({
    required List<Map<String, dynamic>> transactions,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        build: (context) {
          return [
            pw.Text('Laporan Penjualan', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Table.fromTextArray(
              headers: ['Tanggal', 'Total', 'Metode', 'Status'],
              data: transactions.map((trx) {
                return [
                  DateFormat('dd/MM/yyyy').format(DateTime.parse(trx['created_at'])),
                  "Rp ${trx['total']}",
                  trx['payment_method'],
                  trx['status'],
                ];
              }).toList(),
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }
}
