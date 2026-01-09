import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'product_model.dart';

class ProductFormPage extends StatefulWidget {
  final Product? product;

  const ProductFormPage({super.key, this.product});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final nameC = TextEditingController();
  final priceC = TextEditingController();
  final stockC = TextEditingController();
  final categoryC = TextEditingController();

  final supabase = Supabase.instance.client;
  final picker = ImagePicker();

  File? imageFile;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      nameC.text = widget.product!.name;
      priceC.text = widget.product!.price.toString();
      stockC.text = widget.product!.stock.toString();
      categoryC.text = widget.product!.category;
    }
  }

  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => imageFile = File(picked.path));
    }
  }

  Future<String?> uploadImage() async {
    if (imageFile == null) return widget.product?.photoUrl;

    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}.jpg';

    await supabase.storage
        .from('product-images')
        .upload(fileName, imageFile!);

    return supabase.storage
        .from('product-images')
        .getPublicUrl(fileName);
  }

  Future<void> saveProduct() async {
    setState(() => loading = true);

    final photoUrl = await uploadImage();

    final data = {
      'name': nameC.text,
      'price': double.parse(priceC.text),
      'stock': int.parse(stockC.text),
      'category': categoryC.text,
      'photo_url': photoUrl,
    };

    if (widget.product == null) {
      await supabase.from('products').insert(data);
    } else {
      await supabase
          .from('products')
          .update(data)
          .eq('id', widget.product!.id);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null
            ? 'Tambah Produk'
            : 'Edit Produk'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickImage,
              child: Container(
                height: 150,
                width: double.infinity,
                color: Colors.grey[200],
                child: imageFile != null
                    ? Image.file(imageFile!, fit: BoxFit.cover)
                    : widget.product?.photoUrl != null
                        ? Image.network(
                            widget.product!.photoUrl!,
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.camera_alt, size: 50),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameC,
              decoration: const InputDecoration(labelText: 'Nama Produk'),
            ),
            TextField(
              controller: priceC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga'),
            ),
            TextField(
              controller: stockC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stok'),
            ),
            TextField(
              controller: categoryC,
              decoration: const InputDecoration(labelText: 'Kategori'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : saveProduct,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('Simpan'),
            )
          ],
        ),
      ),
    );
  }
}
