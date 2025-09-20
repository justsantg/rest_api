// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/products_screen.dart';
import 'screens/product_detail_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class Routes {
  static const String home = '/';
  static const String productDetail = '/product';
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Seed color para mantener la paleta (teal)
    const seed = Colors.teal;

    final ThemeData darkTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
      scaffoldBackgroundColor: Colors.black,
      cardColor: Colors.grey[900],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey[850],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        hintStyle: TextStyle(color: Colors.white60),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          backgroundColor: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark).primary,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white70,
          side: BorderSide(color: Colors.grey[700]!),
          minimumSize: const Size(48, 48),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark).secondary,
        foregroundColor: Colors.black,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: Colors.grey[850],
        contentTextStyle: const TextStyle(color: Colors.white),
      ),
      textTheme: Typography.material2018(platform: TargetPlatform.android).white, // text claro por defecto
    );

    // Si quieres mantener tema claro también disponible, agrega ThemeData.light() como 'theme'
    // y cambia themeMode a ThemeMode.system. Aquí forzamos dark para que tu UI sea dark por defecto.
    return MaterialApp(
      title: 'DummyJSON Shop',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark, // forzar modo oscuro; cambia a ThemeMode.system si quieres respetar el sistema
      darkTheme: darkTheme,
      // initialRoute y rutas
      initialRoute: Routes.home,
      routes: {
        Routes.home: (_) => const ProductsScreen(),
      },
      // Manejo dinámico para abrir product detail con argumentos (productId)
      onGenerateRoute: (RouteSettings settings) {
        if (settings.name == Routes.productDetail) {
          final args = settings.arguments;
          if (args is int) {
            return MaterialPageRoute(
              builder: (_) => ProductDetailScreen(productId: args),
              settings: settings,
            );
          } else {
            return MaterialPageRoute(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('Error')),
                body: const Center(child: Text('Product ID inválido')),
              ),
              settings: settings,
            );
          }
        }

        // Fallback: ruta no encontrada
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('No encontrado')),
            body: const Center(child: Text('Ruta no encontrada')),
          ),
          settings: settings,
        );
      },
    );
  }
}