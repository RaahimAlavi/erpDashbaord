import 'package:flutter/material.dart';
import '../app/design_tokens.dart';
import 'app_card.dart';
import 'status_badge.dart';

/// KPI tile: icon, value, label, optional period-over-period delta.
///
/// The value stays in primary ink - only the small icon tile carries the
/// accent colour. Colouring the number too would make six tiles compete for
/// attention and imply a status the figure doesn't have.
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;

  /// Percentage change vs the previous period. Null renders no chip.
  final double? deltaPct;

  /// False for metrics where an increase is bad (pending orders, refunds).
  final bool upIsGood;

  /// Extra context under the label, e.g. "vs last 30 days".
  final String? footnote;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    this.deltaPct,
    this.upIsGood = true,
    this.footnote,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconTile(icon: icon, color: accentColor, size: 34),
                const Spacer(),
                DeltaChip(value: deltaPct, upIsGood: upIsGood, compact: true),
              ],
            ),
            const Spacer(),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: palette.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                color: palette.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (footnote != null) ...[
              const SizedBox(height: 2),
              Text(
                footnote!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 10.5, color: palette.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Horizontal 100% stacked bar showing order-pipeline composition, with a
/// legend beneath. Segments are separated by a 2px surface gap so adjacent
/// fills never blend into one another.
class StatusBreakdownBar extends StatelessWidget {
  final List<({String status, int count, double percentage})> slices;

  const StatusBreakdownBar({super.key, required this.slices});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final visible = slices.where((s) => s.count > 0).toList();

    if (visible.isEmpty) {
      return Text(
        'No orders yet',
        style: TextStyle(color: palette.textMuted, fontSize: 13),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 10,
            child: Row(
              children: [
                for (int i = 0; i < visible.length; i++) ...[
                  Expanded(
                    // flex must be an int; scale up to keep small slices visible.
                    flex: (visible[i].percentage * 10).round().clamp(1, 100000),
                    child: Container(color: palette.statusColor(visible[i].status)),
                  ),
                  if (i != visible.length - 1)
                    Container(width: 2, color: palette.surface),
                ],
              ],
            ),
          ),
        ),
        Gap.h16,
        Wrap(
          spacing: 16,
          runSpacing: 10,
          children: visible.map((slice) {
            final color = palette.statusColor(slice.status);
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 6),
                Text(
                  StatusBadge.labelFor(slice.status),
                  style: TextStyle(fontSize: 12.5, color: palette.textSecondary),
                ),
                const SizedBox(width: 5),
                Text(
                  '${slice.count}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: palette.textPrimary,
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}
