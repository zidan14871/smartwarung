import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TransactionVerifyPage extends StatefulWidget {
  const TransactionVerifyPage({super.key});

  @override
  State<TransactionVerifyPage> createState() =>
      _TransactionVerifyPageState();
}

class _TransactionVerifyPageState extends State<TransactionVerifyPage> {
  final supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> fetchTransactions() async {
    final res = await supabase
        .from('transactions')
        .select()
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(res);
  }

  Future<void> updateStatus(int id, String status) async {
    await supabase
        .from('transactions')
        .update({'status': status})
        .eq('id', id);

    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF114FCC),
        title: const Text(
        'Verifikasi Pembayaran',
        style: TextStyle(
            color: Colors.white, // ⚪ teks putih
            fontWeight: FontWeight.w600,
          ),
        ),
         iconTheme: const IconThemeData(
            color: Colors.white, // warna icon bac
          ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: fetchTransactions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada transaksi'));
          }

          final data = snapshot.data!;

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, i) {
              final trx = data[i];

              return Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  title: Text('Total: Rp ${trx['total']}'),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Metode: ${trx['payment_method']}'),
                      Text('Status: ${trx['status']}'),

                      // ✅ AMAN: tampilkan bukti hanya jika URL valid
                      if (trx['payment_proof'] != null &&
                          trx['payment_proof']
                              .toString()
                              .startsWith('http'))
                        TextButton(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Bukti Pembayaran'),
                                content: Image.network(
                                  trx['payment_proof'],
                                  errorBuilder: (_, __, ___) =>
                                      const Text('Gagal memuat gambar'),
                                ),
                              ),
                            );
                          },
                          child: const Text('Lihat Bukti'),
                        ),
                    ],
                  ),

                  // ✅ Tombol verifikasi hanya saat pending
                  trailing: trx['status'] == 'pending'
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.check,
                                  color: Colors.green),
                              onPressed: () =>
                                  updateStatus(trx['id'], 'paid'),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close,
                                  color: Colors.red),
                              onPressed: () =>
                                  updateStatus(trx['id'], 'rejected'),
                            ),
                          ],
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
