// lib/services/product_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import '../models/product.dart';

class ProductService {
  final http.Client _client;

  ProductService([http.Client? client]) : _client = client ?? http.Client();

  /// Fetch products with pagination. If [search] is provided, use /products/search?q=...
  Future<List<Product>> fetchProducts({int limit = 20, int skip = 0, String? search}) async {
    try {
      Uri uri;
      if (search != null && search.trim().isNotEmpty) {
        uri = Uri.parse('${AppConstants.baseUrl}/products/search').replace(queryParameters: {
          'q': search,
          'limit': '$limit',
          'skip': '$skip',
        });
      } else {
        uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.productsEndpoint}').replace(queryParameters: {
          'limit': '$limit',
          'skip': '$skip',
        });
      }

      final resp = await _client.get(uri);
      // DEBUG: descomenta si quieres ver la URL y status en consola
      // print('ProductService.fetchProducts -> ${uri.toString()} [${resp.statusCode}]');

      if (resp.statusCode != 200) {
        throw Exception('Error fetching products: ${resp.statusCode}');
      }

      final Map<String, dynamic> body = json.decode(resp.body) as Map<String, dynamic>;
      final List<dynamic> items = body['products'] ?? [];
      final products = items.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
      return products;
    } catch (e) {
      // print('ProductService.fetchProducts error: $e');
      rethrow;
    }
  }

  Future<Product> fetchProductById(int id) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.productById(id)}');
      final resp = await _client.get(uri);
      if (resp.statusCode != 200) {
        throw Exception('Error fetching product $id: ${resp.statusCode}');
      }
      final Map<String, dynamic> body = json.decode(resp.body) as Map<String, dynamic>;
      return Product.fromJson(body);
    } catch (e) {
      rethrow;
    }
  }
}
