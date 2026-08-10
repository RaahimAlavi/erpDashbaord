# ERP Dashboard — Flutter App

Material 3 mobile ERP dashboard. Talks only to the Express backend over
REST — no SQL credentials or direct DB access anywhere in this app.

## Setup

```bash
cd flutter_app
flutter pub get
```

## Running

The backend base URL defaults to `http://10.0.2.2:4000/api/v1`, which is
the Android emulator's alias for your host machine's `localhost`. Override
it per platform/environment with `--dart-define`:

```bash
# Android emulator (default, no flag needed)
flutter run

# iOS simulator
flutter run --dart-define=API_BASE_URL=http://localhost:4000/api/v1

# Physical device (use your machine's LAN IP)
flutter run --dart-define=API_BASE_URL=http://192.168.1.50:4000/api/v1

# Staging/production
flutter run --dart-define=API_BASE_URL=https://api.yourcompany.com/api/v1
```

Make sure the backend (`../backend`) is running first — see its README for
test login credentials.

## Project layout

```
lib/
├── main.dart
├── app/            # App widget, theme, go_router config, bottom-nav shell
├── core/            # constants, network client, secure storage, error types
├── models/          # plain Dart data classes (manual fromJson - no codegen needed)
├── services/        # one HTTP wrapper per API resource
├── providers/        # Riverpod StateNotifiers (auth, dashboard w/ polling, lists)
├── screens/          # one folder per app section
└── widgets/          # shared UI: stat cards, charts, status badges, states
```

## State management

Riverpod `StateNotifier`s per feature. Notable ones:

- `authControllerProvider` — login/logout/session-restore, and is what
  `ApiClient` calls into on a 401 to force a clean logout from anywhere.
- `dashboardControllerProvider` — polls `/dashboard` every 45s by default
  (`AppConstants.defaultRefreshInterval`), pauses when the app is
  backgrounded, resumes on foreground. Swappable for a WebSocket-driven
  stream later without changing the state shape.
- `ordersControllerProvider` / `customersControllerProvider` /
  `productsControllerProvider` — paginated lists with search/filter and
  infinite scroll (`loadMore()` triggered near the bottom of the list).

## Notes on this delivery

- Built and iterated without a local Flutter SDK available in this
  environment, so `flutter pub get` / `flutter analyze` haven't been run
  here — please run them first thing to catch anything environment-specific
  (package version conflicts, etc.) before you start customizing.
- No `freezed`/build_runner — models use hand-written `fromJson` so there's
  nothing to regenerate after a `git pull`. Can switch to freezed later if
  the models grow much larger.
- The **Sales** module from the original spec is folded into the Dashboard
  screen's trend chart rather than a separate tab, to keep the 5-tab bottom
  nav uncluttered (Dashboard / Orders / Customers / Products / Profile). Say
  the word if you'd rather have Sales as its own tab with deeper drill-downs
  (by product/category/branch) — straightforward to split out.
