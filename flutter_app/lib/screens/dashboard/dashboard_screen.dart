import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../app/design_tokens.dart';
import '../../models/dashboard.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/sales_trend_chart.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/state_widgets.dart';
import '../../widgets/status_badge.dart';
import '../settings/server_settings_sheet.dart';

final _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
final _compactCurrency = NumberFormat.compactCurrency(symbol: '\$', decimalDigits: 1);

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(dashboardControllerProvider);
    final user = ref.watch(authControllerProvider).user;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => ref.read(dashboardControllerProvider.notifier).fetch(),
          child: _body(context, ref, state, user?.name),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, WidgetRef ref, DashboardState state, String? userName) {
    // First load - nothing to show yet.
    if (state.isLoading && state.data == null) {
      return const DashboardSkeleton();
    }

    // Hard failure with no cached payload to fall back on.
    if (state.error != null && state.data == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.72,
            child: AppErrorWidget(
              error: state.error!,
              onRetry: () => ref.read(dashboardControllerProvider.notifier).fetch(),
              secondaryActionLabel: 'Server settings',
              onSecondaryAction: () => ServerSettingsSheet.show(context),
            ),
          ),
        ],
      );
    }

    final data = state.data;
    if (data == null) {
      return const Center(child: EmptyStateWidget(message: 'No dashboard data yet'));
    }

    final summary = data.summary;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        _Greeting(userName: userName, scope: data.scope),
        Gap.h20,

        // A failed poll doesn't wipe the screen - the last good payload stays
        // up with a note explaining that it may be out of date.
        if (state.isShowingStaleData) ...[
          InlineNotice(
            message: 'Showing last synced data. ${state.error!.message.split('\n').first}',
            icon: Icons.cloud_off_rounded,
          ),
          Gap.h16,
        ],

        _RevenueHero(summary: summary, trend: data.salesTrend),
        Gap.h16,

        _KpiGrid(summary: summary),
        Gap.h16,

        SectionCard(
          title: 'Sales trend',
          subtitle: state.range.label,
          action: _RangeSelector(
            current: state.range,
            onChanged: (r) => ref.read(dashboardControllerProvider.notifier).setRange(r),
          ),
          child: SalesTrendChart(points: data.salesTrend),
        ),
        Gap.h16,

        if (data.statusBreakdown.isNotEmpty) ...[
          SectionCard(
            title: 'Order pipeline',
            subtitle: '${summary.totalOrders} orders all-time',
            child: StatusBreakdownBar(
              slices: data.statusBreakdown
                  .map((s) => (status: s.status, count: s.count, percentage: s.percentage))
                  .toList(),
            ),
          ),
          Gap.h16,
        ],

        SectionCard(
          title: 'Recent orders',
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
          child: data.recentOrders.isEmpty
              ? const EmptyStateWidget(message: 'No recent orders')
              : Column(
                  children: [
                    for (int i = 0; i < data.recentOrders.length; i++) ...[
                      _OrderRow(order: data.recentOrders[i]),
                      if (i != data.recentOrders.length - 1) const RowDivider(),
                    ],
                  ],
                ),
        ),
        Gap.h16,

        SectionCard(
          title: 'Top products',
          subtitle: 'By revenue',
          child: data.topProducts.isEmpty
              ? const EmptyStateWidget(message: 'No product data')
              : _TopProducts(products: data.topProducts),
        ),

        if (data.lowStock.isNotEmpty) ...[
          Gap.h16,
          SectionCard(
            title: 'Needs restocking',
            subtitle: 'At or below reorder level',
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
            child: Column(
              children: [
                for (int i = 0; i < data.lowStock.length; i++) ...[
                  _LowStockRow(item: data.lowStock[i]),
                  if (i != data.lowStock.length - 1) const RowDivider(),
                ],
              ],
            ),
          ),
        ],

        if (state.lastUpdated != null) ...[
          Gap.h20,
          Center(
            child: Text(
              'Updated ${DateFormat.jm().format(state.lastUpdated!)}',
              style: TextStyle(fontSize: 11.5, color: context.palette.textMuted),
            ),
          ),
        ],
      ],
    );
  }
}

class _Greeting extends StatelessWidget {
  final String? userName;
  final String? scope;

  const _Greeting({this.userName, this.scope});

  String get _timeOfDay {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final firstName = (userName ?? '').split(' ').first;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                firstName.isEmpty ? _timeOfDay : '$_timeOfDay, $firstName',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (scope != null) ...[
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(Icons.storefront_outlined, size: 13, color: palette.textMuted),
                    const SizedBox(width: 5),
                    Text(
                      scope!,
                      style: TextStyle(fontSize: 12.5, color: palette.textMuted),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: palette.brand.withOpacity(0.12),
            borderRadius: BorderRadius.circular(13),
          ),
          alignment: Alignment.center,
          child: Text(
            firstName.isEmpty ? '?' : firstName[0].toUpperCase(),
            style: TextStyle(
              color: palette.brand,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// The headline figure. One number gets to be big; everything else is support.
class _RevenueHero extends StatelessWidget {
  final DashboardSummary summary;
  final List<SalesPoint> trend;

  const _RevenueHero({required this.summary, required this.trend});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Revenue · last 30 days',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: palette.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                DeltaChip(value: summary.deltas.monthSalesPct),
              ],
            ),
            Gap.h12,
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                _currency.format(summary.monthSales),
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.1,
                  color: palette.textPrimary,
                ),
              ),
            ),
            Gap.h4,
            Text(
              summary.deltas.monthSalesPct == null
                  ? 'No prior period to compare'
                  : 'vs ${_currency.format(_previousPeriod(summary))} previous period',
              style: TextStyle(fontSize: 12, color: palette.textMuted),
            ),
            Gap.h16,
            Sparkline(points: trend, color: palette.brand),
            Gap.h12,
            Row(
              children: [
                _MiniStat(
                  label: 'Today',
                  value: _currency.format(summary.todaySales),
                ),
                _VerticalRule(),
                _MiniStat(
                  label: 'This week',
                  value: _currency.format(summary.weekSales),
                ),
                _VerticalRule(),
                _MiniStat(
                  label: 'Avg. order',
                  value: _currency.format(summary.averageOrderValue),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Back-computes the previous period's revenue from the reported delta, so
  /// the comparison line shows a real figure rather than just a percentage.
  double _previousPeriod(DashboardSummary s) {
    final pct = s.deltas.monthSalesPct;
    if (pct == null) return 0;
    return s.monthSales / (1 + pct / 100);
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;

  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: palette.textMuted)),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: palette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalRule extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 26,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: context.palette.border,
    );
  }
}

class _KpiGrid extends StatelessWidget {
  final DashboardSummary summary;
  const _KpiGrid({required this.summary});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.52,
      children: [
        StatCard(
          label: 'Total orders',
          value: NumberFormat.decimalPattern().format(summary.totalOrders),
          icon: Icons.receipt_long_outlined,
          accentColor: palette.brand,
          deltaPct: summary.deltas.monthOrdersPct,
        ),
        StatCard(
          label: 'Gross profit',
          value: _compactCurrency.format(summary.profit),
          icon: Icons.trending_up_rounded,
          accentColor: palette.success,
          deltaPct: summary.deltas.monthProfitPct,
          footnote: '${summary.marginPct.toStringAsFixed(1)}% margin',
        ),
        StatCard(
          label: 'Awaiting fulfilment',
          value: '${summary.pendingOrders}',
          icon: Icons.pending_actions_rounded,
          accentColor: palette.warning,
          // A growing backlog is a problem, so up is not "good" here.
          upIsGood: false,
        ),
        StatCard(
          label: 'Customers',
          value: '${summary.totalCustomers}',
          icon: Icons.people_outline_rounded,
          accentColor: palette.info,
          footnote: '${summary.activeCustomers} active this month',
        ),
      ],
    );
  }
}

class _RangeSelector extends StatelessWidget {
  final TrendRange current;
  final ValueChanged<TrendRange> onChanged;

  const _RangeSelector({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: TrendRange.values.map((range) {
          final selected = range == current;
          return GestureDetector(
            onTap: () => onChanged(range),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? palette.surface : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: selected ? palette.border : Colors.transparent,
                ),
              ),
              child: Text(
                range.shortLabel,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? palette.brand : palette.textMuted,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  final RecentOrder order;
  const _OrderRow({required this.order});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: palette.surfaceMuted,
              borderRadius: BorderRadius.circular(11),
            ),
            alignment: Alignment.center,
            child: Text(
              _initials(order.customerName),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: palette.textSecondary,
              ),
            ),
          ),
          Gap.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.customerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  order.productName == null
                      ? '#${order.id}'
                      : '#${order.id} · ${order.productName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: palette.textMuted),
                ),
              ],
            ),
          ),
          Gap.w8,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _currency.format(order.amount),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              StatusBadge(status: order.status, compact: true),
            ],
          ),
        ],
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

/// Ranked list with a proportional bar per row. The bar is scaled against the
/// top seller, so it reads as "share of the leader" rather than an absolute.
class _TopProducts extends StatelessWidget {
  final List<TopProduct> products;
  const _TopProducts({required this.products});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final maxRevenue = products
        .map((p) => p.revenue)
        .fold<double>(0, (a, b) => a > b ? a : b);

    return Column(
      children: [
        for (int i = 0; i < products.length; i++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        products[i].name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    Gap.w8,
                    Text(
                      _currency.format(products[i].revenue),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: maxRevenue == 0 ? 0 : products[i].revenue / maxRevenue,
                          minHeight: 6,
                          backgroundColor: palette.surfaceMuted,
                          valueColor: AlwaysStoppedAnimation(
                            palette.brand.withOpacity(1 - (i * 0.13)),
                          ),
                        ),
                      ),
                    ),
                    Gap.w12,
                    Text(
                      '${products[i].unitsSold} sold',
                      style: TextStyle(fontSize: 11.5, color: palette.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _LowStockRow extends StatelessWidget {
  final LowStockItem item;
  const _LowStockRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = item.isOutOfStock ? palette.danger : palette.warning;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          IconTile(
            icon: item.isOutOfStock
                ? Icons.remove_shopping_cart_outlined
                : Icons.inventory_2_outlined,
            color: color,
            size: 34,
          ),
          Gap.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.sku} · reorder at ${item.reorderLevel}',
                  style: TextStyle(fontSize: 11.5, color: palette.textMuted),
                ),
              ],
            ),
          ),
          StatusBadge(
            status: item.isOutOfStock ? 'out_of_stock' : 'low_stock',
            compact: true,
          ),
        ],
      ),
    );
  }
}
