import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../app/design_tokens.dart';
import '../models/dashboard.dart';

/// Revenue over time.
///
/// One series, so no legend is needed - the card title names it. Grid and axes
/// are deliberately recessive; the line is the only thing at full contrast.
/// Values appear on touch rather than as labels on every point.
class SalesTrendChart extends StatelessWidget {
  final List<SalesPoint> points;
  final double height;

  const SalesTrendChart({super.key, required this.points, this.height = 210});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'No sales in this period',
            style: TextStyle(color: palette.textMuted, fontSize: 13),
          ),
        ),
      );
    }

    final maxValue = points.map((p) => p.total).fold<double>(0, (a, b) => a > b ? a : b);
    // A flat all-zero series would otherwise collapse to a degenerate axis.
    final maxY = maxValue == 0 ? 10.0 : maxValue * 1.18;

    final spots = <FlSpot>[
      for (int i = 0; i < points.length; i++) FlSpot(i.toDouble(), points[i].total),
    ];

    // Aim for ~5 x-labels regardless of range, so 7-day and 90-day windows
    // both stay legible.
    final labelInterval = (points.length / 5).ceilToDouble().clamp(1.0, 1000.0);

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY / 4,
            getDrawingHorizontalLine: (_) => FlLine(
              color: palette.gridLine,
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 42,
                interval: maxY / 4,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(
                      _compact(value),
                      style: TextStyle(
                        fontSize: 10.5,
                        color: palette.axisLabel,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      textAlign: TextAlign.right,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 26,
                interval: labelInterval,
                getTitlesWidget: (value, meta) {
                  final idx = value.round();
                  if (idx < 0 || idx >= points.length) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      DateFormat('d MMM').format(points[idx].date),
                      style: TextStyle(fontSize: 10.5, color: palette.axisLabel),
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.22,
              preventCurveOverShooting: true,
              color: palette.brand,
              barWidth: 2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    palette.brand.withOpacity(0.26),
                    palette.brand.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            handleBuiltInTouches: true,
            getTouchedSpotIndicator: (barData, indexes) {
              return indexes.map((_) {
                return TouchedSpotIndicatorData(
                  FlLine(color: palette.brand.withOpacity(0.35), strokeWidth: 1),
                  FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                      radius: 4.5,
                      color: palette.brand,
                      // 2px surface ring keeps the marker legible over the fill.
                      strokeWidth: 2,
                      strokeColor: palette.surface,
                    ),
                  ),
                );
              }).toList();
            },
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => palette.textPrimary,
              tooltipRoundedRadius: 10,
              tooltipPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              getTooltipItems: (touchedSpots) => touchedSpots.map((s) {
                final point = points[s.x.toInt().clamp(0, points.length - 1)];
                return LineTooltipItem(
                  NumberFormat.currency(symbol: '\$', decimalDigits: 0).format(point.total),
                  TextStyle(
                    color: palette.surface,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                  children: [
                    TextSpan(
                      text: '\n${DateFormat('EEE, d MMM').format(point.date)}',
                      style: TextStyle(
                        color: palette.surface.withOpacity(0.75),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  static String _compact(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}k';
    return value.toStringAsFixed(0);
  }
}

/// Compact trend line for the hero card - no axes, no grid, no interaction.
/// It signals shape only; the exact figures live in the chart below it.
class Sparkline extends StatelessWidget {
  final List<SalesPoint> points;
  final Color color;
  final double height;

  const Sparkline({
    super.key,
    required this.points,
    required this.color,
    this.height = 46,
  });

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) return SizedBox(height: height);

    final maxValue = points.map((p) => p.total).fold<double>(0, (a, b) => a > b ? a : b);

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxValue == 0 ? 10 : maxValue * 1.15,
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (int i = 0; i < points.length; i++)
                  FlSpot(i.toDouble(), points[i].total),
              ],
              isCurved: true,
              curveSmoothness: 0.25,
              preventCurveOverShooting: true,
              color: color,
              barWidth: 2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [color.withOpacity(0.28), color.withOpacity(0.0)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
