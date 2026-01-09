import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models/cart_item.dart';

class CheckoutPage extends StatefulWidget {
  final List<CartItem> cart;

  const CheckoutPage({super.key, required this.cart});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final supabase = Supabase.instance.client;

  String paymentMethod = 'Cash';
  File? proofImage;
  bool loading = false;

  double get total =>
      widget.cart.fold(0, (sum, e) => sum + e.subtotal);

  Future<void> pickProof() async {
    final picked =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => proofImage = File(picked.path));
    }
  }

  Future<String?> uploadProof() async {
    if (proofImage == null) return null;

    final bytes = await proofImage!.readAsBytes();
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}.jpg';

    await supabase.storage
        .from('payment-proofs')
        .uploadBinary(fileName, bytes);

    return supabase.storage
        .from('payment-proofs')
        .getPublicUrl(fileName);
  }

  Future<void> reduceStock() async {
    for (final item in widget.cart) {
      await supabase
          .from('products')
          .update({
            'stock': item.product.stock - item.qty,
          })
          .eq('id', item.product.id);
    }
  }

  Future<void> submitOrder() async {
    if (loading) return;
    setState(() => loading = true);

    try {
      final userId = supabase.auth.currentUser!.id;
      final proofUrl = await uploadProof();

      final trx = await supabase
          .from('transactions')
          .insert({
            'user_id': userId,
            'total': total,
            'payment_method': paymentMethod,
            'payment_proof': proofUrl,
            'status': 'pending',
          })
          .select()
          .single();

      final items = widget.cart.map((item) {
        return {
          'transaction_id': trx['id'],
          'product_id': item.product.id,
          'qty': item.qty,
          'price': item.product.price,
          'subtotal': item.subtotal,
        };
      }).toList();

      await supabase.from('transaction_items').insert(items);
      await reduceStock();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pesanan berhasil, menunggu verifikasi'),
        ),
      );

      Navigator.popUntil(context, (r) => r.isFirst);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Checkout gagal: $e')),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text('Checkout'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ================= TOTAL =================
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Pembayaran',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Rp $total',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ================= PAYMENT METHOD =================
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: DropdownButtonFormField<String>(
                        value: paymentMethod,
                        items: const [
                          DropdownMenuItem(
                              value: 'Cash', child: Text('Cash')),
                          DropdownMenuItem(
                              value: 'Transfer',
                              child: Text('Transfer')),
                          DropdownMenuItem(
                              value: 'E-Wallet',
                              child: Text('E-Wallet')),
                        ],
                        onChanged: (v) =>
                            setState(() => paymentMethod = v!),
                        decoration: const InputDecoration(
                          labelText: 'Metode Pembayaran',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ================= PAYMENT PROOF =================
                  if (paymentMethod != 'Cash')
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Bukti Pembayaran',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                ElevatedButton.icon(
                                  onPressed: pickProof,
                                  icon: const Icon(Icons.upload),
                                  label: const Text('Upload Bukti'),
                                ),
                                const SizedBox(width: 12),
                                if (proofImage != null)
                                  ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    child: Image.file(
                                      proofImage!,
                                      height: 80,
                                      width: 80,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ================= CONFIRM BUTTON =================
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: loading ? null : submitOrder,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: loading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Konfirmasi Pesanan',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
