import 'package:supabase_flutter/supabase_flutter.dart';

class AdminService {
  final SupabaseClient supabase = Supabase.instance.client;

  // ================= TOTAL PRODUK =================
  Future<int> getTotalProducts() async {
    final res = await supabase
        .from('products')
        .select('id');

    return res.length;
  }

  // ================= TOTAL TRANSAKSI =================
  Future<int> getTotalTransactions() async {
    final res = await supabase
        .from('transactions')
        .select('id');

    return res.length;
  }

  // ================= TOTAL PENDAPATAN (PAID ONLY) =================
  Future<double> getTotalRevenue() async {
    final res = await supabase
        .from('transactions')
        .select('total')
        .eq('status', 'paid');

    double totalRevenue = 0;

    for (final row in res) {
      final value = row['total'];
      if (value != null) {
        totalRevenue += (value as num).toDouble();
      }
    }

    return totalRevenue;
  }

  // ================= PEMASUKAN HARIAN (UNTUK GRAFIK) =================
  Future<List<Map<String, dynamic>>> getDailyRevenue() async {
    final res = await supabase.rpc('daily_revenue');

    return List<Map<String, dynamic>>.from(res);
  }
}
