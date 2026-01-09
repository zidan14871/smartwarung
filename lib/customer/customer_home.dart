import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../auth/login_page.dart';
import 'product_catalog_page.dart';
import 'cart_page.dart';
import 'models/cart_item.dart';
import 'transaction_history_page.dart';

class CustomerHome extends StatefulWidget {
  const CustomerHome({super.key});

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  final List<CartItem> cart = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF114FCC),
        title: const Text(
          'SmartWarung',
          style: TextStyle(
            color: Colors.white, // ⚪ teks putih
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          // ✅ Riwayat & Status Transaksi
          IconButton(
            tooltip: 'Riwayat Transaksi',
            icon: const Icon(Icons.receipt_long),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TransactionHistoryPage(),
                ),
              );
            },
          ),

          // ✅ Logout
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
        iconTheme: const IconThemeData(color: Color.fromARGB(255, 219, 219, 219)),
      ),

      // 📦 Katalog Produk
      body: ProductCatalogPage(cart: cart),

      // 🛒 SATU-SATUNYA KERANJANG
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF114FCC),
        tooltip: 'Keranjang',
        child: const Icon(color: Color.fromARGB(255, 216, 216, 216),Icons.shopping_cart),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CartPage(cart: cart),
            ),
          );
        },
      ),
    );
  }
}
