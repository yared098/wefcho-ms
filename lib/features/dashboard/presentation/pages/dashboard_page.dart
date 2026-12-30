import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/constants/app_modules.dart';
import '../../../../core/navigation/app_routes.dart';
import '../../../../l10n/app_localizations.dart';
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
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState auth = context.watch<AuthCubit>().state;
    final String currency = auth is AuthAuthenticated
        ? auth.settings.currencyCode
        : 'ETB';

    if (_loading || _summary == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final DashboardSummary s = _summary!;
    final DateFormat fmt = DateFormat('yyyy-MM-dd');

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        final bool isWide = width >= 860;
        final double kpiWidth = width < 720 ? (width - 14) / 2 : 215;

        final List<Widget> chartCards = <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${l10n.dashDailySalesChart} ($currency)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: s.dailySalesSeries.isEmpty
                        ? Center(child: Text(l10n.dashNoSalesYet))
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
                                            style: const TextStyle(
                                              fontSize: 10,
                                            ),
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${l10n.dashTopProductsChart} ($currency)',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 220,
                    child: s.topProductSales.isEmpty
                        ? Center(child: Text(l10n.dashNoProductSales))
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
                                              idx >= s.topProductSales.length) {
                                            return const SizedBox.shrink();
                                          }
                                          final String name =
                                              s.topProductSales[idx].label;
                                          return Text(
                                            name.length > 8
                                                ? '${name.substring(0, 8)}..'
                                                : name,
                                            style: const TextStyle(
                                              fontSize: 10,
                                            ),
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
        ];

        final List<Widget> activityCards = <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.dashRecentSales,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (s.recentSales.isEmpty)
                    Text(l10n.dashNoRecentSales)
                  else
                    ...s.recentSales.map(
                      (SaleRecord sale) => ListTile(
                        dense: true,
                        title: Text(sale.receiptNumber),
                        subtitle: Text(
                          sale.customerName ?? l10n.salesWalkInCustomer,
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.dashRecentMovements,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (s.recentMovements.isEmpty)
                    Text(l10n.dashNoMovements)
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
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    l10n.dashUpcomingDeadlines,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (s.upcomingDeadlines.isEmpty)
                    Text(l10n.dashNoDeadlines)
                  else
                    ...s.upcomingDeadlines.map(
                      (CreditTransaction c) => ListTile(
                        dense: true,
                        title: Text(c.customerName),
                        subtitle: Text(
                          '${l10n.creditDueDate}: ${fmt.format(c.dueDate)}',
                        ),
                        trailing: Text(
                          '${c.outstandingBalance.toStringAsFixed(2)} $currency',
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ];

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    l10n.navDashboard,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  if (auth is AuthAuthenticated &&
                      auth.canView(AppModules.reports))
                    IconButton(
                      tooltip: l10n.navReports,
                      onPressed: () => context.go(AppRoutes.reports),
                      icon: const Icon(Icons.assessment_outlined),
                    ),
                  if (auth is AuthAuthenticated &&
                      auth.canView(AppModules.notifications))
                    IconButton(
                      tooltip: l10n.navNotifications,
                      onPressed: () => context.go(AppRoutes.notifications),
                      icon: const Icon(Icons.notifications_outlined),
                    ),
                  OutlinedButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh),
                    label: Text(l10n.dashRefresh),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: <Widget>[
                  _KpiCard(
                    width: kpiWidth,
                    label: l10n.dashRegisteredProducts,
                    value: '${s.totalProducts}',
                    icon: Icons.inventory_2_outlined,
                  ),
                  _KpiCard(
                    width: kpiWidth,
                    label: l10n.dashTotalStockQty,
                    value: s.totalStockQuantity.toStringAsFixed(1),
                    icon: Icons.layers_outlined,
                  ),
                  _KpiCard(
                    width: kpiWidth,
                    label: l10n.dashLowStock,
                    value: '${s.lowStockProducts}',
                    icon: Icons.warning_amber_outlined,
                    accent: Colors.orange,
                  ),
                  _KpiCard(
                    width: kpiWidth,
                    label: l10n.dashOutOfStock,
                    value: '${s.outOfStockProducts}',
                    icon: Icons.error_outline,
                    accent: Theme.of(context).colorScheme.error,
                  ),
                  _KpiCard(
                    width: kpiWidth,
                    label: l10n.dashSalesToday,
                    value: '${s.salesToday.toStringAsFixed(2)} $currency',
                    icon: Icons.today_outlined,
                  ),
                  _KpiCard(
                    width: kpiWidth,
                    label: l10n.dashSalesMonth,
                    value: '${s.salesThisMonth.toStringAsFixed(2)} $currency',
                    icon: Icons.calendar_month_outlined,
                  ),
                  _KpiCard(
                    width: kpiWidth,
                    label: l10n.dashTotalRevenue,
                    value: '${s.totalRevenue.toStringAsFixed(2)} $currency',
                    icon: Icons.trending_up_outlined,
                  ),
                  _KpiCard(
                    width: kpiWidth,
                    label: l10n.dashOutstandingCredit,
                    value:
                        '${s.totalOutstandingCredit.toStringAsFixed(2)} $currency',
                    icon: Icons.credit_score_outlined,
                    accent: Theme.of(context).colorScheme.error,
                  ),
                  _KpiCard(
                    width: kpiWidth,
                    label: l10n.dashPaymentsCollected,
                    value:
                        '${s.totalPaymentsCollected.toStringAsFixed(2)} $currency',
                    icon: Icons.payments_outlined,
                    accent: Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: chartCards[0]),
                    const SizedBox(width: 16),
                    Expanded(child: chartCards[1]),
                  ],
                )
              else ...<Widget>[
                chartCards[0],
                const SizedBox(height: 16),
                chartCards[1],
              ],
              const SizedBox(height: 20),
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: activityCards[0]),
                    const SizedBox(width: 16),
                    Expanded(child: activityCards[1]),
                    const SizedBox(width: 16),
                    Expanded(child: activityCards[2]),
                  ],
                )
              else ...<Widget>[
                activityCards[0],
                const SizedBox(height: 16),
                activityCards[1],
                const SizedBox(height: 16),
                activityCards[2],
              ],
            ],
          ),
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
    this.accent,
  });

  final double width;
  final String label;
  final String value;
  final IconData icon;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(
            MediaQuery.sizeOf(context).width < 600 ? 10 : 14,
          ),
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
