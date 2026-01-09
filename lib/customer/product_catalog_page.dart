import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../customer/widgets/product_card.dart';
import '../../admin/products/product_model.dart';
import 'models/cart_item.dart';

class ProductCatalogPage extends StatefulWidget {
  final List<CartItem> cart;

  const ProductCatalogPage({
    super.key,
    required this.cart,
  });

  @override
  State<ProductCatalogPage> createState() =>
      _ProductCatalogPageState();
}

class _ProductCatalogPageState extends State<ProductCatalogPage> {
  final supabase = Supabase.instance.client;
  String search = '';

  void addToCart(Product product) {
    final index = widget.cart
        .indexWhere((e) => e.product.id == product.id);

    setState(() {
      if (index >= 0) {
        widget.cart[index].qty++;
      } else {
        widget.cart.add(CartItem(product: product));
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} ditambahkan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // 🔍 SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari produk...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onChanged: (v) =>
                  setState(() => search = v.toLowerCase()),
            ),
          ),

          // 📦 PRODUCT GRID (REALTIME)
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: supabase
                  .from('products')
                  .stream(primaryKey: ['id'])
                  .order('id'),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final products = snapshot.data!
                    .map((e) => Product.fromMap(e))
                    .where(
                      (p) => p.name
                          .toLowerCase()
                          .contains(search),
                    )
                    .toList();

                if (products.isEmpty) {
                  return const Center(
                    child: Text('Produk tidak tersedia'),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.64,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ProductCard(
                      product: product,
                      onAdd: () => addToCart(product),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
