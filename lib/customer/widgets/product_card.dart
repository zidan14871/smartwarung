import 'package:flutter/material.dart';
import '../../admin/products/product_model.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onAdd;

  const ProductCard({
    super.key,
    required this.product,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final bool outOfStock = product.stock <= 0;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          // ================= IMAGE (FIXED HEIGHT) =================
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16),
            ),
            child: SizedBox(
              height: 120, // 🔥 FIXED HEIGHT → NO OVERFLOW
              width: double.infinity,
              child: Image.network(
                product.photoUrl ?? '',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.image, size: 40),
                ),
              ),
            ),
          ),

          // ================= CONTENT =================
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'Rp ${product.price}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 56, 53, 226),
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    outOfStock
                        ? 'Stok habis'
                        : 'Stok: ${product.stock}',
                    style: TextStyle(
                      fontSize: 12,
                      color:
                          outOfStock ? Colors.red : const Color.fromARGB(255, 0, 0, 0),
                    ),
                  ),

                  const Spacer(), // 🔥 PUSH BUTTON KE BAWAH

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: outOfStock ? null : onAdd,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: outOfStock
                            ? Colors.grey
                            : const Color(0xFF114FCC),
                        foregroundColor: Colors.white,
                        padding:
                            const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Tambah',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
