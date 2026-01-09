import 'package:flutter/material.dart';

class BestSellingItem extends StatelessWidget {
  final int rank;
  final String name;
  final String photoUrl;
  final int totalQty;

  const BestSellingItem({
    super.key,
    required this.rank,
    required this.name,
    required this.photoUrl,
    required this.totalQty,
  });

  Color get rankColor {
    switch (rank) {
      case 1:
        return Colors.amber;
      case 2:
        return Colors.grey;
      case 3:
        return Colors.brown;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          radius: 25,
          backgroundImage: photoUrl.isNotEmpty ? NetworkImage(photoUrl) : null,
          child: photoUrl.isEmpty
              ? const Icon(Icons.image_not_supported, size: 22)
              : null,
        ),
        title: Text(
          "$rank. $name",
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text("Terjual: $totalQty pcs"),
        trailing: Icon(Icons.emoji_events, color: rankColor),
      ),
    );
  }
}
