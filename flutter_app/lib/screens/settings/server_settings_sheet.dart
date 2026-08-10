import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/design_tokens.dart';
import '../../core/config/server_config.dart';
import '../../providers/core_providers.dart';

/// Lets the user point the app at a different backend without a rebuild.
///
/// This exists because no hardcoded default can be right everywhere: an
/// emulator needs 10.0.2.2, a real handset needs the dev machine's LAN IP,
/// and a demo might run against staging. Without this the only way to fix a
/// wrong host is to edit Dart and recompile.
class ServerSettingsSheet extends ConsumerStatefulWidget {
  const ServerSettingsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ServerSettingsSheet(),
    );
  }

  @override
  ConsumerState<ServerSettingsSheet> createState() => _ServerSettingsSheetState();
}

enum _TestState { idle, testing, success, failure }

class _ServerSettingsSheetState extends ConsumerState<ServerSettingsSheet> {
  late final TextEditingController _controller;
  _TestState _testState = _TestState.idle;
  String? _testMessage;

  @override
  void initState() {
    super.initState();
    final current = ref.read(serverUrlProvider);
    _controller = TextEditingController(text: ServerConfig.toDisplay(current));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Pings /health (which sits outside the /api/v1 prefix and needs no token)
  /// so the user gets a definitive yes/no before saving.
  Future<void> _testConnection() async {
    setState(() {
      _testState = _TestState.testing;
      _testMessage = null;
    });

    final normalized = ServerConfig.normalize(_controller.text);
    final origin = Uri.parse(normalized).replace(path: '/health').toString();

    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 6),
          receiveTimeout: const Duration(seconds: 6),
        ),
      );
      final response = await dio.getUri(Uri.parse(origin));
      final ok = response.statusCode == 200;
      if (!mounted) return;
      setState(() {
        _testState = ok ? _TestState.success : _TestState.failure;
        _testMessage = ok
            ? 'Connected. The backend is reachable.'
            : 'Server answered with HTTP ${response.statusCode}.';
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _testState = _TestState.failure;
        _testMessage = e.type == DioExceptionType.connectionError
            ? 'No response. Check the backend is running and the address is right.'
            : 'Could not connect (${e.type.name}).';
      });
    }
  }

  Future<void> _save() async {
    await ref.read(serverUrlProvider.notifier).update(_controller.text);
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Server set to ${ServerConfig.toDisplay(ref.read(serverUrlProvider))}')),
    );
  }

  void _applyPreset(String value) {
    setState(() {
      _controller.text = value;
      _testState = _TestState.idle;
      _testMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isLocked = ref.watch(serverUrlProvider.notifier).isLocked;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text('Server settings', style: Theme.of(context).textTheme.titleLarge),
            Gap.h4,
            Text(
              'Where the app looks for the backend API.',
              style: TextStyle(fontSize: 13, color: palette.textSecondary),
            ),
            Gap.h20,

            if (isLocked)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: palette.surfaceMuted,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 16, color: palette.textMuted),
                    Gap.w8,
                    Expanded(
                      child: Text(
                        'This build has a fixed API URL set at compile time '
                        '(--dart-define), so it cannot be changed here.',
                        style: TextStyle(fontSize: 12.5, color: palette.textSecondary),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              TextField(
                controller: _controller,
                enabled: !isLocked,
                keyboardType: TextInputType.url,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Server address',
                  hintText: '192.168.1.10:4000',
                  prefixIcon: Icon(Icons.dns_outlined),
                ),
                onChanged: (_) {
                  if (_testState != _TestState.idle) {
                    setState(() {
                      _testState = _TestState.idle;
                      _testMessage = null;
                    });
                  }
                },
              ),
              Gap.h12,
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _PresetChip(
                    label: 'Android emulator',
                    onTap: () => _applyPreset('10.0.2.2:4000'),
                  ),
                  _PresetChip(
                    label: 'localhost',
                    onTap: () => _applyPreset('localhost:4000'),
                  ),
                  _PresetChip(
                    label: 'Reset to default',
                    onTap: () => _applyPreset(
                      ServerConfig.toDisplay(ServerConfig.defaultBaseUrl),
                    ),
                  ),
                ],
              ),
              Gap.h16,
              if (_testMessage != null) ...[
                _TestResult(state: _testState, message: _testMessage!),
                Gap.h16,
              ],
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _testState == _TestState.testing ? null : _testConnection,
                      icon: _testState == _TestState.testing
                          ? const SizedBox(
                              width: 15,
                              height: 15,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.wifi_tethering_rounded, size: 18),
                      label: const Text('Test'),
                    ),
                  ),
                  Gap.w12,
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _save,
                      child: const Text('Save'),
                    ),
                  ),
                ],
              ),
              Gap.h16,
              Text(
                'Tip: on a physical phone, use your computer\'s LAN IP (run '
                '`ipconfig` on Windows) and make sure both are on the same Wi-Fi.',
                style: TextStyle(fontSize: 11.5, color: palette.textMuted, height: 1.45),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PresetChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: palette.surfaceMuted,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: palette.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _TestResult extends StatelessWidget {
  final _TestState state;
  final String message;

  const _TestResult({required this.state, required this.message});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isSuccess = state == _TestState.success;
    final color = isSuccess ? palette.success : palette.danger;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isSuccess ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded,
            size: 17,
            color: color,
          ),
          Gap.w8,
          Expanded(
            child: Text(
              message,
              style: TextStyle(fontSize: 12.5, color: palette.textSecondary, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
