import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';

import '../services/report_service.dart';

enum ReportMode { daily, monthly }

class ReportChartPage extends StatefulWidget {
  const ReportChartPage({super.key});

  @override
  State<ReportChartPage> createState() => _ReportChartPageState();
}

class _ReportChartPageState extends State<ReportChartPage> {
  final service = ReportService();

  ReportMode mode = ReportMode.daily;
  DateTime selectedDate = DateTime.now();

  late Future<List<Map<String, dynamic>>> reportFuture;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() {
    if (mode == ReportMode.daily) {
      reportFuture = service.getDailyReport(selectedDate);
    } else {
      reportFuture = service.getMonthlyReport(
        selectedDate.year,
        selectedDate.month,
      );
    }
    setState(() {});
  }

  // ========== EXPORT PDF ==========
  Future<void> exportPDF() async {
    final pdf = pw.Document();

    final data = await reportFuture;

    final total = data.fold(
      0.0,
      (sum, item) {
        final raw = item['total'];
        final value = (raw is num) ? raw.toDouble() : num.tryParse(raw.toString()) ?? 0.0;
        return sum + value;
      },
    );

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "Laporan Pemasukan",
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                "Mode: ${mode == ReportMode.daily ? "Harian" : "Bulanan"}",
                style: const pw.TextStyle(fontSize: 12),
              ),
              pw.Text(
                "Tanggal: ${selectedDate.toLocal().toString().split(' ')[0]}",
                style: const pw.TextStyle(fontSize: 12),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                "Total Pemasukan: Rp ${total.toStringAsFixed(0)}",
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 16),

              pw.Table.fromTextArray(
                headers: ["Tanggal", "Total (Rp)"],
                data: data.map((item) {
                  return [
                    item['created_at'].toString().substring(0, 10),
                    item['total'].toString()
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                cellStyle: const pw.TextStyle(fontSize: 12),
                cellAlignment: pw.Alignment.centerLeft,
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // ========== UTIL ==========
  double getTotal(List<Map<String, dynamic>> data) {
    return data.fold(0, (sum, item) => sum + (item['total'] as num).toDouble());
  }

  String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF114FCC),
        title: const Text(
          'Laporan Pemasukan',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Color.fromARGB(255, 248, 248, 248)),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: exportPDF,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ===== FILTER =====
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<ReportMode>(
                    value: mode,
                    items: const [
                      DropdownMenuItem(
                        value: ReportMode.daily,
                        child: Text('Harian'),
                      ),
                      DropdownMenuItem(
                        value: ReportMode.monthly,
                        child: Text('Bulanan'),
                      ),
                    ],
                    onChanged: (val) {
                      mode = val!;
                      loadData();
                    },
                    decoration: const InputDecoration(
                      labelText: 'Mode Laporan',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                TextButton.icon(
                  icon: const Icon(Icons.date_range),
                  label: const Text('Pilih Tanggal'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime(2023),
                      lastDate: DateTime.now(),
                      initialDatePickerMode:
                          mode == ReportMode.monthly
                              ? DatePickerMode.year
                              : DatePickerMode.day,
                    );
                    if (picked != null) {
                      selectedDate = picked;
                      loadData();
                    }
                  },
                )
              ],
            ),

            const SizedBox(height: 16),

            // ===== DATA =====
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: reportFuture,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final data = snapshot.data!;
                  final total = getTotal(data);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Pemasukan: Rp ${total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Expanded(
                        child: data.isEmpty
                            ? const Center(child: Text('Tidak ada transaksi'))
                            : ListView.builder(
                                itemCount: data.length,
                                itemBuilder: (context, index) {
                                  final item = data[index];
                                  return Card(
                                    elevation: 2,
                                    child: ListTile(
                                      leading: const Icon(Icons.receipt_long),
                                      title: Text(
                                        'Rp ${item['total']}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      subtitle: Text(
                                        formatDate(
                                          DateTime.parse(item['created_at']),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
