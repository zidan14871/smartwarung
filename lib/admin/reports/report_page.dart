import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final supabase = Supabase.instance.client;
  DateTime selectedDate = DateTime.now();

  Future<Map<String, dynamic>> fetchReport() async {
    final date =
        '${selectedDate.year}-${selectedDate.month}-${selectedDate.day}';

    final total = await supabase.rpc('daily_summary', params: {'d': date});
    final products =
        await supabase.rpc('daily_product_sales', params: {'d': date});

    return {
      'summary': total,
      'products': products,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan Harian')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder(
          future: fetchReport(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final data = snapshot.data!;
            final summary = data['summary'][0];
            final products = data['products'];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tanggal: ${selectedDate.toLocal()}'),
                const SizedBox(height: 12),

                Card(
                  child: ListTile(
                    title: const Text('Total Pemasukan'),
                    trailing: Text(
                      'Rp ${summary['total']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                Card(
                  child: ListTile(
                    title: const Text('Total Transaksi'),
                    trailing: Text('${summary['count']}'),
                  ),
                ),

                const SizedBox(height: 16),
                const Text(
                  'Produk Terjual',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),

                Expanded(
                  child: ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (_, i) {
                      final p = products[i];
                      return ListTile(
                        leading: Text('#${i + 1}'),
                        title: Text(p['name']),
                        trailing: Text('${p['qty']} pcs'),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
