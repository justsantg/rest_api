// lib/widgets/product_card.dart
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../widgets/rating_stars.dart';
import '../widgets/price_chip.dart';
import '../screens/product_detail_screen.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductCard({Key? key, required this.product, this.onTap}) : super(key: key);

  String get _imageToShow {
    if (product.thumbnail.isNotEmpty) return product.thumbnail;
    if (product.images.isNotEmpty) return product.images.first;
    return '';
  }

  void _defaultOpenDetail(BuildContext context) {
    Navigator.push<Product?>(
      context,
      MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: product.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _imageToShow;
    final theme = Theme.of(context);
    final titleStyle = theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600);
    final brandStyle = theme.textTheme.bodySmall;
    final captionStyle = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.6));

    return Material(
      elevation: 1,
      borderRadius: BorderRadius.circular(12),
      color: theme.cardColor,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap ?? () => _defaultOpenDetail(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image area (fixed aspect ratio so layout is well-defined)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Hero(
                  tag: 'product-image-${product.id}',
                  child: Semantics(
                    label: product.title,
                    image: true,
                    child: Container(
                      color: Colors.grey.shade100,
                      child: imageUrl.isEmpty
                          ? const Center(
                        child: Icon(Icons.image_not_supported, size: 48, color: Colors.grey),
                      )
                          : Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return const Center(child: CircularProgressIndicator());
                        },
                        errorBuilder: (context, _, __) {
                          return const Center(child: Icon(Icons.broken_image, size: 48, color: Colors.grey));
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Content area
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 10.0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // Title
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
                const SizedBox(height: 6),

                // Brand
                Text(
                  product.brand,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: brandStyle,
                ),
                const SizedBox(height: 8),

                // Rating + price
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Rating block
                    Row(children: [
                      RatingStars(rating: product.rating, size: 14),
                      const SizedBox(width: 6),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: captionStyle,
                      ),
                    ]),

                    // Price chip
                    PriceChip(price: product.price, discountPct: product.discountPercentage),
                  ],
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
