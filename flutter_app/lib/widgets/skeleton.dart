import 'package:flutter/material.dart';
import '../app/design_tokens.dart';

/// A shimmering placeholder block.
///
/// Skeletons that mirror the real layout make loading feel shorter than a
/// centred spinner does, because the page doesn't visibly jump when data
/// lands. Implemented with a single shared [AnimationController] per widget
/// and a gradient shader - no extra package needed.
class Skeleton extends StatefulWidget {
  final double? width;
  final double height;
  final double radius;

  const Skeleton({
    super.key,
    this.width,
    this.height = 14,
    this.radius = 6,
  });

  /// Convenience for a circular avatar-shaped skeleton.
  const Skeleton.circle({super.key, required double size})
      : width = size,
        height = size,
        radius = size / 2;

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final base = palette.surfaceMuted;
    final highlight = Color.alphaBlend(
      palette.textMuted.withOpacity(0.10),
      base,
    );

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            // Sweep the highlight from left to right across the block.
            final t = _controller.value * 2 - 1;
            return LinearGradient(
              begin: Alignment(t - 0.6, 0),
              end: Alignment(t + 0.6, 0),
              colors: [base, highlight, base],
              stops: const [0.0, 0.5, 1.0],
            ).createShader(bounds);
          },
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: base,
              borderRadius: BorderRadius.circular(widget.radius),
            ),
          ),
        );
      },
    );
  }
}

/// Full-page dashboard skeleton, shaped like the real dashboard so the
/// transition to loaded content is barely perceptible.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    Widget card({required Widget child, double? height}) => Container(
          height: height,
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
          ),
          child: child,
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Skeleton(width: 110, height: 12),
              Gap.h16,
              const Skeleton(width: 180, height: 32, radius: 8),
              Gap.h16,
              const Skeleton(height: 44, radius: 8),
            ],
          ),
        ),
        Gap.h16,
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: List.generate(
            4,
            (_) => card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Skeleton(width: 34, height: 34, radius: 10),
                  const Spacer(),
                  const Skeleton(width: 80, height: 20, radius: 6),
                  Gap.h8,
                  const Skeleton(width: 60, height: 11),
                ],
              ),
            ),
          ),
        ),
        Gap.h16,
        card(
          height: 260,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Skeleton(width: 120, height: 14),
              Gap.h24,
              Expanded(child: Skeleton(height: double.infinity, radius: 10)),
            ],
          ),
        ),
        Gap.h16,
        card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Skeleton(width: 120, height: 14),
              Gap.h20,
              ...List.generate(
                4,
                (_) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    children: [
                      const Skeleton.circle(size: 34),
                      Gap.w12,
                      const Expanded(child: Skeleton(height: 12)),
                      Gap.w16,
                      const Skeleton(width: 48, height: 12),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
