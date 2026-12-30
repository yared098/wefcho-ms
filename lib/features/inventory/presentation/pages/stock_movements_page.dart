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
  final TextEditingController _searchCtrl = TextEditingController();
  bool _loading = true;
  List<StockMovement> _movements = <StockMovement>[];
  String? _typeFilter;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final List<StockMovement> items = await _repo.listStockMovements(
      movementType: _typeFilter,
      query: _searchCtrl.text,
      date: _selectedDate,
    );
    if (mounted) {
      setState(() {
        _movements = items;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');
    final double narrowWidth = MediaQuery.sizeOf(context).width - 24;
    final bool compact = narrowWidth < 400;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            SizedBox(
              width: compact ? narrowWidth : 340,
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: l10n.commonSearch,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchCtrl.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.commonClear,
                          onPressed: () {
                            _searchCtrl.clear();
                            _load();
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
                onChanged: (_) => _load(),
              ),
            ),
            SizedBox(
              width: compact ? narrowWidth : 250,
              child: DropdownButtonFormField<String?>(
                initialValue: _typeFilter,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.whMovementType),
                items: <DropdownMenuItem<String?>>[
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(
                      l10n.commonAll,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'initial_stock',
                    child: Text(
                      l10n.prodInitialQty,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'stock_in',
                    child: Text(
                      l10n.whStockIn,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'stock_out',
                    child: Text(
                      l10n.whStockOut,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'sale',
                    child: Text(
                      l10n.navSales,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'reconciliation',
                    child: Text(
                      l10n.whReconciliation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                onChanged: (String? v) {
                  _typeFilter = v;
                  _load();
                },
              ),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final DateTime now = DateTime.now();
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate ?? now,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setState(() => _selectedDate = picked);
                  _load();
                }
              },
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(
                _selectedDate == null
                    ? l10n.commonDate
                    : DateFormat.yMMMd().format(_selectedDate!),
              ),
            ),
            if (_selectedDate != null)
              IconButton(
                tooltip: l10n.commonClear,
                onPressed: () {
                  setState(() => _selectedDate = null);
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
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _movements.isEmpty
              ? Center(child: Text(l10n.dashNoMovements))
              : Card(
                  child: MediaQuery.sizeOf(context).width < 640
                      ? ListView.separated(
                          padding: const EdgeInsets.all(8),
                          itemCount: _movements.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 6),
                          itemBuilder: (BuildContext context, int i) {
                            final StockMovement movement = _movements[i];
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
                                            movement.productName,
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
                                          label: Text(movement.movementType),
                                          visualDensity: VisualDensity.compact,
                                          padding: EdgeInsets.zero,
                                        ),
                                      ],
                                    ),
                                    Text(
                                      fmt.format(movement.createdAt),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 14,
                                      runSpacing: 3,
                                      children: <Widget>[
                                        Text(
                                          'Prev: ${movement.previousQuantity}',
                                        ),
                                        Text('+${movement.addedQuantity}'),
                                        Text('-${movement.removedQuantity}'),
                                        Text(
                                          '${l10n.commonTotal}: ${movement.newQuantity} ${movement.productUnit}',
                                        ),
                                      ],
                                    ),
                                    if (movement.reason?.isNotEmpty ==
                                        true) ...<Widget>[
                                      const SizedBox(height: 4),
                                      Text(
                                        movement.reason!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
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
