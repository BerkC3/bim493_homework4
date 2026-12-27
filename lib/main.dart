import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/product_repository.dart';
import 'data/sqflite_product_repository.dart';
import 'providers/product_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ProductApp(repository: SqfliteProductRepository()));
}

class ProductApp extends StatelessWidget {
  const ProductApp({super.key, required this.repository});

  final ProductRepository repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProductProvider(repository)..load(),
      child: MaterialApp(
        title: 'Product Lookup',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.teal),
        home: const HomeScreen(),
      ),
    );
  }
}
