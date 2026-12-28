import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/service_locator.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../../inventory/domain/entities/inventory_entities.dart';
import '../../../sales/domain/entities/sales_entities.dart';
import '../../data/dashboard_repository.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final DashboardRepository _repo = sl<DashboardRepository>();
  bool _loading = true;
  DashboardSummary? _summary;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final DashboardSummary summary = await _repo.loadSummary();
    if (mounted) {
      setState(() {
        _summary = summary;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthState auth = context.watch<AuthCubit>().state;
    final String currency =
        auth is AuthAuthenticated ? auth.settings.currencyCode : 'ETB';

    if (_loading || _summary == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final DashboardSummary s = _summary!;
    final DateFormat fmt = DateFormat('yyyy-MM-dd');

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              OutlinedButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh Dashboard'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: <Widget>[
              _KpiCard(
                label: 'Registered Products',
                value: '${s.totalProducts}',
                icon: Icons.inventory_2_outlined,
              ),
              _KpiCard(
                label: 'Total Stock Qty',
                value: s.totalStockQuantity.toStringAsFixed(1),
                icon: Icons.layers_outlined,
              ),
              _KpiCard(
                label: 'Low Stock',
                value: '${s.lowStockProducts}',
                icon: Icons.warning_amber_outlined,
                accent: Colors.orange,
              ),
              _KpiCard(
                label: 'Out of Stock',
                value: '${s.outOfStockProducts}',
                icon: Icons.error_outline,
                accent: Theme.of(context).colorScheme.error,
              ),
              _KpiCard(
                label: 'Sales Today',
                value: '${s.salesToday.toStringAsFixed(2)} $currency',
                icon: Icons.today_outlined,
              ),
              _KpiCard(
                label: 'Sales This Month',
                value: '${s.salesThisMonth.toStringAsFixed(2)} $currency',
                icon: Icons.calendar_month_outlined,
              ),
              _KpiCard(
                label: 'Total Revenue',
                value: '${s.totalRevenue.toStringAsFixed(2)} $currency',
                icon: Icons.trending_up_outlined,
              ),
              _KpiCard(
                label: 'Outstanding Credit',
                value:
                    '${s.totalOutstandingCredit.toStringAsFixed(2)} $currency',
                icon: Icons.credit_score_outlined,
                accent: Theme.of(context).colorScheme.error,
              ),
              _KpiCard(
                label: 'Payments Collected',
                value:
                    '${s.totalPaymentsCollected.toStringAsFixed(2)} $currency',
                icon: Icons.payments_outlined,
                accent: Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Daily Sales ($currency)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 220,
                          child: s.dailySalesSeries.isEmpty
                              ? const Center(child: Text('No sales data yet'))
                              : BarChart(
                                  BarChartData(
                                    barGroups: s.dailySalesSeries
                                        .asMap()
                                        .entries
                                        .map(
                                          (MapEntry<int, ChartPoint> e) =>
                                              BarChartGroupData(
                                            x: e.key,
                                            barRods: <BarChartRodData>[
                                              BarChartRodData(
                                                toY: e.value.value,
                                                width: 18,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .primary,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                            ],
                                          ),
                                        )
                                        .toList(),
                                    titlesData: FlTitlesData(
                                      topTitles: const AxisTitles(),
                                      rightTitles: const AxisTitles(),
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget:
                                              (double value, TitleMeta meta) {
                                            final int idx = value.toInt();
                                            if (idx < 0 ||
                                                idx >=
                                                    s.dailySalesSeries.length) {
                                              return const SizedBox.shrink();
                                            }
                                            return Text(
                                              s.dailySalesSeries[idx].label,
                                              style:
                                                  const TextStyle(fontSize: 10),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Top Product Sales ($currency)',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 220,
                          child: s.topProductSales.isEmpty
                              ? const Center(child: Text('No product sales yet'))
                              : BarChart(
                                  BarChartData(
                                    barGroups: s.topProductSales
                                        .asMap()
                                        .entries
                                        .map(
                                          (MapEntry<int, ChartPoint> e) =>
                                              BarChartGroupData(
                                            x: e.key,
                                            barRods: <BarChartRodData>[
                                              BarChartRodData(
                                                toY: e.value.value,
                                                width: 18,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .secondary,
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                            ],
                                          ),
                                        )
                                        .toList(),
                                    titlesData: FlTitlesData(
                                      topTitles: const AxisTitles(),
                                      rightTitles: const AxisTitles(),
                                      bottomTitles: AxisTitles(
                                        sideTitles: SideTitles(
                                          showTitles: true,
                                          getTitlesWidget:
                                              (double value, TitleMeta meta) {
                                            final int idx = value.toInt();
                                            if (idx < 0 ||
                                                idx >=
                                                    s.topProductSales.length) {
                                              return const SizedBox.shrink();
                                            }
                                            final String name =
                                                s.topProductSales[idx].label;
                                            return Text(
                                              name.length > 8
                                                  ? '${name.substring(0, 8)}..'
                                                  : name,
                                              style:
                                                  const TextStyle(fontSize: 10),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Recent Sales',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (s.recentSales.isEmpty)
                          const Text('No recent sales')
                        else
                          ...s.recentSales.map(
                            (SaleRecord sale) => ListTile(
                              dense: true,
                              title: Text(sale.receiptNumber),
                              subtitle: Text(
                                sale.customerName ?? 'Walk-in Customer',
                              ),
                              trailing: Text(
                                '${sale.totalAmount.toStringAsFixed(2)} $currency',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Recent Stock Movements',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (s.recentMovements.isEmpty)
                          const Text('No stock movements')
                        else
                          ...s.recentMovements.map(
                            (StockMovement m) => ListTile(
                              dense: true,
                              title: Text(m.productName),
                              subtitle: Text(m.movementType),
                              trailing: Text(
                                '${m.previousQuantity} → ${m.newQuantity} ${m.productUnit}',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Upcoming Payment Deadlines',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (s.upcomingDeadlines.isEmpty)
                          const Text('No pending credit deadlines')
                        else
                          ...s.upcomingDeadlines.map(
                            (CreditTransaction c) => ListTile(
                              dense: true,
                              title: Text(c.customerName),
                              subtitle: Text('Due: ${fmt.format(c.dueDate)}'),
                              trailing: Text(
                                '${c.outstandingBalance.toStringAsFixed(2)} $currency',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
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
      width: 215,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 26, color: accent ?? theme.colorScheme.primary),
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
                      style: theme.textTheme.titleSmall?.copyWith(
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
