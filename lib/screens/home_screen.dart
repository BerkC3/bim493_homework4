import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../widgets/product_views.dart';
import 'product_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _tableBreakpoint = 840.0;

  final _barcode = TextEditingController();

  @override
  void dispose() {
    _barcode.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _search() async {
    final barcode = _barcode.text.trim();
    if (barcode.isEmpty) {
      _showMessage('Enter a barcode to search');
      return;
    }
    FocusScope.of(context).unfocus();

    final bool found;
    try {
      found = await context.read<ProductProvider>().search(barcode);
    } catch (e) {
      debugPrint('Search failed: $e');
      if (mounted) _showMessage('Search failed, please try again');
      return;
    }
    if (found || !mounted) return;

    final shouldAdd = await _confirm(
      title: 'Product not found',
      message: 'Product not found. Would you like to add a new product?',
      action: 'Add product',
    );
    if (shouldAdd && mounted) await _openForm(initialBarcode: barcode);
  }

  void _showAll() {
    _barcode.clear();
    context.read<ProductProvider>().clearSearch();
  }

  Future<void> _openForm({Product? product, String initialBarcode = ''}) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(
          product: product,
          initialBarcode: initialBarcode,
        ),
      ),
    );
    if (saved != true || !mounted) return;
    if (product == null) _barcode.clear();
    _showMessage(product == null ? 'Product added' : 'Product updated');
  }

  Future<void> _delete(Product product) async {
    final confirmed = await _confirm(
      title: 'Delete product',
      message: 'Delete "${product.productName}" (${product.barcodeNo})?',
      action: 'Delete',
    );
    if (!confirmed || !mounted) return;
    try {
      await context.read<ProductProvider>().delete(product.barcodeNo);
      if (!mounted) return;
      _barcode.clear();
      _showMessage('Product deleted');
    } catch (e) {
      debugPrint('Delete failed: $e');
      if (mounted) _showMessage('Product could not be deleted');
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product Lookup')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Add product'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(padding: const EdgeInsets.all(16), child: _searchBar()),
            Expanded(child: _content(context.watch<ProductProvider>())),
          ],
        ),
      ),
    );
  }

  Widget _searchBar() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _barcode,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: const InputDecoration(
              labelText: 'Barcode',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.icon(
          onPressed: _search,
          icon: const Icon(Icons.search),
          label: const Text('Search'),
        ),
      ],
    );
  }

  Widget _content(ProductProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.hasError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Products could not be loaded'),
            TextButton(
              onPressed: provider.load,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    final products = provider.products;
    if (products.isEmpty) {
      return const Center(child: Text('No products yet. Add the first one.'));
    }

    return Column(
      children: [
        if (provider.isFiltered)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                const Expanded(child: Text('Showing the search result')),
                TextButton(onPressed: _showAll, child: const Text('Show all')),
              ],
            ),
          ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) =>
                constraints.maxWidth >= _tableBreakpoint
                ? ProductDataTable(
                    products: products,
                    onEdit: (product) => _openForm(product: product),
                    onDelete: _delete,
                  )
                : ProductCardList(
                    products: products,
                    onEdit: (product) => _openForm(product: product),
                    onDelete: _delete,
                  ),
          ),
        ),
      ],
    );
  }
}
