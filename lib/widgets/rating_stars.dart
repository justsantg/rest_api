import 'package:flutter/material.dart';


class RatingStars extends StatelessWidget {
  final num rating; // ex: 4.5
  final double size;
  const RatingStars({Key? key, required this.rating, this.size = 16}) : super(key: key);


  @override
  Widget build(BuildContext context) {
    final full = rating.floor();
    final half = (rating - full) >= 0.5;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        if (i < full) return Icon(Icons.star, size: size, color: Colors.amber);
        if (i == full && half) return Icon(Icons.star_half, size: size, color: Colors.amber);
        return Icon(Icons.star_border, size: size, color: Colors.amber);
      }),
    );
  }
}