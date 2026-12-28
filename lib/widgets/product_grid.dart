import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../utils/formatters.dart';

/// Shows the products as a table on wide screens and as cards on phones.
class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    required this.onEdit,
    required this.onDelete,
    this.highlightedBarcode,
  });

  /// From this width on there is enough room for the table.
  static const double tableBreakpoint = 840;

  /// Keeps the last row clear of the floating "Add product" button.
  static const double _bottomSpace = 88;

  final List<Product> products;
  final ValueChanged<Product> onEdit;
  final ValueChanged<Product> onDelete;
  final String? highlightedBarcode;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return constraints.maxWidth >= tableBreakpoint
            ? _buildTable(context, constraints.maxWidth)
            : _buildCards(context);
      },
    );
  }

  Widget _buildTable(BuildContext context, double width) {
    final highlightColor = Theme.of(context).colorScheme.primaryContainer;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: _bottomSpace),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: width),
          child: DataTable(
            columnSpacing: 24,
            horizontalMargin: 16,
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
            rows: [
              for (final product in products)
                DataRow(
                  key: ValueKey(product.barcodeNo),
                  color: product.barcodeNo == highlightedBarcode
                      ? WidgetStatePropertyAll<Color?>(highlightColor)
                      : null,
                  cells: [
                    DataCell(Text(product.barcodeNo)),
                    DataCell(_limitedText(product.productName, 200)),
                    DataCell(_limitedText(product.category, 120)),
                    DataCell(Text(formatMoney(product.unitPrice))),
                    DataCell(Text('${product.taxRate}%')),
                    DataCell(Text(formatMoney(product.price))),
                    DataCell(Text(product.stockInfo?.toString() ?? '-')),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: _buildActions(context, product),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _limitedText(String text, double maxWidth) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Text(text, overflow: TextOverflow.ellipsis),
    );
  }

  Widget _buildCards(BuildContext context) {
    final theme = Theme.of(context);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, _bottomSpace),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return Card(
          key: ValueKey(product.barcodeNo),
          color: product.barcodeNo == highlightedBarcode
              ? theme.colorScheme.primaryContainer
              : null,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        product.productName,
                        style: theme.textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ..._buildActions(context, product),
                  ],
                ),
                Text('Barcode: ${product.barcodeNo}'),
                Text('Category: ${product.category}'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    Text('Unit price: ${formatMoney(product.unitPrice)}'),
                    Text('Tax: ${product.taxRate}%'),
                    Text('Stock: ${product.stockInfo ?? 'not specified'}'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Price: ${formatMoney(product.price)}',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildActions(BuildContext context, Product product) {
    return [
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
    ];
  }
}
