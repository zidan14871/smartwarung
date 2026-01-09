import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/login_page.dart';
import 'services/admin_service.dart';
import 'services/report_service.dart';

import 'widgets/summary_card.dart';
import 'widgets/menu_card.dart';
import 'widgets/best_selling_item.dart';
import 'widgets/trend_chart_widget.dart';

import 'products/product_list_page.dart';
import 'transaction_verify_page.dart';
import 'stock/stock_page.dart';
import 'reports/report_chart_page.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  final adminService = AdminService();
  final reportService = ReportService();

  late Future<int> totalProducts;
  late Future<int> totalTransactions;
  late Future<double> totalRevenue;
  late Future<List<Map<String, dynamic>>> bestSelling;

  @override
  void initState() {
    super.initState();
    totalProducts = adminService.getTotalProducts();
    totalTransactions = adminService.getTotalTransactions();
    totalRevenue = adminService.getTotalRevenue();
    bestSelling = reportService.getBestSellingProducts(limit: 5);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF114FCC),
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (!mounted) return;

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: Padding(
        padding: const EdgeInsets.all(10),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ================= SUMMARY =================
              FutureBuilder<List<dynamic>>(
                future: Future.wait([
                  totalProducts,
                  totalTransactions,
                  totalRevenue,
                ]),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final data = snapshot.data!;

                  return Column(
                    children: [
                      SummaryCard(
                        title: 'Total Produk',
                        value: data[0].toString(),
                        icon: Icons.inventory_2,
                        color: Colors.blue,
                      ),
                      SummaryCard(
                        title: 'Total Transaksi',
                        value: data[1].toString(),
                        icon: Icons.receipt_long,
                        color: Colors.orange,
                      ),
                      SummaryCard(
                        title: 'Total Pendapatan',
                        value: 'Rp ${data[2].toStringAsFixed(0)}',
                        icon: Icons.attach_money,
                        color: Colors.green,
                      ),

                      const SizedBox(height: 16),

                      // ================= TREND CHART =================
                      const TrendChartWidget(),
                      const SizedBox(height: 16),

                      // ================= BEST SELLING =================
                      Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Best Selling Products",
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 12),

                              FutureBuilder<List<Map<String, dynamic>>>(
                                future: bestSelling,
                                builder: (context, snap2) {
                                  if (!snap2.hasData) {
                                    return const Padding(
                                      padding: EdgeInsets.all(20),
                                      child: Center(child: CircularProgressIndicator()),
                                    );
                                  }

                                  final items = snap2.data!;

                                  if (items.isEmpty) {
                                    return const Text("Belum ada transaksi");
                                  }

                                  return Column(
                                    children: List.generate(items.length, (i) {
                                      final item = items[i];
                                      return BestSellingItem(
                                        rank: i + 1,
                                        name: item['name'],
                                        photoUrl: item['photo_url'] ?? '',
                                        totalQty: item['total_qty'],
                                      );
                                    }),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),

              // ================= MENU =================
              const Text(
                'Menu Admin',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),

              const SizedBox(height: 12),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  MenuCard(
                    title: 'Kelola Produk',
                    icon: Icons.shopping_bag,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProductListPage()),
                    ),
                  ),
                  MenuCard(
                    title: 'Verifikasi Transaksi',
                    icon: Icons.verified,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TransactionVerifyPage()),
                    ),
                  ),
                  MenuCard(
                    title: 'Stok Barang',
                    icon: Icons.storage,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const StockPage()),
                    ),
                  ),
                  MenuCard(
                    title: 'Laporan',
                    icon: Icons.bar_chart,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ReportChartPage()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
