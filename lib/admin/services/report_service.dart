import 'package:supabase_flutter/supabase_flutter.dart';

class ReportService {
  final supabase = Supabase.instance.client;

  // ===================== HARIAN =====================
  Future<List<Map<String, dynamic>>> getDailyReport(DateTime date) async {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();

    final start = "$year-$month-$day 00:00:00";
    final end = "$year-$month-$day 23:59:59";

    final res = await supabase
        .from('transactions')
        .select()
        .eq('status', 'paid')
        .filter('created_at', 'gte', start)
        .filter('created_at', 'lte', end);

    return List<Map<String, dynamic>>.from(res);
  }

  // ===================== BULANAN =====================
  Future<List<Map<String, dynamic>>> getMonthlyReport(int year, int month) async {
    final monthStr = month.toString().padLeft(2, '0');
    final nextMonth = month == 12 ? 1 : month + 1;
    final nextYear = month == 12 ? year + 1 : year;

    final nextMonthStr = nextMonth.toString().padLeft(2, '0');

    final start = "$year-$monthStr-01 00:00:00";
    final end = "$nextYear-$nextMonthStr-01 00:00:00";

    final res = await supabase
        .from('transactions')
        .select()
        .eq('status', 'paid')
        .filter('created_at', 'gte', start)
        .filter('created_at', 'lt', end);

    return List<Map<String, dynamic>>.from(res);
  }

  // ===================== SALES 7 HARI =====================
  Future<List<double>> getSalesLast7Days() async {
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(const Duration(days: 7));

    final res = await supabase
        .from('transactions')
        .select('total, created_at')
        .eq('status', 'paid')
        .filter('created_at', 'gte', sevenDaysAgo.toIso8601String());

    List<double> result = List.filled(7, 0);

    for (var row in res) {
      final date = DateTime.parse(row['created_at']).toLocal();
      final diff = now.difference(date).inDays;

      if (diff >= 0 && diff < 7) {
        result[6 - diff] += (row['total'] as num).toDouble();
      }
    }

    return result;
  }

  // ===================== SALES HARIAN (bulan ini) =====================
  Future<List<double>> getDailySalesInMonth(int year, int month) async {
    final lastDay = DateTime(year, month + 1, 0).day;
    List<double> result = List.filled(lastDay, 0);

    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);

    final res = await supabase
        .from('transactions')
        .select('total, created_at')
        .eq('status', 'paid')
        .filter('created_at', 'gte', start.toIso8601String())
        .filter('created_at', 'lt', end.toIso8601String());

    for (var row in res) {
      final date = DateTime.parse(row['created_at']).toLocal();
      result[date.day - 1] += (row['total'] as num).toDouble();
    }

    return result;
  }

  // ===================== SALES BULANAN (tahun ini) =====================
  Future<List<double>> getMonthlySales(int year) async {
    List<double> result = List.filled(12, 0);

    final start = DateTime(year, 1, 1);
    final end = DateTime(year + 1, 1, 1);

    final res = await supabase
        .from('transactions')
        .select('total, created_at')
        .eq('status', 'paid')
        .filter('created_at', 'gte', start.toIso8601String())
        .filter('created_at', 'lt', end.toIso8601String());

    for (var row in res) {
      final date = DateTime.parse(row['created_at']).toLocal();
      result[date.month - 1] += (row['total'] as num).toDouble();
    }

    return result;
  }

  // ===================== BEST SELLING =====================
  Future<List<Map<String, dynamic>>> getBestSellingProducts({int limit = 5}) async {
    final res = await supabase.rpc(
      'get_best_selling_products',
      params: {'p_limit': limit},
    );

    return List<Map<String, dynamic>>.from(res);
  }

  // ===================== SEMUA TRANSAKSI =====================
  Future<List<Map<String, dynamic>>> getAllTransactions() async {
    final res = await supabase
        .from('transactions')
        .select()
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(res);
  }
}
