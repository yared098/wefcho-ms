import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_modules.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/navigation/app_routes.dart';
import '../../../../core/widgets/right_side_sheet.dart';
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

  Future<void> _showProductSheet({Product? existing}) async {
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

    final bool? saved = await showRightSideSheet<bool>(
      context: context,
      width: 580,
      title: existing == null
          ? '${l10n.commonAdd} ${l10n.navProducts}'
          : '${l10n.commonEdit} ${l10n.navProducts}',
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            return Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                    : const Icon(
                                        Icons.image_outlined,
                                        size: 32,
                                      ),
                              ),
                              const SizedBox(width: 16),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final List<PlatformFile> files =
                                      await FilePicker.pickFiles(
                                        type: FileType.image,
                                      );
                                  if (files.isNotEmpty) {
                                    final String savedPath = await _repo
                                        .saveProductImageBytes(
                                          await files.first.readAsBytes(),
                                          files.first.name,
                                        );
                                    setSheetState(() => imagePath = savedPath);
                                  }
                                },
                                icon: const Icon(Icons.upload_file_outlined),
                                label: Text(l10n.prodSelectImage),
                              ),
                              if (imagePath != null) ...<Widget>[
                                const SizedBox(width: 8),
                                TextButton(
                                  onPressed: () =>
                                      setSheetState(() => imagePath = null),
                                  child: Text(l10n.prodRemoveImage),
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
                                  decoration: InputDecoration(
                                    labelText: l10n.prodName,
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
                                  decoration: InputDecoration(
                                    labelText: l10n.prodSku,
                                  ),
                                  validator: (String? v) =>
                                      (v == null || v.trim().isEmpty)
                                      ? l10n.validationRequired
                                      : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: TextFormField(
                                  controller: barcodeCtrl,
                                  decoration: InputDecoration(
                                    labelText: l10n.prodBarcode,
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
                                    DropdownMenuItem<int?>(
                                      value: null,
                                      child: Text(l10n.prodUncategorized),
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
                                      setSheetState(() => categoryId = v),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: unit,
                                  decoration: InputDecoration(
                                    labelText: l10n.prodUnit,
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
                                    if (v != null) {
                                      setSheetState(() => unit = v);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: TextFormField(
                                  controller: purchaseCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText:
                                        '${l10n.prodPurchasePrice} (${auth.settings.currencyCode})',
                                  ),
                                  validator: (String? v) =>
                                      double.tryParse(v ?? '') == null
                                      ? l10n.validationInvalidNumber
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
                                        '${l10n.prodSellingPrice} (${auth.settings.currencyCode})',
                                  ),
                                  validator: (String? v) =>
                                      double.tryParse(v ?? '') == null
                                      ? l10n.validationInvalidNumber
                                      : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: TextFormField(
                                  controller: minStockCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    labelText: l10n.prodMinStock,
                                  ),
                                  validator: (String? v) =>
                                      double.tryParse(v ?? '') == null
                                      ? l10n.validationInvalidNumber
                                      : null,
                                ),
                              ),
                              if (existing == null) ...<Widget>[
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: qtyCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: l10n.prodInitialQty,
                                    ),
                                    validator: (String? v) =>
                                        double.tryParse(v ?? '') == null
                                        ? l10n.validationInvalidNumber
                                        : null,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: descCtrl,
                            maxLines: 3,
                            decoration: InputDecoration(
                              labelText: l10n.commonDescription,
                            ),
                          ),
                          if (existing != null) ...<Widget>[
                            const SizedBox(height: 8),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(l10n.prodArchived),
                              value: isArchived,
                              onChanged: (bool v) =>
                                  setSheetState(() => isArchived = v),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: Text(l10n.commonCancel),
                      ),
                      const SizedBox(width: 12),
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
                                minimumStockLevel: double.parse(
                                  minStockCtrl.text,
                                ),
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
                                minimumStockLevel: double.parse(
                                  minStockCtrl.text,
                                ),
                                unit: unit,
                                isArchived: isArchived,
                                actorUserId: auth.user.id,
                              );
                            }
                            if (ctx.mounted) Navigator.of(ctx).pop(true);
                          } catch (e) {
                            setSheetState(() => error = e.toString());
                          }
                        },
                        child: Text(l10n.commonSave),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true) await _load();
  }

  Future<void> _showDetailsSheet(Product product) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<StockMovement> movements = await _repo.listStockMovements(
      productId: product.id,
      limit: 50,
    );
    if (!mounted) return;
    final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');
    await showRightSideSheet<void>(
      context: context,
      width: 540,
      title: '${product.name} (${product.sku})',
      builder: (BuildContext ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              '${l10n.navCategories}: ${product.categoryName ?? '-'} • ${l10n.prodUnit}: ${product.unit} • ${l10n.prodStock}: ${product.currentQuantity}',
            ),
            const SizedBox(height: 6),
            Text(
              '${l10n.prodPurchasePrice}: ${product.purchasePrice.toStringAsFixed(2)} • ${l10n.prodSellingPrice}: ${product.sellingPrice.toStringAsFixed(2)}',
            ),
            if (product.description != null) ...<Widget>[
              const SizedBox(height: 6),
              Text(product.description!),
            ],
            const Divider(height: 24),
            Text(
              l10n.navStockMovements,
              style: Theme.of(ctx).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: movements.isEmpty
                  ? Center(child: Text(l10n.dashNoMovements))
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
    );
  }

  Future<void> _deleteOrArchive(Product product) async {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool hasHistory = await _repo.hasTransactionHistory(product.id);
    if (!mounted) return;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(hasHistory ? l10n.prodArchiveTitle : l10n.prodDeleteTitle),
        content: Text(
          hasHistory
              ? '${product.name}: ${l10n.prodArchiveTitle}?'
              : '${l10n.commonDelete} "${product.name}"?',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(hasHistory ? l10n.prodArchived : l10n.commonDelete),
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

  Widget _categorySidebar(
    BuildContext context,
    AppLocalizations l10n,
    bool canManageCategories,
  ) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 232,
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 12, 10),
              child: Row(
                children: [
                  Icon(
                    Icons.category_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      l10n.navCategories,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _categoryTile(
                    context,
                    title: l10n.prodAllCategories,
                    selected: _selectedCategoryId == null,
                    onTap: () {
                      _selectedCategoryId = null;
                      _load();
                    },
                  ),
                  ..._categories.map(
                    (category) => _categoryTile(
                      context,
                      title: category.name,
                      selected: _selectedCategoryId == category.id,
                      onTap: () {
                        _selectedCategoryId = category.id;
                        _load();
                      },
                    ),
                  ),
                ],
              ),
            ),
            if (canManageCategories) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(10),
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await context.push<void>(AppRoutes.categories);
                    if (mounted) _load();
                  },
                  icon: const Icon(Icons.settings_outlined, size: 18),
                  label: Text('${l10n.commonEdit} ${l10n.navCategories}'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _categoryTile(
    BuildContext context, {
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: ListTile(
        dense: true,
        selected: selected,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        selectedTileColor: theme.colorScheme.primaryContainer,
        leading: Icon(
          Icons.label_outline,
          size: 18,
          color: selected
              ? theme.colorScheme.onPrimaryContainer
              : theme.colorScheme.onSurfaceVariant,
        ),
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        onTap: onTap,
      ),
    );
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
    final bool isWide = MediaQuery.sizeOf(context).width >= 1200;
    final bool canManageCategories =
        auth is AuthAuthenticated &&
        auth.canView(AppModules.categories) &&
        (auth.canCreate(AppModules.categories) ||
            auth.canEdit(AppModules.categories));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            SizedBox(
              width: isWide ? 360 : 280,
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: l10n.commonSearch,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (_) => _load(),
              ),
            ),
            if (!isWide)
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<int?>(
                  initialValue: _selectedCategoryId,
                  decoration: InputDecoration(labelText: l10n.navCategories),
                  items: <DropdownMenuItem<int?>>[
                    DropdownMenuItem<int?>(
                      value: null,
                      child: Text(l10n.prodAllCategories),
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
              label: Text(l10n.prodShowArchived),
              selected: _showArchived,
              onSelected: (bool v) {
                _showArchived = v;
                _load();
              },
            ),
            if (canCreate)
              FilledButton.icon(
                onPressed: () => _showProductSheet(),
                icon: const Icon(Icons.add),
                label: Text('${l10n.commonAdd} ${l10n.navProducts}'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool showCategoryPanel = constraints.maxWidth >= 900;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (showCategoryPanel) ...<Widget>[
                    _categorySidebar(context, l10n, canManageCategories),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : _products.isEmpty
                        ? Center(child: Text(l10n.prodNoProducts))
                        : Card(
                            child: constraints.maxWidth < 640
                                ? ListView.separated(
                                    padding: const EdgeInsets.all(8),
                                    itemCount: _products.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 6),
                                    itemBuilder: (BuildContext context, int i) {
                                      final Product p = _products[i];
                                      final Color stockColor = p.isOutOfStock
                                          ? Theme.of(context).colorScheme.error
                                          : p.isLowStock
                                          ? Colors.orange
                                          : Theme.of(context)
                                                .colorScheme
                                                .primary;
                                      return Card(
                                        margin: EdgeInsets.zero,
                                        child: Padding(
                                          padding: const EdgeInsets.all(10),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Row(
                                                children: <Widget>[
                                                  if (p.imagePath != null &&
                                                      File(p.imagePath!)
                                                          .existsSync()) ...<
                                                    Widget
                                                  >[
                                                    ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            8,
                                                          ),
                                                      child: Image.file(
                                                        File(p.imagePath!),
                                                        width: 42,
                                                        height: 42,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                  ],
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: <Widget>[
                                                        Text(
                                                          p.name,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .titleSmall
                                                                  ?.copyWith(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700,
                                                                  ),
                                                        ),
                                                        Text(
                                                          '${p.sku} · ${p.categoryName ?? l10n.navCategories}',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: Theme.of(
                                                            context,
                                                          ).textTheme.bodySmall,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Text(
                                                    p.sellingPrice
                                                        .toStringAsFixed(2),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .titleSmall
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 5),
                                              Row(
                                                children: <Widget>[
                                                  Expanded(
                                                    child: Text(
                                                      '${l10n.prodStock}: ${p.currentQuantity} ${p.unit}',
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodySmall
                                                          ?.copyWith(
                                                            color: stockColor,
                                                          ),
                                                    ),
                                                  ),
                                                  IconButton(
                                                    visualDensity:
                                                        VisualDensity.compact,
                                                    tooltip: l10n.commonDetails,
                                                    onPressed: () =>
                                                        _showDetailsSheet(p),
                                                    icon: const Icon(
                                                      Icons.visibility_outlined,
                                                      size: 19,
                                                    ),
                                                  ),
                                                  if (canEdit)
                                                    IconButton(
                                                      visualDensity:
                                                          VisualDensity.compact,
                                                      tooltip: l10n.commonEdit,
                                                      onPressed: () =>
                                                          _showProductSheet(
                                                            existing: p,
                                                          ),
                                                      icon: const Icon(
                                                        Icons.edit_outlined,
                                                        size: 19,
                                                      ),
                                                    ),
                                                  if (canDelete)
                                                    IconButton(
                                                      visualDensity:
                                                          VisualDensity.compact,
                                                      tooltip:
                                                          l10n.commonDelete,
                                                      onPressed: () =>
                                                          _deleteOrArchive(p),
                                                      icon: const Icon(
                                                        Icons.delete_outline,
                                                        size: 19,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  )
                                : SingleChildScrollView(
                                    padding: const EdgeInsets.all(16),
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: DataTable(
                                        columns: <DataColumn>[
                                          DataColumn(
                                            label: Text(l10n.prodName),
                                          ),
                                          DataColumn(label: Text(l10n.prodSku)),
                                          DataColumn(
                                            label: Text(l10n.navCategories),
                                          ),
                                          DataColumn(
                                            label: Text(
                                              '${l10n.prodPurchasePrice} ($currency)',
                                            ),
                                          ),
                                          DataColumn(
                                            label: Text(
                                              '${l10n.prodSellingPrice} ($currency)',
                                            ),
                                          ),
                                          DataColumn(
                                            label: Text(l10n.prodStock),
                                          ),
                                          DataColumn(
                                            label: Text(l10n.commonActions),
                                          ),
                                        ],
                                        rows: _products.map((Product p) {
                                          final Color? stockColor =
                                              p.isOutOfStock
                                              ? Theme.of(context)
                                                    .colorScheme
                                                    .error
                                              : p.isLowStock
                                              ? Colors.orange
                                              : null;
                                          return DataRow(
                                            cells: <DataCell>[
                                              DataCell(
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: <Widget>[
                                                    if (p.imagePath != null &&
                                                        File(p.imagePath!)
                                                            .existsSync())
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                              right: 8,
                                                            ),
                                                        child: ClipRRect(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                6,
                                                              ),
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
                                              DataCell(
                                                Text(p.categoryName ?? '-'),
                                              ),
                                              DataCell(
                                                Text(
                                                  p.purchasePrice
                                                      .toStringAsFixed(2),
                                                ),
                                              ),
                                              DataCell(
                                                Text(
                                                  p.sellingPrice
                                                      .toStringAsFixed(2),
                                                ),
                                              ),
                                              DataCell(
                                                Text(
                                                  '${p.currentQuantity} ${p.unit}',
                                                  style: TextStyle(
                                                    color: stockColor,
                                                    fontWeight:
                                                        stockColor != null
                                                        ? FontWeight.w700
                                                        : FontWeight.normal,
                                                  ),
                                                ),
                                              ),
                                              DataCell(
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: <Widget>[
                                                    IconButton(
                                                      tooltip:
                                                          l10n.commonDetails,
                                                      icon: const Icon(
                                                        Icons
                                                            .visibility_outlined,
                                                        size: 20,
                                                      ),
                                                      onPressed: () =>
                                                          _showDetailsSheet(p),
                                                    ),
                                                    if (canEdit)
                                                      IconButton(
                                                        tooltip:
                                                            l10n.commonEdit,
                                                        icon: const Icon(
                                                          Icons.edit_outlined,
                                                          size: 20,
                                                        ),
                                                        onPressed: () =>
                                                            _showProductSheet(
                                                              existing: p,
                                                            ),
                                                      ),
                                                    if (canDelete)
                                                      IconButton(
                                                        tooltip:
                                                            l10n.commonDelete,
                                                        icon: const Icon(
                                                          Icons.delete_outline,
                                                          size: 20,
                                                        ),
                                                        onPressed: () =>
                                                            _deleteOrArchive(p),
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
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
