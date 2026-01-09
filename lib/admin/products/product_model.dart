class Product {
  final int id;
  final String name;
  final double price;
  final int stock;
  final String category;
  final String? photoUrl;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    required this.category,
    this.photoUrl,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      price: double.parse(map['price'].toString()),
      stock: map['stock'],
      category: map['category'],
      photoUrl: map['photo_url'],
    );
  }
}
