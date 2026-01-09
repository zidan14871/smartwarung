import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StockPage extends StatelessWidget {
  const StockPage({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF114FCC),
        title: const Text(
          'Stok Barang',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: FutureBuilder(
        future: supabase.from('products').select(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = snapshot.data as List;

          if (products.isEmpty) {
            return const Center(
              child: Text(
                'Tidak ada produk',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, i) {
              final p = products[i];
              final int stock = p['stock'];

              final bool lowStock = stock <= 0;

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // ================= ICON =================
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: lowStock
                              ? Colors.red.shade50
                              : Colors.green.shade50,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          lowStock
                              ? Icons.warning_amber_rounded
                              : Icons.check_circle_rounded,
                          color:
                              lowStock ? Colors.red : Colors.green,
                        ),
                      ),

                      const SizedBox(width: 16),

                      // ================= INFO =================
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              p['name'],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Stok tersedia: $stock',
                              style: TextStyle(
                                color: lowStock
                                    ? Colors.red
                                    : Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ================= BADGE =================
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: lowStock
                              ? Colors.red
                              : Colors.green,
                          borderRadius:
                              BorderRadius.circular(20),
                        ),
                        child: Text(
                          lowStock ? 'Habis' : 'Tersedia',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
