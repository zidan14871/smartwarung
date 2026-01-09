class CheckoutItem {
  final int productId;
  final int qty;
  final double price;

  CheckoutItem({
    required this.productId,
    required this.qty,
    required this.price,
  });

  double get subtotal => qty * price;
}
