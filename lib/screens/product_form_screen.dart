import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/product_repository.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';
import '../utils/validators.dart';
import '../widgets/product_views.dart';

/// Used for both adding and editing. Pops with true when something was saved.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product, this.initialBarcode = ''});

  /// The product to edit, or null to add a new one.
  final Product? product;

  /// Carries the searched barcode over when it was not found.
  final String initialBarcode;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _barcode;
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _unitPrice;
  late final TextEditingController _taxRate;
  late final TextEditingController _stock;

  bool _isSaving = false;
  String? _duplicateBarcode;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _barcode = TextEditingController(
      text: product?.barcodeNo ?? widget.initialBarcode,
    );
    _name = TextEditingController(text: product?.productName);
    _category = TextEditingController(text: product?.category);
    _unitPrice = TextEditingController(
      text: product?.unitPrice.toStringAsFixed(2),
    );
    _taxRate = TextEditingController(text: '${product?.taxRate ?? 20}');
    _stock = TextEditingController(text: product?.stockInfo?.toString());
  }

  @override
  void dispose() {
    _barcode.dispose();
    _name.dispose();
    _category.dispose();
    _unitPrice.dispose();
    _taxRate.dispose();
    _stock.dispose();
    super.dispose();
  }

  String? _validateBarcode(String? value) {
    final error = Validators.barcode(value);
    if (error != null) return error;
    if (value!.trim() == _duplicateBarcode) {
      return 'This barcode already exists';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final unitPrice = Validators.parsePrice(_unitPrice.text)!;
    final taxRate = Validators.parseInteger(_taxRate.text)!;
    final product = Product(
      barcodeNo: _barcode.text.trim(),
      productName: _name.text.trim(),
      category: _category.text.trim(),
      unitPrice: unitPrice,
      taxRate: taxRate,
      price: Product.calculatePrice(unitPrice, taxRate),
      stockInfo: Validators.parseInteger(_stock.text),
    );

    setState(() => _isSaving = true);
    final provider = context.read<ProductProvider>();
    try {
      if (_isEditing) {
        await provider.update(product);
      } else {
        await provider.add(product);
      }
      if (mounted) Navigator.pop(context, true);
    } on DuplicateBarcodeException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _duplicateBarcode = e.barcodeNo;
      });
      _formKey.currentState!.validate();
    } catch (e) {
      debugPrint('Could not save product: $e');
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product could not be saved')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Product' : 'Add Product')),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _field(
                      controller: _barcode,
                      label: 'Barcode',
                      // The barcode is the primary key, so it stays fixed.
                      enabled: !_isEditing,
                      validator: _validateBarcode,
                    ),
                    _field(
                      controller: _name,
                      label: 'Product name',
                      validator: (v) =>
                          Validators.requiredText(v, 'Product name'),
                    ),
                    _field(
                      controller: _category,
                      label: 'Category',
                      validator: (v) => Validators.requiredText(v, 'Category'),
                    ),
                    _field(
                      controller: _unitPrice,
                      label: 'Unit price (TL, without tax)',
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: Validators.unitPrice,
                    ),
                    _field(
                      controller: _taxRate,
                      label: 'Tax rate (%)',
                      keyboardType: TextInputType.number,
                      validator: Validators.taxRate,
                    ),
                    _field(
                      controller: _stock,
                      label: 'Stock (optional)',
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                      ),
                      validator: Validators.stock,
                    ),
                    ListenableBuilder(
                      listenable: Listenable.merge([_unitPrice, _taxRate]),
                      builder: (context, _) => Text(
                        'Price with tax: ${_pricePreview()}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isSaving
                                ? null
                                : () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: _isSaving ? null : _save,
                            child: const Text('Save'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _pricePreview() {
    if (Validators.unitPrice(_unitPrice.text) != null ||
        Validators.taxRate(_taxRate.text) != null) {
      return '-';
    }
    return formatPrice(
      Product.calculatePrice(
        Validators.parsePrice(_unitPrice.text)!,
        Validators.parseInteger(_taxRate.text)!,
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required FormFieldValidator<String> validator,
    TextInputType? keyboardType,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        textInputAction: TextInputAction.next,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }
}
