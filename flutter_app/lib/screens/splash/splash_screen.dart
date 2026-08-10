import 'package:flutter/material.dart';
import '../../app/design_tokens.dart';

/// Shown while the stored session is validated against /auth/me. Uses the
/// same brand wash as the login screen so the handoff between them doesn't
/// flash a different background.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [palette.brandDeep.withOpacity(0.45), palette.pageBackground]
                : [palette.brandDeep, palette.brand.withOpacity(0.06)],
            stops: const [0.0, 0.62],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(isDark ? 0.10 : 0.16),
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(color: Colors.white.withOpacity(0.22)),
                ),
                child: const Icon(Icons.insights_rounded, size: 32, color: Colors.white),
              ),
              Gap.h20,
              const Text(
                'ERP Dashboard',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              Gap.h32,
              SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
