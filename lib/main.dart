import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/app_database.dart';
import 'data/product_dao.dart';
import 'providers/product_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(BarcodeStoreApp(dao: ProductDao(AppDatabase())));
}

class BarcodeStoreApp extends StatelessWidget {
  const BarcodeStoreApp({super.key, required this.dao});

  final ProductDao dao;

  @override
  Widget build(BuildContext context) {
    // The provider is above MaterialApp, so every screen can reach it.
    return ChangeNotifierProvider(
      create: (_) => ProductProvider(dao)..loadProducts(),
      child: MaterialApp(
        title: 'Barcode Store',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
