import 'package:flutter/material.dart';
import '../app/design_tokens.dart';

/// Status pill: tinted background, a coloured dot, and a text label.
///
/// The label is what conveys the status - the dot only reinforces it. That
/// keeps the badge readable for colour-blind users and in greyscale, which a
/// colour-only pill would not be.
class StatusBadge extends StatelessWidget {
  final String status;
  final bool compact;

  const StatusBadge({super.key, required this.status, this.compact = false});

  static String labelFor(String status) => status
      .replaceAll('_', ' ')
      .split(' ')
      .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
      .join(' ');

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = palette.statusColor(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.11),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            labelFor(status),
            style: TextStyle(
              color: color,
              fontSize: compact ? 11 : 11.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Percentage-change chip, e.g. "▲ 12.5%".
///
/// [upIsGood] flips the colouring for metrics where an increase is bad
/// (pending orders, refunds) - a rising number is not automatically green.
class DeltaChip extends StatelessWidget {
  final double? value;
  final bool upIsGood;
  final bool compact;

  const DeltaChip({
    super.key,
    required this.value,
    this.upIsGood = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final v = value;

    // No baseline to compare against - show nothing rather than a fake 0%.
    if (v == null) return const SizedBox.shrink();

    final color = palette.deltaColor(v, upIsGood: upIsGood);
    final isFlat = v == 0;
    final icon = isFlat
        ? Icons.remove_rounded
        : (v > 0 ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 3.5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 10 : 12, color: color),
          const SizedBox(width: 2),
          Text(
            '${v.abs().toStringAsFixed(1)}%',
            style: TextStyle(
              color: color,
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
