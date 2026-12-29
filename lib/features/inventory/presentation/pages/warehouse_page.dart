import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_modules.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/widgets/right_side_sheet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/repositories/inventory_repository.dart';
import '../../domain/entities/inventory_entities.dart';

class WarehousePage extends StatefulWidget {
  const WarehousePage({super.key});

  @override
  State<WarehousePage> createState() => _WarehousePageState();
}

class _WarehousePageState extends State<WarehousePage> {
  final InventoryRepository _repo = sl<InventoryRepository>();
  bool _loading = true;
  InventoryValuation? _valuation;
  List<Product> _products = <Product>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final InventoryValuation val = await _repo.getInventoryValuation();
    final List<Product> prods = await _repo.listProducts();
    if (mounted) {
      setState(() {
        _valuation = val;
        _products = prods;
        _loading = false;
      });
    }
  }

  Future<void> _showStockSheet(Product product, String initialType) async {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return;
    final AppLocalizations l10n = AppLocalizations.of(context);

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    String movementType = initialType;
    final TextEditingController qtyCtrl = TextEditingController(
      text: initialType == 'reconciliation'
          ? product.currentQuantity.toString()
          : '',
    );
    final TextEditingController reasonCtrl = TextEditingController();
    String? error;

    final bool? saved = await showRightSideSheet<bool>(
      context: context,
      width: 460,
      title: '${product.name} (${product.currentQuantity} ${product.unit})',
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            final bool isReconcile = movementType == 'reconciliation';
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
                          DropdownButtonFormField<String>(
                            initialValue: movementType,
                            decoration: InputDecoration(
                              labelText: l10n.whMovementType,
                            ),
                            items: <DropdownMenuItem<String>>[
                              DropdownMenuItem<String>(
                                value: 'stock_in',
                                child: Text(l10n.whStockIn),
                              ),
                              DropdownMenuItem<String>(
                                value: 'stock_out',
                                child: Text(l10n.whStockOut),
                              ),
                              DropdownMenuItem<String>(
                                value: 'reconciliation',
                                child: Text(l10n.whReconciliation),
                              ),
                            ],
                            onChanged: (String? v) {
                              if (v != null) {
                                setSheetState(() => movementType = v);
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: qtyCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: isReconcile
                                  ? '${l10n.whCountedQty} (${product.unit})'
                                  : '${l10n.whQuantity} (${product.unit})',
                            ),
                            validator: (String? v) {
                              final double? parsed = double.tryParse(v ?? '');
                              if (parsed == null || parsed < 0) {
                                return l10n.validationInvalidNumber;
                              }
                              if (!isReconcile && parsed == 0) {
                                return l10n.validationInvalidNumber;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: reasonCtrl,
                            decoration: InputDecoration(
                              labelText: l10n.whReason,
                            ),
                            validator: (String? v) =>
                                (v == null || v.trim().isEmpty)
                                    ? l10n.validationRequired
                                    : null,
                          ),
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
                          final double val = double.parse(qtyCtrl.text);
                          try {
                            await _repo.recordStockMovement(
                              productId: product.id,
                              movementType: movementType,
                              deltaQuantity: isReconcile ? null : val,
                              targetNewQuantity: isReconcile ? val : null,
                              reason: reasonCtrl.text,
                              actorUserId: auth.user.id,
                              allowNegativeStock:
                                  auth.settings.allowNegativeStock,
                            );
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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState auth = context.watch<AuthCubit>().state;
    final String currency =
        auth is AuthAuthenticated ? auth.settings.currencyCode : 'ETB';
    final bool canEdit =
        auth is AuthAuthenticated && auth.canEdit(AppModules.warehouse);

    if (_loading || _valuation == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final InventoryValuation val = _valuation!;
    final List<Product> alertProducts = _products
        .where((Product p) => p.isOutOfStock || p.isLowStock)
        .toList();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: <Widget>[
              _StatCard(
                label: l10n.whActiveProducts,
                value: val.totalProducts.toString(),
                icon: Icons.inventory_2_outlined,
              ),
              _StatCard(
                label: l10n.whTotalUnits,
                value: val.totalQuantity.toStringAsFixed(1),
                icon: Icons.layers_outlined,
              ),
              _StatCard(
                label: l10n.whCostValuation,
                value: '${val.totalCostValue.toStringAsFixed(2)} $currency',
                icon: Icons.account_balance_wallet_outlined,
              ),
              _StatCard(
                label: l10n.whRetailValuation,
                value: '${val.totalRetailValue.toStringAsFixed(2)} $currency',
                icon: Icons.sell_outlined,
              ),
              _StatCard(
                label: l10n.whLowStockAlerts,
                value: val.lowStockCount.toString(),
                icon: Icons.warning_amber_outlined,
                accent: Colors.orange,
              ),
              _StatCard(
                label: l10n.whOutOfStock,
                value: val.outOfStockCount.toString(),
                icon: Icons.error_outline,
                accent: Theme.of(context).colorScheme.error,
              ),
            ],
          ),
          if (alertProducts.isNotEmpty) ...<Widget>[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${l10n.whStockAlerts} (${alertProducts.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: alertProducts.map((Product p) {
                        return ActionChip(
                          avatar: Icon(
                            p.isOutOfStock
                                ? Icons.error_outline
                                : Icons.warning_amber_outlined,
                            size: 18,
                            color: p.isOutOfStock
                                ? Theme.of(context).colorScheme.error
                                : Colors.orange,
                          ),
                          label: Text(
                            '${p.name}: ${p.currentQuantity} ${p.unit}',
                          ),
                          onPressed: canEdit
                              ? () => _showStockSheet(p, 'stock_in')
                              : null,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.whStockLevels,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                    columns: <DataColumn>[
                      DataColumn(label: Text(l10n.prodName)),
                      DataColumn(label: Text(l10n.prodSku)),
                      DataColumn(label: Text(l10n.prodStock)),
                      DataColumn(label: Text(l10n.prodMinStock)),
                      DataColumn(label: Text(l10n.commonActions)),
                    ],
                    rows: _products.map((Product p) {
                      return DataRow(
                        cells: <DataCell>[
                          DataCell(Text(p.name)),
                          DataCell(Text(p.sku)),
                          DataCell(Text('${p.currentQuantity} ${p.unit}')),
                          DataCell(Text('${p.minimumStockLevel} ${p.unit}')),
                          DataCell(
                            canEdit
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      TextButton.icon(
                                        onPressed: () =>
                                            _showStockSheet(p, 'stock_in'),
                                        icon: const Icon(
                                          Icons.add_circle_outline,
                                          size: 18,
                                        ),
                                        label: Text(l10n.whIn),
                                      ),
                                      TextButton.icon(
                                        onPressed: () =>
                                            _showStockSheet(p, 'stock_out'),
                                        icon: const Icon(
                                          Icons.remove_circle_outline,
                                          size: 18,
                                        ),
                                        label: Text(l10n.whOut),
                                      ),
                                      TextButton.icon(
                                        onPressed: () => _showStockSheet(
                                          p,
                                          'reconciliation',
                                        ),
                                        icon: const Icon(
                                          Icons.fact_check_outlined,
                                          size: 18,
                                        ),
                                        label: Text(l10n.whCount),
                                      ),
                                    ],
                                  )
                                : const Text('-'),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 28, color: accent ?? theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
