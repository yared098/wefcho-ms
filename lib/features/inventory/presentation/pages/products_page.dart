import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_modules.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/repositories/inventory_repository.dart';
import '../../domain/entities/inventory_entities.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final InventoryRepository _repo = sl<InventoryRepository>();
  final TextEditingController _searchCtrl = TextEditingController();

  bool _loading = true;
  List<Product> _products = <Product>[];
  List<ProductCategory> _categories = <ProductCategory>[];
  int? _selectedCategoryId;
  bool _showArchived = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final List<ProductCategory> cats = await _repo.listCategories();
    final List<Product> prods = await _repo.listProducts(
      query: _searchCtrl.text,
      categoryId: _selectedCategoryId,
      includeArchived: _showArchived,
    );
    if (mounted) {
      setState(() {
        _categories = cats;
        _products = prods;
        _loading = false;
      });
    }
  }

  Future<void> _showProductDialog({Product? existing}) async {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return;
    final AppLocalizations l10n = AppLocalizations.of(context);

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController nameCtrl = TextEditingController(
      text: existing?.name ?? '',
    );
    final TextEditingController skuCtrl = TextEditingController(
      text: existing?.sku ?? '',
    );
    final TextEditingController barcodeCtrl = TextEditingController(
      text: existing?.barcode ?? '',
    );
    final TextEditingController descCtrl = TextEditingController(
      text: existing?.description ?? '',
    );
    final TextEditingController purchaseCtrl = TextEditingController(
      text: existing != null ? existing.purchasePrice.toString() : '0',
    );
    final TextEditingController sellingCtrl = TextEditingController(
      text: existing != null ? existing.sellingPrice.toString() : '0',
    );
    final TextEditingController qtyCtrl = TextEditingController(
      text: existing != null ? existing.currentQuantity.toString() : '0',
    );
    final TextEditingController minStockCtrl = TextEditingController(
      text: existing != null ? existing.minimumStockLevel.toString() : '5',
    );

    int? categoryId = existing?.categoryId;
    String unit = existing?.unit ?? Product.supportedUnits.first;
    String? imagePath = existing?.imagePath;
    bool isArchived = existing?.isArchived ?? false;
    String? error;

    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setDialogState) {
            return AlertDialog(
              title: Text(
                existing == null
                    ? '${l10n.commonAdd} ${l10n.navProducts}'
                    : '${l10n.commonEdit} ${l10n.navProducts}',
              ),
              content: SizedBox(
                width: 620,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (error != null) ...<Widget>[
                          Text(
                            error!,
                            style: TextStyle(
                              color: Theme.of(ctx).colorScheme.error,
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Row(
                          children: <Widget>[
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Theme.of(ctx)
                                      .colorScheme
                                      .outlineVariant,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child:
                                  imagePath != null &&
                                      File(imagePath!).existsSync()
                                  ? Image.file(
                                      File(imagePath!),
                                      fit: BoxFit.cover,
                                    )
                                  : const Icon(Icons.image_outlined, size: 32),
                            ),
                            const SizedBox(width: 16),
                            OutlinedButton.icon(
                              onPressed: () async {
                                // file_selector — works on Linux, macOS,
                                // Windows, and mobile without version quirks.
                                const XTypeGroup imageGroup = XTypeGroup(
                                  label: 'images',
                                  extensions: <String>[
                                    'jpg',
                                    'jpeg',
                                    'png',
                                    'gif',
                                    'webp',
                                    'bmp',
                                  ],
                                );
                                final XFile? file = await openFile(
                                  acceptedTypeGroups: <XTypeGroup>[imageGroup],
                                );
                                if (file != null) {
                                  final String savedPath = await _repo
                                      .saveProductImage(file.path);
                                  setDialogState(() => imagePath = savedPath);
                                }
                              },
                              icon: const Icon(Icons.upload_file_outlined),
                              label: const Text('Select Image'),
                            ),
                            if (imagePath != null) ...<Widget>[
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: () =>
                                    setDialogState(() => imagePath = null),
                                child: const Text('Remove'),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: <Widget>[
                            Expanded(
                              flex: 2,
                              child: TextFormField(
                                controller: nameCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Product Name',
                                ),
                                validator: (String? v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? l10n.validationRequired
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: skuCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'SKU / Code',
                                ),
                                validator: (String? v) =>
                                    (v == null || v.trim().isEmpty)
                                    ? l10n.validationRequired
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextFormField(
                                controller: barcodeCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Barcode (Optional)',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<int?>(
                                initialValue: categoryId,
                                decoration: InputDecoration(
                                  labelText: l10n.navCategories,
                                ),
                                items: <DropdownMenuItem<int?>>[
                                  const DropdownMenuItem<int?>(
                                    value: null,
                                    child: Text('Uncategorized'),
                                  ),
                                  ..._categories.map(
                                    (ProductCategory c) =>
                                        DropdownMenuItem<int?>(
                                          value: c.id,
                                          child: Text(c.name),
                                        ),
                                  ),
                                ],
                                onChanged: (int? v) =>
                                    setDialogState(() => categoryId = v),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: unit,
                                decoration: const InputDecoration(
                                  labelText: 'Unit',
                                ),
                                items: Product.supportedUnits
                                    .map(
                                      (String u) => DropdownMenuItem<String>(
                                        value: u,
                                        child: Text(u),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (String? v) {
                                  if (v != null) setDialogState(() => unit = v);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextFormField(
                                controller: purchaseCtrl,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText:
                                      'Purchase Price (${auth.settings.currencyCode})',
                                ),
                                validator: (String? v) =>
                                    double.tryParse(v ?? '') == null
                                    ? 'Invalid number'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: sellingCtrl,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText:
                                      'Selling Price (${auth.settings.currencyCode})',
                                ),
                                validator: (String? v) =>
                                    double.tryParse(v ?? '') == null
                                    ? 'Invalid number'
                                    : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: minStockCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Min Stock Level',
                                ),
                                validator: (String? v) =>
                                    double.tryParse(v ?? '') == null
                                    ? 'Invalid number'
                                    : null,
                              ),
                            ),
                            if (existing == null) ...<Widget>[
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: qtyCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Initial Qty',
                                  ),
                                  validator: (String? v) =>
                                      double.tryParse(v ?? '') == null
                                      ? 'Invalid number'
                                      : null,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: descCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Description',
                          ),
                        ),
                        if (existing != null) ...<Widget>[
                          const SizedBox(height: 8),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Archived'),
                            value: isArchived,
                            onChanged: (bool v) =>
                                setDialogState(() => isArchived = v),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(l10n.commonCancel),
                ),
                FilledButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    try {
                      if (existing == null) {
                        await _repo.createProduct(
                          name: nameCtrl.text,
                          sku: skuCtrl.text,
                          barcode: barcodeCtrl.text,
                          categoryId: categoryId,
                          description: descCtrl.text,
                          imagePath: imagePath,
                          purchasePrice: double.parse(purchaseCtrl.text),
                          sellingPrice: double.parse(sellingCtrl.text),
                          initialQuantity: double.parse(qtyCtrl.text),
                          minimumStockLevel: double.parse(minStockCtrl.text),
                          unit: unit,
                          actorUserId: auth.user.id,
                        );
                      } else {
                        await _repo.updateProduct(
                          id: existing.id,
                          name: nameCtrl.text,
                          sku: skuCtrl.text,
                          barcode: barcodeCtrl.text,
                          categoryId: categoryId,
                          description: descCtrl.text,
                          imagePath: imagePath,
                          purchasePrice: double.parse(purchaseCtrl.text),
                          sellingPrice: double.parse(sellingCtrl.text),
                          minimumStockLevel: double.parse(minStockCtrl.text),
                          unit: unit,
                          isArchived: isArchived,
                          actorUserId: auth.user.id,
                        );
                      }
                      if (ctx.mounted) Navigator.of(ctx).pop(true);
                    } catch (e) {
                      setDialogState(() => error = e.toString());
                    }
                  },
                  child: Text(l10n.commonSave),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true) await _load();
  }

  Future<void> _showDetailsDialog(Product product) async {
    final List<StockMovement> movements = await _repo.listStockMovements(
      productId: product.id,
      limit: 50,
    );
    if (!mounted) return;
    final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text('${product.name} (${product.sku})'),
        content: SizedBox(
          width: 640,
          height: 440,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Category: ${product.categoryName ?? '-'} • Unit: ${product.unit} • Current Qty: ${product.currentQuantity} • Min: ${product.minimumStockLevel}',
              ),
              const SizedBox(height: 6),
              Text(
                'Purchase: ${product.purchasePrice.toStringAsFixed(2)} • Selling: ${product.sellingPrice.toStringAsFixed(2)}',
              ),
              if (product.description != null) ...<Widget>[
                const SizedBox(height: 6),
                Text(product.description!),
              ],
              const Divider(height: 24),
              Text(
                'Stock Movement History',
                style: Theme.of(ctx).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: movements.isEmpty
                    ? const Center(child: Text('No stock movements recorded'))
                    : ListView.builder(
                        itemCount: movements.length,
                        itemBuilder: (BuildContext context, int i) {
                          final StockMovement m = movements[i];
                          return ListTile(
                            dense: true,
                            title: Text(
                              '${m.movementType}: ${m.previousQuantity} → ${m.newQuantity} ${m.productUnit}',
                            ),
                            subtitle: Text(
                              '${fmt.format(m.createdAt)} • ${m.username ?? 'system'} • ${m.reason ?? ''}',
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(AppLocalizations.of(context).commonClose),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteOrArchive(Product product) async {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return;
    final bool hasHistory = await _repo.hasTransactionHistory(product.id);
    if (!mounted) return;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(hasHistory ? 'Archive Product' : 'Delete Product'),
        content: Text(
          hasHistory
              ? '"${product.name}" has transaction history and cannot be deleted. Archive it instead?'
              : 'Permanently delete "${product.name}"?',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(AppLocalizations.of(context).commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(hasHistory ? 'Archive' : 'Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _repo.deleteOrArchiveProduct(
        productId: product.id,
        archiveOnly: hasHistory,
        actorUserId: auth.user.id,
      );
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState auth = context.watch<AuthCubit>().state;
    final String currency = auth is AuthAuthenticated
        ? auth.settings.currencyCode
        : 'ETB';
    final bool canCreate =
        auth is AuthAuthenticated && auth.canCreate(AppModules.products);
    final bool canEdit =
        auth is AuthAuthenticated && auth.canEdit(AppModules.products);
    final bool canDelete =
        auth is AuthAuthenticated && auth.canDelete(AppModules.products);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            SizedBox(
              width: 280,
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: '${l10n.commonSearch} (name, SKU, barcode)',
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (_) => _load(),
              ),
            ),
            SizedBox(
              width: 220,
              child: DropdownButtonFormField<int?>(
                initialValue: _selectedCategoryId,
                decoration: InputDecoration(labelText: l10n.navCategories),
                items: <DropdownMenuItem<int?>>[
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('All Categories'),
                  ),
                  ..._categories.map(
                    (ProductCategory c) => DropdownMenuItem<int?>(
                      value: c.id,
                      child: Text(c.name),
                    ),
                  ),
                ],
                onChanged: (int? v) {
                  _selectedCategoryId = v;
                  _load();
                },
              ),
            ),
            FilterChip(
              label: const Text('Show Archived'),
              selected: _showArchived,
              onSelected: (bool v) {
                _showArchived = v;
                _load();
              },
            ),
            if (canCreate)
              FilledButton.icon(
                onPressed: () => _showProductDialog(),
                icon: const Icon(Icons.add),
                label: Text('${l10n.commonAdd} ${l10n.navProducts}'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _products.isEmpty
              ? const Center(child: Text('No products found'))
              : Card(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: DataTable(
                      columns: <DataColumn>[
                        const DataColumn(label: Text('Product')),
                        const DataColumn(label: Text('SKU')),
                        DataColumn(label: Text(l10n.navCategories)),
                        DataColumn(label: Text('Purchase ($currency)')),
                        DataColumn(label: Text('Selling ($currency)')),
                        const DataColumn(label: Text('Stock')),
                        DataColumn(label: Text(l10n.commonActions)),
                      ],
                      rows: _products.map((Product p) {
                        final Color? stockColor = p.isOutOfStock
                            ? Theme.of(context).colorScheme.error
                            : p.isLowStock
                            ? Colors.orange
                            : null;
                        return DataRow(
                          cells: <DataCell>[
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  if (p.imagePath != null &&
                                      File(p.imagePath!).existsSync())
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: Image.file(
                                          File(p.imagePath!),
                                          width: 32,
                                          height: 32,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  Text(p.name),
                                ],
                              ),
                            ),
                            DataCell(Text(p.sku)),
                            DataCell(Text(p.categoryName ?? '-')),
                            DataCell(Text(p.purchasePrice.toStringAsFixed(2))),
                            DataCell(Text(p.sellingPrice.toStringAsFixed(2))),
                            DataCell(
                              Text(
                                '${p.currentQuantity} ${p.unit}',
                                style: TextStyle(
                                  color: stockColor,
                                  fontWeight: stockColor != null
                                      ? FontWeight.w700
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  IconButton(
                                    tooltip: 'Details',
                                    icon: const Icon(
                                      Icons.visibility_outlined,
                                      size: 20,
                                    ),
                                    onPressed: () => _showDetailsDialog(p),
                                  ),
                                  if (canEdit)
                                    IconButton(
                                      tooltip: l10n.commonEdit,
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 20,
                                      ),
                                      onPressed: () =>
                                          _showProductDialog(existing: p),
                                    ),
                                  if (canDelete)
                                    IconButton(
                                      tooltip: l10n.commonDelete,
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 20,
                                      ),
                                      onPressed: () => _deleteOrArchive(p),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
