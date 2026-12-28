import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/service_locator.dart';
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
    final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            SizedBox(
              width: 240,
              child: DropdownButtonFormField<String?>(
                initialValue: _typeFilter,
                decoration: const InputDecoration(labelText: 'Movement Type'),
                items: const <DropdownMenuItem<String?>>[
                  DropdownMenuItem<String?>(value: null, child: Text('All')),
                  DropdownMenuItem<String?>(
                    value: 'initial_stock',
                    child: Text('Initial Stock'),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'stock_in',
                    child: Text('Stock In'),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'stock_out',
                    child: Text('Stock Out'),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'sale',
                    child: Text('Sale'),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'reconciliation',
                    child: Text('Reconciliation'),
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
              tooltip: 'Refresh',
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _movements.isEmpty
                  ? const Center(child: Text('No stock movements recorded'))
                  : Card(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: DataTable(
                          columns: const <DataColumn>[
                            DataColumn(label: Text('Date & Time')),
                            DataColumn(label: Text('Product')),
                            DataColumn(label: Text('Type')),
                            DataColumn(label: Text('Prev')),
                            DataColumn(label: Text('+Added')),
                            DataColumn(label: Text('-Removed')),
                            DataColumn(label: Text('New')),
                            DataColumn(label: Text('User')),
                            DataColumn(label: Text('Reason')),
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
      ],
    );
  }
}
