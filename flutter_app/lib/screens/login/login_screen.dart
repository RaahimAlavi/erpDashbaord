import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/design_tokens.dart';
import '../../core/config/server_config.dart';
import '../../core/errors/failure.dart';
import '../../providers/auth_provider.dart';
import '../../providers/core_providers.dart';
import '../settings/server_settings_sheet.dart';

/// Demo logins, shown as one-tap chips.
///
/// The backend still serves dummy data, and a client demo shouldn't stall on
/// "what was the password again?". Remove this block when real accounts exist.
const _demoAccounts = [
  (label: 'Admin', email: 'admin@example.com', detail: 'All branches'),
  (label: 'Karachi', email: 'userA@example.com', detail: 'Branch manager'),
  (label: 'Lahore', email: 'userB@example.com', detail: 'Branch manager'),
];
const _demoPassword = 'Password123!';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState?.validate() != true) return;
    ref.read(authControllerProvider.notifier).login(
          _emailController.text.trim(),
          _passwordController.text,
        );
  }

  void _fillDemo(String email) {
    setState(() {
      _emailController.text = email;
      _passwordController.text = _demoPassword;
    });
    ref.read(authControllerProvider.notifier).clearError();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final authState = ref.watch(authControllerProvider);
    final serverUrl = ref.watch(serverUrlProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // Brand wash behind the card - a flat white login reads unfinished, but
      // a full-bleed gradient would fight the content. This is a compromise:
      // colour at the top, neutral where the form sits.
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [palette.brandDeep.withOpacity(0.45), palette.pageBackground]
                : [palette.brandDeep, palette.brand.withOpacity(0.06)],
            stops: const [0.0, 0.42],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Masthead(isDark: isDark),
                    Gap.h32,
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Welcome back',
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                              Gap.h4,
                              Text(
                                'Sign in to view your business dashboard.',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: palette.textSecondary,
                                ),
                              ),
                              Gap.h24,
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                autofillHints: const [AutofillHints.email],
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: Icon(Icons.mail_outline_rounded),
                                ),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Email is required';
                                  }
                                  if (!value.contains('@')) return 'Enter a valid email';
                                  return null;
                                },
                              ),
                              Gap.h16,
                              TextFormField(
                                controller: _passwordController,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                decoration: InputDecoration(
                                  labelText: 'Password',
                                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                                  suffixIcon: IconButton(
                                    tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      size: 20,
                                    ),
                                    onPressed: () => setState(
                                      () => _obscurePassword = !_obscurePassword,
                                    ),
                                  ),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Password is required';
                                  }
                                  return null;
                                },
                                onFieldSubmitted: (_) => _submit(),
                              ),
                              if (authState.error != null) ...[
                                Gap.h16,
                                _LoginError(
                                  error: authState.error!,
                                  onOpenServerSettings: () =>
                                      ServerSettingsSheet.show(context),
                                ),
                              ],
                              Gap.h24,
                              SizedBox(
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: authState.isLoading ? null : _submit,
                                  child: authState.isLoading
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text('Sign in'),
                                ),
                              ),
                              Gap.h24,
                              _DemoAccounts(
                                onSelect: authState.isLoading ? null : _fillDemo,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Gap.h20,
                    _ServerRow(
                      serverUrl: serverUrl,
                      onTap: () => ServerSettingsSheet.show(context),
                      onLight: !isDark,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Masthead extends StatelessWidget {
  final bool isDark;
  const _Masthead({required this.isDark});

  @override
  Widget build(BuildContext context) {
    // Sits on the gradient, so its ink is fixed white rather than themed.
    const onGradient = Colors.white;

    return Column(
      children: [
        Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(isDark ? 0.10 : 0.16),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.22)),
          ),
          child: const Icon(Icons.insights_rounded, color: onGradient, size: 30),
        ),
        Gap.h16,
        const Text(
          'ERP Dashboard',
          style: TextStyle(
            color: onGradient,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        Gap.h4,
        Text(
          'Business analytics, live',
          style: TextStyle(
            color: Colors.white.withOpacity(0.78),
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

/// Error panel. A connection failure gets a direct route to server settings,
/// because retrying an unreachable address will just fail again.
class _LoginError extends StatelessWidget {
  final Failure error;
  final VoidCallback onOpenServerSettings;

  const _LoginError({required this.error, required this.onOpenServerSettings});

  bool get _isConnectionProblem => error is NetworkFailure || error is TimeoutFailure;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = _isConnectionProblem ? palette.warning : palette.danger;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                _isConnectionProblem
                    ? Icons.cloud_off_rounded
                    : Icons.error_outline_rounded,
                size: 17,
                color: color,
              ),
              Gap.w8,
              Expanded(
                child: Text(
                  error.message,
                  style: TextStyle(
                    color: palette.textSecondary,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
          if (_isConnectionProblem) ...[
            Gap.h8,
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: onOpenServerSettings,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.settings_ethernet_rounded, size: 16),
                label: const Text('Server settings'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DemoAccounts extends StatelessWidget {
  final void Function(String email)? onSelect;
  const _DemoAccounts({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.science_outlined, size: 15, color: palette.textMuted),
              Gap.w8,
              Text(
                'Demo accounts',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: palette.textSecondary,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          Gap.h12,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _demoAccounts.map((account) {
              return InkWell(
                onTap: onSelect == null ? null : () => onSelect!(account.email),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: palette.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        account.label,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: palette.textPrimary,
                        ),
                      ),
                      Text(
                        account.detail,
                        style: TextStyle(fontSize: 10.5, color: palette.textMuted),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ServerRow extends StatelessWidget {
  final String serverUrl;
  final VoidCallback onTap;
  final bool onLight;

  const _ServerRow({
    required this.serverUrl,
    required this.onTap,
    required this.onLight,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = onLight ? palette.textMuted : Colors.white.withOpacity(0.7);

    return Center(
      child: TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(foregroundColor: color),
        icon: Icon(Icons.dns_outlined, size: 14, color: color),
        label: Text(
          ServerConfig.toDisplay(serverUrl),
          style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
