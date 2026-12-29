import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/repositories/inventory_repository.dart';
import '../../domain/entities/inventory_entities.dart';

class StockMovementsPage extends StatefulWidget {
  const StockMovementsPage({super.key});

  @override
  State<StockMovementsPage> createState() => _StockMovementsPageState();
}

class _StockMovementsPageState extends State<StockMovementsPage> {
  final InventoryRepository _repo = sl<InventoryRepository>();
  bool _loading = true;
  List<StockMovement> _movements = <StockMovement>[];
  String? _typeFilter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final List<StockMovement> items = await _repo.listStockMovements(
      movementType: _typeFilter,
    );
    if (mounted) {
      setState(() {
        _movements = items;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            SizedBox(
              width: 260,
              child: DropdownButtonFormField<String?>(
                initialValue: _typeFilter,
                decoration: InputDecoration(labelText: l10n.whMovementType),
                items: <DropdownMenuItem<String?>>[
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.commonAll),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'initial_stock',
                    child: Text(l10n.prodInitialQty),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'stock_in',
                    child: Text(l10n.whStockIn),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'stock_out',
                    child: Text(l10n.whStockOut),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'sale',
                    child: Text(l10n.navSales),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'reconciliation',
                    child: Text(l10n.whReconciliation),
                  ),
                ],
                onChanged: (String? v) {
                  _typeFilter = v;
                  _load();
                },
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
        const SizedBox(height: 16),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _movements.isEmpty
                  ? Center(child: Text(l10n.dashNoMovements))
                  : Card(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                          columns: <DataColumn>[
                            DataColumn(label: Text(l10n.commonDate)),
                            DataColumn(label: Text(l10n.prodName)),
                            DataColumn(label: Text(l10n.whMovementType)),
                            const DataColumn(label: Text('Prev')),
                            DataColumn(label: Text('+${l10n.whIn}')),
                            DataColumn(label: Text('-${l10n.whOut}')),
                            const DataColumn(label: Text('New')),
                            DataColumn(label: Text(l10n.authUsername)),
                            DataColumn(label: Text(l10n.whReason)),
                          ],
                          rows: _movements.map((StockMovement m) {
                            return DataRow(
                              cells: <DataCell>[
                                DataCell(Text(fmt.format(m.createdAt))),
                                DataCell(Text(m.productName)),
                                DataCell(Text(m.movementType)),
                                DataCell(Text('${m.previousQuantity}')),
                                DataCell(Text('${m.addedQuantity}')),
                                DataCell(Text('${m.removedQuantity}')),
                                DataCell(
                                  Text('${m.newQuantity} ${m.productUnit}'),
                                ),
                                DataCell(Text(m.username ?? 'system')),
                                DataCell(Text(m.reason ?? '-')),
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
