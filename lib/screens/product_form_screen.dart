import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/product_dao.dart';
import '../models/product.dart';
import '../providers/product_provider.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';

/// Add and edit form. It edits [product], or adds a new one if that is null.
/// Closes with `true` after a successful save.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product, this.initialBarcode});

  final Product? product;

  /// Fills in the barcode when the form is opened from a failed search.
  final String? initialBarcode;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _barcodeController;
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _unitPriceController;
  late final TextEditingController _taxRateController;
  late final TextEditingController _stockController;

  bool _isSaving = false;

  /// Set when the database rejects a barcode, so the field can show why.
  String? _duplicateBarcode;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _barcodeController = TextEditingController(
      text: product?.barcodeNo ?? widget.initialBarcode ?? '',
    );
    _nameController = TextEditingController(text: product?.productName ?? '');
    _categoryController = TextEditingController(text: product?.category ?? '');
    _unitPriceController = TextEditingController(
      text: product?.unitPrice.toStringAsFixed(2) ?? '',
    );
    _taxRateController = TextEditingController(
      text: product?.taxRate.toString() ?? '',
    );
    _stockController = TextEditingController(
      text: product?.stockInfo?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _nameController.dispose();
    _categoryController.dispose();
    _unitPriceController.dispose();
    _taxRateController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  String? _validateBarcode(String? value) {
    final error = Validators.barcode(value);
    if (error != null) return error;
    if (value!.trim() == _duplicateBarcode) {
      return 'A product with this barcode already exists';
    }
    return null;
  }

  /// The calculated price, or "-" until both inputs are valid.
  String get _pricePreview {
    final unitPriceText = _unitPriceController.text;
    final taxRateText = _taxRateController.text;
    if (Validators.unitPrice(unitPriceText) != null ||
        Validators.taxRate(taxRateText) != null) {
      return '-';
    }
    return formatMoney(
      Product.calculatePrice(
        Validators.parsePrice(unitPriceText)!,
        int.parse(taxRateText.trim()),
      ),
    );
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    final stockText = _stockController.text.trim();
    final product = Product.withTax(
      barcodeNo: _barcodeController.text.trim(),
      productName: _nameController.text.trim(),
      category: _categoryController.text.trim(),
      unitPrice: Validators.parsePrice(_unitPriceController.text)!,
      taxRate: int.parse(_taxRateController.text.trim()),
      stockInfo: stockText.isEmpty ? null : int.parse(stockText),
    );

    setState(() => _isSaving = true);
    final provider = context.read<ProductProvider>();
    try {
      if (_isEditing) {
        await provider.updateProduct(product);
      } else {
        await provider.addProduct(product);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on DuplicateBarcodeException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _duplicateBarcode = error.barcodeNo;
      });
      _formKey.currentState!.validate();
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The product could not be saved.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit product' : 'Add product')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              // Keeps the form readable on tablets and wide windows.
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _buildFields(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label, {String? helperText}) {
    return InputDecoration(
      labelText: label,
      helperText: helperText,
      border: const OutlineInputBorder(),
      errorMaxLines: 2,
    );
  }

  List<Widget> _buildFields() {
    const gap = SizedBox(height: 16);
    return [
      TextFormField(
        key: const Key('barcodeField'),
        controller: _barcodeController,
        // The barcode is the primary key, so it cannot change later.
        enabled: !_isEditing,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(Validators.maxBarcodeLength),
        ],
        decoration: _decoration(
          'Barcode *',
          helperText: _isEditing ? 'The barcode cannot be changed' : null,
        ),
        validator: _validateBarcode,
      ),
      gap,
      TextFormField(
        key: const Key('nameField'),
        controller: _nameController,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.next,
        decoration: _decoration('Product name *'),
        validator: (value) => Validators.requiredText(value, 'Product name'),
      ),
      gap,
      TextFormField(
        key: const Key('categoryField'),
        controller: _categoryController,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.next,
        decoration: _decoration('Category *'),
        validator: (value) => Validators.requiredText(value, 'Category'),
      ),
      gap,
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              key: const Key('unitPriceField'),
              controller: _unitPriceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,-]')),
              ],
              decoration: _decoration('Unit price *'),
              validator: Validators.unitPrice,
              // Rebuilds the screen, so the calculated price is refreshed.
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: TextFormField(
              key: const Key('taxRateField'),
              controller: _taxRateController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9-]')),
              ],
              decoration: _decoration('Tax rate (%) *'),
              validator: Validators.taxRate,
              onChanged: (_) => setState(() {}),
            ),
          ),
        ],
      ),
      gap,
      InputDecorator(
        decoration: _decoration('Price including tax (calculated)'),
        child: Text(_pricePreview, key: const Key('pricePreview')),
      ),
      gap,
      TextFormField(
        key: const Key('stockField'),
        controller: _stockController,
        keyboardType: const TextInputType.numberWithOptions(signed: true),
        textInputAction: TextInputAction.done,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9-]')),
        ],
        decoration: _decoration('Stock (optional)'),
        validator: Validators.stock,
        onFieldSubmitted: (_) => _save(),
      ),
      const SizedBox(height: 24),
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: FilledButton(
              onPressed: _isSaving ? null : _save,
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    ];
  }
}
