// lib/screens/products_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({Key? key}) : super(key: key);

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final ProductService _service = ProductService();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  final List<Product> _products = [];
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  int _limit = 20;
  int _skip = 0;
  bool _hasMore = true;
  String? _query;

  Timer? _debounce;

  // UI state
  bool _isGrid = true;
  String _sortBy = 'Relevancia';
  bool _onlyInStock = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);
    _fetchInitial();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final q = _searchController.text.trim();
      if (q.isEmpty && _query == null) return;
      if (q.isNotEmpty && q == _query) return;
      _query = q.isEmpty ? null : q;
      _fetchInitial();
    });
  }

  Future<void> _fetchInitial() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
      _skip = 0;
      _hasMore = true;
    });

    try {
      final items = await _service.fetchProducts(limit: _limit, skip: _skip, search: _query);
      if (!mounted) return;
      _products.clear();
      _products.addAll(items);
      setState(() {
        _hasMore = items.length >= _limit;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _fetchMore() async {
    if (!_hasMore || _loadingMore || _loading) return;
    if (!mounted) return;
    setState(() => _loadingMore = true);
    try {
      _skip += _limit;
      final items = await _service.fetchProducts(limit: _limit, skip: _skip, search: _query);
      if (!mounted) return;
      _products.addAll(items);
      setState(() => _hasMore = items.length >= _limit);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error cargando más: $e')));
    } finally {
      if (!mounted) return;
      setState(() => _loadingMore = false);
    }
  }

  void _onScroll() {
    const threshold = 300.0;
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final current = _scrollController.position.pixels;
    if (maxScroll - current <= threshold) {
      _fetchMore();
    }
  }

  void _toggleView() {
    setState(() => _isGrid = !_isGrid);
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        String tempSort = _sortBy;
        bool tempOnlyInStock = _onlyInStock;
        return StatefulBuilder(builder: (context, setModalState) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(height: 6, width: 48, decoration: BoxDecoration(color: Colors.grey[700], borderRadius: BorderRadius.circular(3))),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Filtros', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _sortBy = 'Relevancia';
                          _onlyInStock = false;
                        });
                        Navigator.pop(context);
                        _fetchInitial();
                      },
                      child: const Text('Limpiar', style: TextStyle(color: Colors.white70)),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                ListTile(
                  title: const Text('Ordenar por', style: TextStyle(color: Colors.white70)),
                  subtitle: Text(tempSort, style: const TextStyle(color: Colors.white54)),
                  trailing: PopupMenuButton<String>(
                    color: Colors.grey[850],
                    onSelected: (v) => setModalState(() => tempSort = v),
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'Relevancia', child: Text('Relevancia')),
                      PopupMenuItem(value: 'Precio: menor a mayor', child: Text('Precio: menor a mayor')),
                      PopupMenuItem(value: 'Precio: mayor a menor', child: Text('Precio: mayor a menor')),
                    ],
                    child: const Icon(Icons.sort, color: Colors.white70),
                  ),
                ),
                SwitchListTile(
                  value: tempOnlyInStock,
                  onChanged: (v) => setModalState(() => tempOnlyInStock = v),
                  title: const Text('Solo disponibles', style: TextStyle(color: Colors.white70)),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.grey[700]!)),
                        child: const Text('Cancelar', style: TextStyle(color: Colors.white70)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _sortBy = tempSort;
                            _onlyInStock = tempOnlyInStock;
                          });
                          Navigator.pop(context);
                          _fetchInitial();
                        },
                        child: const Text('Aplicar'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          );
        });
      },
    );
  }

  Widget _skeletonCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(children: [
          Expanded(child: Container(decoration: BoxDecoration(color: Colors.grey[800], borderRadius: BorderRadius.circular(8)))),
          const SizedBox(height: 8),
          Container(height: 12, color: Colors.grey[800]),
          const SizedBox(height: 6),
          Container(height: 10, width: 80, color: Colors.grey[800]),
        ]),
      ),
    );
  }

  Widget _wrapProductCard(Product p) {
    // Envuelve la ProductCard con un Material/Container oscuro para evitar que se vea blanca
    final cardColor = Colors.grey[900];
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ProductCard(
          product: p,
          onTap: () async {
            await Navigator.push<Product?>(
              context,
              MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p.id)),
            );
          },
        ),
      ),
    );
  }

  Widget _scrollableContent() {
    if (_loading && _products.isEmpty) {
      return GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _isGrid ? 2 : 1,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: _isGrid ? 0.68 : 4.0,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => _skeletonCard(),
      );
    }

    if (_error != null && _products.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        children: [
          Icon(Icons.error_outline, size: 72, color: Colors.red.shade400),
          const SizedBox(height: 12),
          Text('Error al cargar productos', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, color: Colors.red.shade400)),
          const SizedBox(height: 8),
          Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          Center(child: ElevatedButton.icon(onPressed: _fetchInitial, icon: const Icon(Icons.refresh), label: const Text('Reintentar'))),
        ],
      );
    }

    if (_products.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        children: [
          Icon(Icons.search_off, size: 72, color: Colors.grey.shade600),
          const SizedBox(height: 12),
          Text(
            _query == null || _query!.isEmpty ? 'No hay productos disponibles' : 'No se encontraron resultados para "${_query!}"',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade300),
          ),
          const SizedBox(height: 16),
          Center(child: ElevatedButton.icon(onPressed: _fetchInitial, icon: const Icon(Icons.refresh), label: const Text('Reintentar'))),
        ],
      );
    }

    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final crossAxisCount = _isGrid ? (width >= 1000 ? 4 : (width >= 700 ? 3 : 2)) : 1;

      if (_isGrid) {
        return GridView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          itemCount: _products.length + (_loadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= _products.length) {
              return const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()));
            }
            final p = _products[index];
            return _wrapProductCard(p);
          },
        );
      } else {
        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemCount: _products.length + (_loadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= _products.length) {
              return const Center(child: Padding(padding: EdgeInsets.all(12.0), child: CircularProgressIndicator()));
            }
            final p = _products[index];
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Material(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    await Navigator.push<Product?>(
                      context,
                      MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: p.id)),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Container(width: 100, height: 80, decoration: BoxDecoration(color: Colors.grey[800], borderRadius: BorderRadius.circular(8))),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 6),
                              Text('\$${p.price}', style: TextStyle(color: Colors.greenAccent.shade400, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(p.category ?? '', style: const TextStyle(color: Colors.white70)),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.white54),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Dark palette
    final bg = Colors.black;
    final cardColor = Colors.grey[900];
    final inputFill = Colors.grey[850];

    return Scaffold(
      backgroundColor: bg,
      resizeToAvoidBottomInset: true, // permite que el layout se ajuste cuando aparece el teclado
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: const Text('Productos', style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Cambiar vista',
            onPressed: _toggleView,
            icon: Icon(_isGrid ? Icons.view_list : Icons.grid_view),
          ),
          IconButton(
            tooltip: 'Filtros',
            onPressed: _openFilterSheet,
            icon: const Icon(Icons.filter_list),
          ),
        ],
      ),
      body: SafeArea( // evita que contenido choque con barras/status/teclado
        child: Column(
          children: [
            // Search + stats
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _searchController,
                      builder: (context, value, child) {
                        return TextField(
                          controller: _searchController,
                          style: const TextStyle(color: Colors.white),
                          textInputAction: TextInputAction.search,
                          maxLines: 1,
                          onSubmitted: (_) {
                            final q = _searchController.text.trim();
                            _query = q.isEmpty ? null : q;
                            _fetchInitial();
                          },
                          decoration: InputDecoration(
                            hintText: 'Buscar productos (ej. phone, chair)',
                            hintStyle: TextStyle(color: Colors.white60),
                            prefixIcon: const Icon(Icons.search, color: Colors.white70),
                            suffixIcon: value.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, color: Colors.white70),
                                    onPressed: () {
                                      _searchController.clear();
                                      _query = null;
                                      _fetchInitial();
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: inputFill,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                            isDense: true,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Botón adaptativo para evitar overflow en ancho/alto
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 64, maxWidth: 130, minHeight: 44),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: cardColor, padding: const EdgeInsets.symmetric(horizontal: 8)),
                      onPressed: _fetchInitial,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.refresh, size: 18),
                            SizedBox(width: 6),
                            Text('Refrescar', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Count + small hint
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6),
              child: Row(
                children: [
                  Text('${_products.length} productos', style: const TextStyle(color: Colors.white70)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _query == null || _query!.isEmpty ? 'Mostrando recomendaciones' : 'Resultados para "${_query!}"',
                      style: const TextStyle(color: Colors.white38, fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            // Body (expandable)
            Expanded(
              child: RefreshIndicator(
                color: Colors.greenAccent.shade400,
                onRefresh: _fetchInitial,
                child: Stack(
                  children: [
                    _scrollableContent(),
                    if (_loading && _products.isNotEmpty)
                      Positioned.fill(
                        child: AnimatedOpacity(
                          opacity: 0.8,
                          duration: const Duration(milliseconds: 300),
                          child: Container(
                            color: Colors.black54,
                            child: const Center(child: CircularProgressIndicator()),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _products.isNotEmpty
          ? FloatingActionButton(
              backgroundColor: Colors.greenAccent.shade400,
              child: const Icon(Icons.arrow_upward, color: Colors.black),
              onPressed: () {
                _scrollController.animateTo(0, duration: const Duration(milliseconds: 500), curve: Curves.easeOut);
              },
              tooltip: 'Ir arriba',
            )
          : null,
    );
  }
}