import 'package:flutter/material.dart';


class PriceChip extends StatelessWidget {
  final num price;
  final num discountPct; // e.g. 12.5
  const PriceChip({Key? key, required this.price, this.discountPct = 0}) : super(key: key);


  @override
  Widget build(BuildContext context) {
    final discounted = discountPct > 0 ? (price * (1 - discountPct / 100)).toStringAsFixed(0) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (discounted != null) ...[
          Text('\$${discounted}', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('\$${price}', style: const TextStyle(fontSize: 12, decoration: TextDecoration.lineThrough, color: Colors.grey)),
        ] else
          Text('\$${price}', style: const TextStyle(fontWeight: FontWeight.bold)),
        if (discountPct > 0) Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(20)),
          child: Text('${discountPct}% OFF', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green)),
        ),
      ],
    );
  }
}