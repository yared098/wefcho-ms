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
  List<Customer> _customers = <Customer>[];
  List<SaleRecord> _sales = <SaleRecord>[];

  final TextEditingController _productSearchCtrl = TextEditingController();
  final TextEditingController _historySearchCtrl = TextEditingController();
  final TextEditingController _discountCtrl = TextEditingController(text: '0');
  final TextEditingController _paidCtrl = TextEditingController();
  final TextEditingController _creditReasonCtrl = TextEditingController();

  final List<SaleItemInput> _cart = <SaleItemInput>[];
  int? _selectedCustomerId;
  String _paymentMethod = 'cash';
  DateTime _dueDate = DateTime.now().add(const Duration(days: 30));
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
    final List<Customer> customers = await _salesRepo.listCustomers();
    final List<SaleRecord> sales =
        await _salesRepo.listSales(query: _historySearchCtrl.text);
    if (mounted) {
      setState(() {
        _products = products;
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
    final int idx =
        _cart.indexWhere((SaleItemInput i) => i.productId == p.id);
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(sale.receiptNumber)),
          );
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState auth = context.watch<AuthCubit>().state;
    final bool canCreate =
        auth is AuthAuthenticated && auth.canCreate(AppModules.sales);
    final String currency =
        auth is AuthAuthenticated ? auth.settings.currencyCode : 'ETB';

    return Column(
      children: <Widget>[
        TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: <Tab>[
            Tab(
              icon: const Icon(Icons.add_shopping_cart),
              text: l10n.salesNewSale,
            ),
            Tab(
              icon: const Icon(Icons.receipt_long_outlined),
              text: l10n.salesHistory,
            ),
          ],
        ),
        const SizedBox(height: 16),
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
    );
  }

  Widget _buildPosTab(AppLocalizations l10n, String currency, bool canCreate) {
    final String q = _productSearchCtrl.text.trim().toLowerCase();
    final List<Product> filtered = _products.where((Product p) {
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q);
    }).toList();

    final double paidVal = double.tryParse(_paidCtrl.text) ?? _total;
    final bool isCredit = _total - paidVal > 0.009;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(
          flex: 3,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: <Widget>[
                  TextField(
                    controller: _productSearchCtrl,
                    decoration: InputDecoration(
                      hintText: l10n.commonSearch,
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, int i) {
                        final Product p = filtered[i];
                        return ListTile(
                          title: Text(p.name),
                          subtitle: Text(
                            '${l10n.prodSku}: ${p.sku} • ${l10n.prodStock}: ${p.currentQuantity} ${p.unit}',
                          ),
                          trailing: FilledButton.tonal(
                            onPressed:
                                canCreate ? () => _addToCart(p) : null,
                            child: Text(
                              '${p.sellingPrice.toStringAsFixed(2)} $currency',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    '${l10n.salesCurrentSale} (${_cart.length})',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _cart.isEmpty
                        ? Center(child: Text(l10n.salesSelectProducts))
                        : ListView.builder(
                            itemCount: _cart.length,
                            itemBuilder: (_, int i) {
                              final SaleItemInput item = _cart[i];
                              return ListTile(
                                dense: true,
                                title: Text(item.productName),
                                subtitle: Text(
                                  '${item.quantity} ${item.unit} × ${item.unitPrice.toStringAsFixed(2)}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    IconButton(
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          if (item.quantity > 1) {
                                            _cart[i] = SaleItemInput(
                                              productId: item.productId,
                                              productName: item.productName,
                                              unit: item.unit,
                                              quantity: item.quantity - 1,
                                              unitPrice: item.unitPrice,
                                            );
                                          } else {
                                            _cart.removeAt(i);
                                          }
                                          _paidCtrl.text =
                                              _total.toStringAsFixed(2);
                                        });
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                        size: 18,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _cart[i] = SaleItemInput(
                                            productId: item.productId,
                                            productName: item.productName,
                                            unit: item.unit,
                                            quantity: item.quantity + 1,
                                            unitPrice: item.unitPrice,
                                          );
                                          _paidCtrl.text =
                                              _total.toStringAsFixed(2);
                                        });
                                      },
                                    ),
                                    Text(item.lineTotal.toStringAsFixed(2)),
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
                    onChanged: (int? v) =>
                        setState(() => _selectedCustomerId = v),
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
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _paymentMethod,
                    decoration: InputDecoration(
                      labelText: l10n.salesPaymentMethod,
                    ),
                    items: <DropdownMenuItem<String>>[
                      DropdownMenuItem<String>(
                        value: 'cash',
                        child: Text(l10n.salesCash),
                      ),
                      DropdownMenuItem<String>(
                        value: 'bank_transfer',
                        child: Text(l10n.salesBankTransfer),
                      ),
                      DropdownMenuItem<String>(
                        value: 'other',
                        child: Text(l10n.salesOther),
                      ),
                    ],
                    onChanged: (String? v) {
                      if (v != null) setState(() => _paymentMethod = v);
                    },
                  ),
                  if (isCredit) ...<Widget>[
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: TextField(
                            controller: _creditReasonCtrl,
                            decoration: InputDecoration(
                              labelText: l10n.salesCreditReason,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: _dueDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now()
                                  .add(const Duration(days: 365 * 3)),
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
                  Text(
                    '${l10n.commonTotal}: ${_total.toStringAsFixed(2)} $currency',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    onPressed:
                        canCreate && _cart.isNotEmpty && !_submitting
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
          ),
        ),
      ],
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
        Row(
          children: <Widget>[
            SizedBox(
              width: 320,
              child: TextField(
                controller: _historySearchCtrl,
                decoration: InputDecoration(
                  hintText: l10n.commonSearch,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (_) => _load(),
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              tooltip: l10n.commonRefresh,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _sales.isEmpty
              ? Center(child: Text(l10n.salesNoSales))
              : Card(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: DataTable(
                      columns: <DataColumn>[
                        DataColumn(label: Text(l10n.salesReceiptNumber)),
                        DataColumn(label: Text(l10n.commonDate)),
                        DataColumn(label: Text(l10n.navCustomers)),
                        DataColumn(label: Text('${l10n.commonTotal} ($currency)')),
                        DataColumn(
                          label: Text('${l10n.salesPaidAmount} ($currency)'),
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
                              Text(s.customerName ?? l10n.salesWalkInCustomer),
                            ),
                            DataCell(Text(s.totalAmount.toStringAsFixed(2))),
                            DataCell(Text(s.paidAmount.toStringAsFixed(2))),
                            DataCell(Text(s.paymentStatus.toUpperCase())),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.print_outlined),
                                onPressed: auth is AuthAuthenticated
                                    ? () async {
                                        final items =
                                            await _salesRepo.getSaleItems(s.id);
                                        final bytes = await PdfReceiptService
                                            .buildSaleReceipt(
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
      ],
    );
  }
}
