import 'package:flutter/material.dart';
import '../app/design_tokens.dart';

/// A titled content block. Every dashboard section uses this so headers,
/// padding and dividers are identical across the app.
class SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  /// Optional control rendered on the title row (a "View all" button, a range
  /// selector, etc).
  final Widget? action;
  final EdgeInsetsGeometry padding;

  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.action,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Card(
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: Theme.of(context).textTheme.titleMedium),
                      if (subtitle != null) ...[
                        Gap.h4,
                        Text(
                          subtitle!,
                          style: TextStyle(fontSize: 12.5, color: palette.textMuted),
                        ),
                      ],
                    ],
                  ),
                ),
                if (action != null) action!,
              ],
            ),
            Gap.h16,
            child,
          ],
        ),
      ),
    );
  }
}

/// Hairline separator used between rows inside a [SectionCard].
class RowDivider extends StatelessWidget {
  const RowDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, thickness: 1, color: context.palette.border);
  }
}

/// Small square icon tile that sits beside a label. Colour identifies the
/// metric; the adjacent text always carries the meaning.
class IconTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const IconTile({
    super.key,
    required this.icon,
    required this.color,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(icon, color: color, size: size * 0.52),
    );
  }
}
