import 'package:flutter/material.dart';
import '../app/design_tokens.dart';
import '../core/errors/failure.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 26,
        height: 26,
        child: CircularProgressIndicator(strokeWidth: 2.4),
      ),
    );
  }
}

/// Standard "something went wrong" state with a retry button. Maps the
/// Failure type to an icon so network vs auth vs server errors read
/// differently at a glance.
class AppErrorWidget extends StatelessWidget {
  final Failure error;
  final VoidCallback onRetry;

  /// Optional escape hatch - e.g. "Server settings" on a connection failure,
  /// where retrying the same unreachable address won't help.
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  const AppErrorWidget({
    super.key,
    required this.error,
    required this.onRetry,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  IconData get _icon {
    if (error is NetworkFailure) return Icons.cloud_off_rounded;
    if (error is TimeoutFailure) return Icons.timer_off_rounded;
    if (error is UnauthorizedFailure || error is ForbiddenFailure) {
      return Icons.lock_outline_rounded;
    }
    return Icons.error_outline_rounded;
  }

  Color _tint(AppPalette p) {
    if (error is NetworkFailure || error is TimeoutFailure) return p.warning;
    if (error is UnauthorizedFailure || error is ForbiddenFailure) return p.danger;
    return p.danger;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tint = _tint(palette);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: tint.withOpacity(0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(_icon, size: 27, color: tint),
            ),
            Gap.h16,
            Text(
              _headline,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Gap.h8,
            Text(
              error.message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            Gap.h20,
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Try again'),
                ),
                if (secondaryActionLabel != null && onSecondaryAction != null)
                  OutlinedButton(
                    onPressed: onSecondaryAction,
                    child: Text(secondaryActionLabel!),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String get _headline {
    if (error is NetworkFailure) return "Can't reach the server";
    if (error is TimeoutFailure) return 'The server took too long';
    if (error is UnauthorizedFailure) return 'Session expired';
    if (error is ForbiddenFailure) return 'Access denied';
    return 'Something went wrong';
  }
}

class EmptyStateWidget extends StatelessWidget {
  final String message;
  final IconData icon;

  const EmptyStateWidget({
    super.key,
    this.message = 'Nothing to show yet',
    this.icon = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: palette.surfaceMuted,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 21, color: palette.textMuted),
            ),
            Gap.h12,
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.textMuted, fontSize: 13.5),
            ),
          ],
        ),
      ),
    );
  }
}

/// Inline warning strip shown above stale content - e.g. a poll failed but
/// the last good payload is still on screen.
class InlineNotice extends StatelessWidget {
  final String message;
  final IconData icon;
  final Color? color;

  const InlineNotice({
    super.key,
    required this.message,
    this.icon = Icons.info_outline_rounded,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tint = color ?? palette.warning;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: tint.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tint.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: tint),
          Gap.w8,
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 12.5, color: palette.textSecondary, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
