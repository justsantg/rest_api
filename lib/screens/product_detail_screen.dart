// lib/screens/product_detail_screen.dart
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config/constants.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/rating_stars.dart';
import '../widgets/price_chip.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;
  const ProductDetailScreen({Key? key, required this.productId}) : super(key: key);

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ProductService _service = ProductService();
  Product? _product;
  bool _loading = false;
  String? _error;

  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final p = await _service.fetchProductById(widget.productId);
      if (!mounted) return;
      setState(() => _product = p);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Widget _imageWidget(BuildContext context, String? url, {BoxFit fit = BoxFit.cover}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholderColor = isDark ? Colors.grey[850] : Colors.grey.shade200;
    final iconColor = isDark ? Colors.grey[400] : Colors.grey;

    if (url == null || url.trim().isEmpty) {
      return Container(
        color: placeholderColor,
        alignment: Alignment.center,
        child: Icon(Icons.image_not_supported, size: 56, color: iconColor),
      );
    }

    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: placeholderColor,
          child: const Center(child: CircularProgressIndicator.adaptive()),
        );
      },
      errorBuilder: (context, _, __) {
        return Container(
          color: placeholderColor,
          alignment: Alignment.center,
          child: Icon(Icons.broken_image, size: 56, color: iconColor),
        );
      },
    );
  }

  void _copyLinkToClipboard() {
    if (_product == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Producto no disponible para compartir')));
      return;
    }
    final link = '${AppConstants.baseUrl}${AppConstants.productById(_product!.id)}';
    Clipboard.setData(ClipboardData(text: link)).then((_) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enlace copiado al portapapeles')));
    }).catchError((_) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No se pudo copiar el enlace')));
    });
  }

  void _addToCart() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Añadido al carrito (simulado)')));
  }

  @override
  Widget build(BuildContext context) {
    // Use resizeToAvoidBottomInset true by default for keyboard handling
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        // Evita overflow con títulos largos: truncar y limitar a 1 línea
        title: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.6),
          child: Text(
            _product?.title ?? 'Detalle producto',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Copiar enlace',
            icon: const Icon(Icons.copy),
            onPressed: _product == null ? null : _copyLinkToClipboard,
          ),
        ],
      ),
      bottomNavigationBar: _product == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.only(bottom: 8, left: 8, right: 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _addToCart,
                        icon: const Icon(Icons.shopping_cart_checkout),
                        label: const Text('Agregar al carrito'),
                        style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () {
                        if (_product != null) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Filtrar por: ${_product!.category} (simulado)')));
                        }
                      },
                      child: const Icon(Icons.category),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
                    )
                  ],
                ),
              ),
            ),
      body: SafeArea(
        child: _buildBody(context, textTheme),
      ),
    );
  }

  Widget _buildBody(BuildContext context, TextTheme textTheme) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? Colors.black : Colors.white;
    final placeholderColor = isDark ? Colors.grey[900] : Colors.grey.shade100;

    if (_loading) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 56, color: Colors.red.shade400),
              const SizedBox(height: 12),
              Text('Error al cargar el producto', style: TextStyle(color: Colors.red.shade400, fontSize: 16)),
              const SizedBox(height: 8),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(onPressed: _fetch, icon: const Icon(Icons.refresh), label: const Text('Reintentar')),
            ],
          ),
        ),
      );
    }

    if (_product == null) {
      return const Center(child: Text('Producto no encontrado'));
    }

    final images = (_product!.images.isNotEmpty)
        ? _product!.images
        : (_product!.thumbnail.isNotEmpty ? [_product!.thumbnail] : []);

    // tamaño del carrusel adaptativo para evitar overflow en pantallas pequeñas
    final screenH = MediaQuery.of(context).size.height;
    final carouselHeight = min(360.0, max(280.0, screenH * 0.42));

    return SingleChildScrollView(
      // padding inferior para que el contenido no quede oculto por bottom bar
      padding: EdgeInsets.only(bottom: kBottomNavigationBarHeight + 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Carousel principal
          SizedBox(
            height: carouselHeight,
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: max(1, images.length),
                  onPageChanged: (index) {
                    if (!mounted) return;
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    final img = images.isEmpty ? null : images[index.clamp(0, images.length - 1)];
                    return Hero(
                      tag: 'product-image-${_product!.id}',
                      child: _imageWidget(context, img, fit: BoxFit.cover),
                    );
                  },
                ),

                // Page indicator (bottom-left)
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(20)),
                    child: Text('${_currentPage + 1}/${max(1, images.length)}', style: const TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),

          // Thumbnails (si hay más de 1 imagen)
          if (images.isNotEmpty && images.length > 1) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 80,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                scrollDirection: Axis.horizontal,
                itemCount: images.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final url = images[index];
                  final selected = index == _currentPage;
                  return GestureDetector(
                    onTap: () {
                      _pageController.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                      setState(() => _currentPage = index);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: selected ? 86 : 72,
                      height: selected ? 86 : 72,
                      curve: Curves.easeInOut,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: selected ? Theme.of(context).colorScheme.primary : Colors.transparent, width: 2),
                        color: placeholderColor,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: _imageWidget(context, url, fit: BoxFit.cover),
                      ),
                    ),
                  );
                },
              ),
            ),
          ] else
            const SizedBox(height: 8),

          // Details
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // El título usa Expanded para evitar overflow
                  Expanded(
                    child: Text(
                      _product!.title,
                      style: textTheme.titleLarge ?? const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PriceChip(price: _product!.price, discountPct: _product!.discountPercentage),
                ],
              ),

              const SizedBox(height: 8),
              Row(children: [
                RatingStars(rating: _product!.rating),
                const SizedBox(width: 8),
                Text('${_product!.rating} • ${_product!.stock} en stock', style: const TextStyle(fontSize: 14)),
              ]),

              const SizedBox(height: 12),
              Text(_product!.description, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 16),

              Wrap(spacing: 8, runSpacing: 8, children: [
                Chip(label: Text('Marca: ${_product!.brand}')),
                Chip(label: Text('Categoría: ${_product!.category}')),
                Chip(label: Text('SKU: ${_product!.id}')),
              ]),

              const SizedBox(height: 20),

              // Actions dentro del scroll (botón principal está en bottomNavigationBar)
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Filtrar por marca: ${_product!.brand} (simulado)')));
                    },
                    icon: const Icon(Icons.branding_watermark),
                    label: const Text('Ver más de la marca'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(160, 44)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Guardado en favoritos (simulado)')));
                    },
                    icon: const Icon(Icons.favorite_border),
                    label: const Text('Favorito'),
                    style: ElevatedButton.styleFrom(minimumSize: const Size(120, 44)),
                  )
                ],
              ),

              const SizedBox(height: 36),
            ]),
          ),
        ],
      ),
    );
  }
}