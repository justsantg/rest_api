class AppConstants {
  static const String baseUrl = 'https://dummyjson.com';

  static const String productsEndpoint = '/products';
  static const String usersEndpoint = '/users';
  static const String postsEndpoint = '/posts';

  static String productById(int id) => '/products/$id';
  static String userById(int id) => '/users/$id';
  static String postById(int id) => '/posts/$id';

// Ejemplos con query (si los necesitas como constantes)
// Lista de productos con límite y paginación: /products?limit=10&skip=0
// Búsqueda: /products/search?q=phone
}
