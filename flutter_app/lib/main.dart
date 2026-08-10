import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/config/server_config.dart';
import 'providers/core_providers.dart';

Future<void> main() async {
  // Required before touching platform channels (secure storage) pre-runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // Resolve the API host up front so the first request - the session restore
  // that fires as soon as AuthController is constructed - already uses it.
  String initialServerUrl;
  try {
    initialServerUrl = await ServerUrlStore().read();
  } catch (_) {
    initialServerUrl = ServerConfig.defaultBaseUrl;
  }

  runApp(
    ProviderScope(
      overrides: [
        initialServerUrlProvider.overrideWithValue(initialServerUrl),
      ],
      child: const App(),
    ),
  );
}
