import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../../../../core/constants/app_modules.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/export/pdf_receipt_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../inventory/data/repositories/inventory_repository.dart';
import '../../../inventory/domain/entities/inventory_entities.dart';
import '../../data/repositories/sales_repository.dart';
import '../../domain/entities/sales_entities.dart';

class SalesPage extends StatefulWidget {
  const SalesPage({super.key});

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final SalesRepository _salesRepo = sl<SalesRepository>();
  final InventoryRepository _invRepo = sl<InventoryRepository>();

  bool _loading = true;
  List<Product> _products = <Product>[];
  List<ProductCategory> _categories = <ProductCategory>[];
  List<Customer> _customers = <Customer>[];
  List<SaleRecord> _sales = <SaleRecord>[];

  final TextEditingController _productSearchCtrl = TextEditingController();
  final TextEditingController _historySearchCtrl = TextEditingController();
  final TextEditingController _discountCtrl = TextEditingController(text: '0');
  final TextEditingController _paidCtrl = TextEditingController();
  final TextEditingController _creditReasonCtrl = TextEditingController();

  final List<SaleItemInput> _cart = <SaleItemInput>[];
  int? _selectedCategoryId;
  int? _selectedCustomerId;
  String _paymentMethod = 'cash';
  DateTime _dueDate = DateTime.now().add(const Duration(days: 30));
  DateTime? _historyDate;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _productSearchCtrl.dispose();
    _historySearchCtrl.dispose();
    _discountCtrl.dispose();
    _paidCtrl.dispose();
    _creditReasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final List<Product> products = await _invRepo.listProducts();
    final List<ProductCategory> categories = await _invRepo.listCategories();
    final List<Customer> customers = await _salesRepo.listCustomers();
    final List<SaleRecord> sales = await _salesRepo.listSales(
      query: _historySearchCtrl.text,
      date: _historyDate,
    );
    if (mounted) {
      setState(() {
        _products = products;
        _categories = categories;
        _customers = customers;
        _sales = sales;
        _loading = false;
      });
    }
  }

  double get _subtotal =>
      _cart.fold<double>(0, (double s, SaleItemInput i) => s + i.lineTotal);
  double get _discount => double.tryParse(_discountCtrl.text) ?? 0;
  double get _total => (_subtotal - _discount).clamp(0, double.infinity);

  void _addToCart(Product p) {
    final int idx = _cart.indexWhere((SaleItemInput i) => i.productId == p.id);
    setState(() {
      if (idx >= 0) {
        final SaleItemInput existing = _cart[idx];
        _cart[idx] = SaleItemInput(
          productId: existing.productId,
          productName: existing.productName,
          unit: existing.unit,
          quantity: existing.quantity + 1,
          unitPrice: existing.unitPrice,
        );
      } else {
        _cart.add(
          SaleItemInput(
            productId: p.id,
            productName: p.name,
            unit: p.unit,
            quantity: 1,
            unitPrice: p.sellingPrice,
          ),
        );
      }
      _paidCtrl.text = _total.toStringAsFixed(2);
    });
  }

  void _updateCartQty(int index, double delta) {
    setState(() {
      final SaleItemInput item = _cart[index];
      final double next = item.quantity + delta;
      if (next <= 0) {
        _cart.removeAt(index);
      } else {
        _cart[index] = SaleItemInput(
          productId: item.productId,
          productName: item.productName,
          unit: item.unit,
          quantity: next,
          unitPrice: item.unitPrice,
        );
      }
      _paidCtrl.text = _total.toStringAsFixed(2);
    });
  }

  Future<void> _completeSale() async {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated || _cart.isEmpty) return;

    setState(() => _submitting = true);
    try {
      final double paid = double.tryParse(_paidCtrl.text) ?? _total;
      final SaleRecord sale = await _salesRepo.createSale(
        items: List<SaleItemInput>.from(_cart),
        customerId: _selectedCustomerId,
        discount: _discount,
        paidAmount: paid,
        paymentMethod: _paymentMethod,
        creditReason: _creditReasonCtrl.text,
        creditDueDate: _dueDate,
        actorUserId: auth.user.id,
        allowNegativeStock: auth.settings.allowNegativeStock,
      );

      final List<SaleItemRecord> items = await _salesRepo.getSaleItems(sale.id);
      if (mounted) {
        setState(() {
          _cart.clear();
          _discountCtrl.text = '0';
          _paidCtrl.clear();
          _creditReasonCtrl.clear();
          _selectedCustomerId = null;
          _submitting = false;
        });
        await _load();
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(sale.receiptNumber)));
          final bytes = await PdfReceiptService.buildSaleReceipt(
            settings: auth.settings,
            sale: sale,
            items: items,
          );
          await Printing.layoutPdf(onLayout: (_) async => bytes);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _submitting = false);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState auth = context.watch<AuthCubit>().state;
    final bool canCreate =
        auth is AuthAuthenticated && auth.canCreate(AppModules.sales);
    final String currency = auth is AuthAuthenticated
        ? auth.settings.currencyCode
        : 'ETB';
    final bool compactLayout = MediaQuery.sizeOf(context).width < 600;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        compactLayout ? 4 : 18,
        compactLayout ? 4 : 12,
        compactLayout ? 4 : 18,
        compactLayout ? 4 : 18,
      ),
      child: Column(
        children: <Widget>[
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: <Tab>[
                  Tab(
                    icon: const Icon(Icons.point_of_sale_outlined),
                    text: l10n.salesNewSale,
                  ),
                  Tab(
                    icon: const Icon(Icons.receipt_long_outlined),
                    text: l10n.salesHistory,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: compactLayout ? 8 : 14),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: <Widget>[
                      _buildPosTab(l10n, currency, canCreate),
                      _buildHistoryTab(l10n, currency, auth),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPosTab(AppLocalizations l10n, String currency, bool canCreate) {
    final ThemeData theme = Theme.of(context);
    final String q = _productSearchCtrl.text.trim().toLowerCase();
    final List<Product> filtered = _products.where((Product p) {
      if (_selectedCategoryId != null && p.categoryId != _selectedCategoryId) {
        return false;
      }
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q) ||
          (p.barcode?.toLowerCase().contains(q) ?? false);
    }).toList();

    final double paidVal = double.tryParse(_paidCtrl.text) ?? _total;
    final double balanceDue = (_total - paidVal).clamp(0, double.infinity);
    final bool isCredit = balanceDue > 0.009;
    final bool isWide = MediaQuery.sizeOf(context).width >= 900;
    final double panelPadding = isWide ? 16 : 10;

    final Widget productsPanel = Card(
      child: Padding(
        padding: EdgeInsets.all(panelPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _productSearchCtrl,
              decoration: InputDecoration(
                hintText: l10n.commonSearch,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _productSearchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _productSearchCtrl.clear();
                          setState(() {});
                        },
                      )
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
            if (_categories.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: <Widget>[
                    ChoiceChip(
                      label: Text(l10n.commonAll),
                      selected: _selectedCategoryId == null,
                      onSelected: (_) =>
                          setState(() => _selectedCategoryId = null),
                    ),
                    const SizedBox(width: 8),
                    ..._categories.map(
                      (ProductCategory c) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(c.name),
                          selected: _selectedCategoryId == c.id,
                          onSelected: (_) =>
                              setState(() => _selectedCategoryId = c.id),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Expanded(
              child: filtered.isEmpty
                  ? Center(child: Text(l10n.prodNoProducts))
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 4),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (BuildContext context, int i) {
                        final Product p = filtered[i];
                        final Color stockColor = p.isOutOfStock
                            ? theme.colorScheme.error
                            : p.isLowStock
                            ? Colors.orange
                            : Colors.green;
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          onTap: canCreate ? () => _addToCart(p) : null,
                          leading: Container(
                            width: 48,
                            height: 48,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer
                                  .withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child:
                                p.imagePath != null &&
                                    File(p.imagePath!).existsSync()
                                ? Image.file(
                                    File(p.imagePath!),
                                    fit: BoxFit.cover,
                                  )
                                : Icon(
                                    Icons.inventory_2_outlined,
                                    color: theme.colorScheme.primary,
                                  ),
                          ),
                          title: Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${p.sku} · ${p.currentQuantity} ${p.unit}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: stockColor,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${p.sellingPrice.toStringAsFixed(2)} $currency',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              if (canCreate)
                                IconButton(
                                  tooltip: l10n.commonAdd,
                                  onPressed: () => _addToCart(p),
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );

    final Widget cartPanel = Card(
      child: Padding(
        padding: EdgeInsets.all(panelPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.shopping_cart_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${l10n.salesCurrentSale} (${_cart.length})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (_cart.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => setState(() {
                      _cart.clear();
                      _paidCtrl.clear();
                    }),
                    icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                    label: Text(l10n.commonCancel),
                  ),
              ],
            ),
            const Divider(),
            Expanded(
              child: _cart.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.add_shopping_cart_outlined,
                            size: 40,
                            color: theme.colorScheme.outline,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.salesSelectProducts,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: _cart.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, int i) {
                        final SaleItemInput item = _cart[i];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      item.productName,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    Text(
                                      '${item.unitPrice.toStringAsFixed(2)} $currency / ${item.unit}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.remove_circle_outline,
                                  size: 20,
                                ),
                                onPressed: () => _updateCartQty(i, -1),
                              ),
                              Text(
                                '${item.quantity}',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  size: 20,
                                ),
                                onPressed: () => _updateCartQty(i, 1),
                              ),
                              SizedBox(
                                width: 76,
                                child: Text(
                                  item.lineTotal.toStringAsFixed(2),
                                  textAlign: TextAlign.right,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            const Divider(),
            DropdownButtonFormField<int?>(
              initialValue: _selectedCustomerId,
              decoration: InputDecoration(
                labelText: l10n.salesCustomerRequiredCredit,
                isDense: true,
              ),
              items: <DropdownMenuItem<int?>>[
                DropdownMenuItem<int?>(
                  value: null,
                  child: Text(l10n.salesWalkInCustomer),
                ),
                ..._customers.map(
                  (Customer c) => DropdownMenuItem<int?>(
                    value: c.id,
                    child: Text('${c.fullName} (${c.phoneNumber})'),
                  ),
                ),
              ],
              onChanged: (int? v) => setState(() => _selectedCustomerId = v),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _discountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: '${l10n.salesDiscount} ($currency)',
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() {
                      _paidCtrl.text = _total.toStringAsFixed(2);
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _paidCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: '${l10n.salesPaidAmount} ($currency)',
                      isDense: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SegmentedButton<String>(
              segments: <ButtonSegment<String>>[
                ButtonSegment<String>(
                  value: 'cash',
                  label: Text(l10n.salesCash),
                  icon: const Icon(Icons.payments_outlined, size: 16),
                ),
                ButtonSegment<String>(
                  value: 'bank_transfer',
                  label: Text(l10n.salesBankTransfer),
                  icon: const Icon(Icons.account_balance_outlined, size: 16),
                ),
                ButtonSegment<String>(
                  value: 'other',
                  label: Text(l10n.salesOther),
                  icon: const Icon(Icons.more_horiz, size: 16),
                ),
              ],
              selected: <String>{_paymentMethod},
              onSelectionChanged: (Set<String> s) {
                if (s.isNotEmpty) setState(() => _paymentMethod = s.first);
              },
            ),
            if (isCredit) ...<Widget>[
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  SizedBox(
                    width: 200,
                    child: TextField(
                      controller: _creditReasonCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.salesCreditReason,
                        isDense: true,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: _dueDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(
                          const Duration(days: 365 * 3),
                        ),
                      );
                      if (picked != null) {
                        setState(() => _dueDate = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      '${l10n.creditDueDate}: ${DateFormat('yyyy-MM-dd').format(_dueDate)}',
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.45,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(l10n.commonTotal),
                      Text(
                        '${_total.toStringAsFixed(2)} $currency',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  if (isCredit) ...<Widget>[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          l10n.custOutstanding,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                        Text(
                          '${balanceDue.toStringAsFixed(2)} $currency',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: canCreate && _cart.isNotEmpty && !_submitting
                  ? _completeSale
                  : null,
              icon: const Icon(Icons.check_circle_outline),
              label: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(l10n.salesCompleteSale),
              ),
            ),
          ],
        ),
      ),
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(flex: 3, child: productsPanel),
          const SizedBox(width: 16),
          Expanded(flex: 2, child: cartPanel),
        ],
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(height: 360, child: productsPanel),
          const SizedBox(height: 12),
          SizedBox(height: 520, child: cartPanel),
        ],
      ),
    );
  }

  Widget _buildHistoryTab(
    AppLocalizations l10n,
    String currency,
    AuthState auth,
  ) {
    final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double searchWidth = constraints.maxWidth < 360
                ? constraints.maxWidth
                : 320;
            return Wrap(
              spacing: 8,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                SizedBox(
                  width: searchWidth,
                  child: TextField(
                    controller: _historySearchCtrl,
                    decoration: InputDecoration(
                      hintText: l10n.commonSearch,
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onChanged: (_) => _load(),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final DateTime now = DateTime.now();
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: _historyDate ?? now,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() => _historyDate = picked);
                      _load();
                    }
                  },
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(
                    _historyDate == null
                        ? l10n.commonDate
                        : DateFormat.yMMMd().format(_historyDate!),
                  ),
                ),
                if (_historyDate != null)
                  IconButton(
                    tooltip: l10n.commonClear,
                    onPressed: () {
                      setState(() => _historyDate = null);
                      _load();
                    },
                    icon: const Icon(Icons.close),
                  ),
                IconButton(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh),
                  tooltip: l10n.commonRefresh,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _sales.isEmpty
              ? Center(child: Text(l10n.salesNoSales))
              : Card(
                  child: MediaQuery.sizeOf(context).width < 640
                      ? ListView.separated(
                          padding: const EdgeInsets.all(8),
                          itemCount: _sales.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 6),
                          itemBuilder: (BuildContext context, int i) {
                            final SaleRecord sale = _sales[i];
                            return Card(
                              margin: EdgeInsets.zero,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            sale.receiptNumber,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                        Chip(
                                          label: Text(
                                            sale.paymentStatus.toUpperCase(),
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          padding: EdgeInsets.zero,
                                        ),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          tooltip: l10n.payReceipt,
                                          icon: const Icon(
                                            Icons.print_outlined,
                                            size: 19,
                                          ),
                                          onPressed: auth is AuthAuthenticated
                                              ? () async {
                                                  final items = await _salesRepo
                                                      .getSaleItems(sale.id);
                                                  final bytes =
                                                      await PdfReceiptService.buildSaleReceipt(
                                                        settings: auth.settings,
                                                        sale: sale,
                                                        items: items,
                                                      );
                                                  await Printing.layoutPdf(
                                                    onLayout: (_) async =>
                                                        bytes,
                                                  );
                                                }
                                              : null,
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${sale.customerName ?? l10n.salesWalkInCustomer} · ${fmt.format(sale.saleDate)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    const SizedBox(height: 7),
                                    Wrap(
                                      spacing: 12,
                                      runSpacing: 4,
                                      children: <Widget>[
                                        Text(
                                          '${l10n.commonTotal}: ${sale.totalAmount.toStringAsFixed(2)} $currency',
                                        ),
                                        Text(
                                          '${l10n.salesPaidAmount}: ${sale.paidAmount.toStringAsFixed(2)}',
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
                                  label: Text(l10n.salesReceiptNumber),
                                ),
                                DataColumn(label: Text(l10n.commonDate)),
                                DataColumn(label: Text(l10n.navCustomers)),
                                DataColumn(
                                  label: Text(
                                    '${l10n.commonTotal} ($currency)',
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    '${l10n.salesPaidAmount} ($currency)',
                                  ),
                                ),
                                DataColumn(label: Text(l10n.commonStatus)),
                                DataColumn(label: Text(l10n.payReceipt)),
                              ],
                              rows: _sales.map((SaleRecord s) {
                                return DataRow(
                                  cells: <DataCell>[
                                    DataCell(Text(s.receiptNumber)),
                                    DataCell(Text(fmt.format(s.saleDate))),
                                    DataCell(
                                      Text(
                                        s.customerName ??
                                            l10n.salesWalkInCustomer,
                                      ),
                                    ),
                                    DataCell(
                                      Text(s.totalAmount.toStringAsFixed(2)),
                                    ),
                                    DataCell(
                                      Text(s.paidAmount.toStringAsFixed(2)),
                                    ),
                                    DataCell(
                                      Chip(
                                        label: Text(
                                          s.paymentStatus.toUpperCase(),
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ),
                                    DataCell(
                                      IconButton(
                                        icon: const Icon(Icons.print_outlined),
                                        onPressed: auth is AuthAuthenticated
                                            ? () async {
                                                final items = await _salesRepo
                                                    .getSaleItems(s.id);
                                                final bytes =
                                                    await PdfReceiptService.buildSaleReceipt(
                                                      settings: auth.settings,
                                                      sale: s,
                                                      items: items,
                                                    );
                                                await Printing.layoutPdf(
                                                  onLayout: (_) async => bytes,
                                                );
                                              }
                                            : null,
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
  }
}
