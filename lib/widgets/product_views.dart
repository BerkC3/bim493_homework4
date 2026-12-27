import 'package:material_ui/material_ui.dart';

import '../models/product.dart';

String formatPrice(double value) => '${value.toStringAsFixed(2)} TL';

String formatStock(int? stock) => stock == null ? 'Not specified' : '$stock';

typedef ProductCallback = void Function(Product product);

/// Phone layout: one card per product.
class ProductCardList extends StatelessWidget {
  const ProductCardList({
    super.key,
    required this.products,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Product> products;
  final ProductCallback onEdit;
  final ProductCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      // Leaves room for the floating button under the last card.
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
      itemCount: products.length,
      itemBuilder: (context, index) => _card(context, products[index]),
    );
  }

  Widget _card(BuildContext context, Product product) {
    final text = Theme.of(context).textTheme;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(product.productName, style: text.titleMedium),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    formatPrice(product.price),
                    style: text.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${product.barcodeNo}  |  ${product.category}',
              style: text.bodyMedium?.copyWith(color: muted),
            ),
            Text(
              'Unit ${formatPrice(product.unitPrice)} + ${product.taxRate}% tax',
              style: text.bodyMedium?.copyWith(color: muted),
            ),
            Row(
              children: [
                Expanded(
                  child: Text('Stock: ${formatStock(product.stockInfo)}'),
                ),
                _RowActions(
                  product: product,
                  onEdit: onEdit,
                  onDelete: onDelete,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Tablet and landscape layout: all columns of the table side by side.
class ProductDataTable extends StatelessWidget {
  const ProductDataTable({
    super.key,
    required this.products,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Product> products;
  final ProductCallback onEdit;
  final ProductCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 88),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              columnSpacing: 24,
              columns: const [
                DataColumn(label: Text('Barcode')),
                DataColumn(label: Text('Product')),
                DataColumn(label: Text('Category')),
                DataColumn(label: Text('Unit price'), numeric: true),
                DataColumn(label: Text('Tax'), numeric: true),
                DataColumn(label: Text('Price'), numeric: true),
                DataColumn(label: Text('Stock'), numeric: true),
                DataColumn(label: Text('Actions')),
              ],
              rows: [for (final product in products) _row(product)],
            ),
          ),
        ),
      ),
    );
  }

  DataRow _row(Product product) => DataRow(
    key: ValueKey(product.barcodeNo),
    cells: [
      DataCell(Text(product.barcodeNo)),
      DataCell(_limited(product.productName)),
      DataCell(_limited(product.category)),
      DataCell(Text(formatPrice(product.unitPrice))),
      DataCell(Text('${product.taxRate}%')),
      DataCell(Text(formatPrice(product.price))),
      DataCell(Text(formatStock(product.stockInfo))),
      DataCell(
        _RowActions(product: product, onEdit: onEdit, onDelete: onDelete),
      ),
    ],
  );

  Widget _limited(String value) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 220),
    child: Text(value, overflow: TextOverflow.ellipsis),
  );
}

class _RowActions extends StatelessWidget {
  const _RowActions({
    required this.product,
    required this.onEdit,
    required this.onDelete,
  });

  final Product product;
  final ProductCallback onEdit;
  final ProductCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Edit',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => onEdit(product),
        ),
        IconButton(
          tooltip: 'Delete',
          icon: const Icon(Icons.delete_outline),
          color: Theme.of(context).colorScheme.error,
          onPressed: () => onDelete(product),
        ),
      ],
    );
  }
}
