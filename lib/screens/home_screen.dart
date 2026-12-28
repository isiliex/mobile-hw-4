import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/product_provider.dart';
import '../utils/validators.dart';
import '../widgets/product_grid.dart';
import 'product_form_screen.dart';

/// Main screen: barcode search at the top, product grid below.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _barcodeController = TextEditingController();
  String? _searchError;

  @override
  void dispose() {
    _barcodeController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final barcode = _barcodeController.text.trim();
    final error = Validators.barcode(barcode);
    setState(() => _searchError = error);
    if (error != null) return;

    FocusScope.of(context).unfocus();
    final Product? product;
    try {
      product = await context.read<ProductProvider>().search(barcode);
    } catch (_) {
      _showMessage('The search failed. Please try again.', isError: true);
      return;
    }
    if (product != null) {
      _showMessage('Product found: ${product.productName}');
      return;
    }
    if (!mounted) return;

    final shouldAdd = await _confirm(
      title: 'Product not found',
      message: 'Product not found. Would you like to add a new product?',
      confirmLabel: 'Yes',
      cancelLabel: 'No',
    );
    if (shouldAdd) await _openForm(initialBarcode: barcode);
  }

  void _showAll() {
    _barcodeController.clear();
    setState(() => _searchError = null);
    context.read<ProductProvider>().clearSearch();
  }

  /// Opens the same form for adding ([product] is null) and for editing.
  Future<void> _openForm({Product? product, String? initialBarcode}) async {
    if (!mounted) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(
          product: product,
          initialBarcode: initialBarcode,
        ),
      ),
    );
    if (saved != true || !mounted) return;
    if (product == null) {
      _showAll();
      _showMessage('Product added.');
    } else {
      _showMessage('Product updated.');
    }
  }

  Future<void> _delete(Product product) async {
    final confirmed = await _confirm(
      title: 'Delete product',
      message: 'Are you sure you want to delete "${product.productName}"? '
          'This cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
    );
    if (!confirmed || !mounted) return;

    final provider = context.read<ProductProvider>();
    try {
      await provider.deleteProduct(product.barcodeNo);
    } catch (_) {
      _showMessage('The product could not be deleted.', isError: true);
      return;
    }
    if (!mounted) return;
    if (provider.searchedBarcode == null) _barcodeController.clear();
    _showMessage('Product deleted.');
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
    required String cancelLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    // The result is null when the user taps outside the dialog.
    return result ?? false;
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    final colors = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: isError ? TextStyle(color: colors.onError) : null,
          ),
          backgroundColor: isError ? colors.error : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Barcode Store')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add product'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(),
            if (!provider.isLoading && provider.errorMessage == null)
              _buildStatusRow(provider),
            Expanded(child: _buildContent(provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextField(
              controller: _barcodeController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.search,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(Validators.maxBarcodeLength),
              ],
              decoration: InputDecoration(
                labelText: 'Barcode',
                border: const OutlineInputBorder(),
                errorMaxLines: 2,
                errorText: _searchError,
              ),
              onSubmitted: (_) => _search(),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: _search,
              child: const Text('Search'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(ProductProvider provider) {
    final searched = provider.searchedBarcode;
    final count = provider.visibleProducts.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            Expanded(
              child: Text(
                searched == null
                    ? '$count ${count == 1 ? 'product' : 'products'}'
                    : 'Result for $searched',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (searched != null)
              TextButton(onPressed: _showAll, child: const Text('Show all')),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(ProductProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final errorMessage = provider.errorMessage;
    if (errorMessage != null) {
      return _CenteredMessage(
        icon: Icons.error_outline,
        text: errorMessage,
        action: FilledButton(
          onPressed: provider.loadProducts,
          child: const Text('Try again'),
        ),
      );
    }
    if (provider.visibleProducts.isEmpty) {
      return const _CenteredMessage(
        icon: Icons.inventory_2_outlined,
        text: 'No products yet. Add your first product.',
      );
    }
    return ProductGrid(
      products: provider.visibleProducts,
      highlightedBarcode: provider.searchedBarcode,
      onEdit: (product) => _openForm(product: product),
      onDelete: _delete,
    );
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
