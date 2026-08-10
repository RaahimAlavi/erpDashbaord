import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../core/errors/failure.dart';
import '../models/dashboard.dart';
import 'core_providers.dart';

/// Windows the backend will accept for the sales trend.
enum TrendRange {
  week(7, '7D', 'Last 7 days'),
  month(30, '30D', 'Last 30 days'),
  quarter(90, '90D', 'Last 90 days');

  const TrendRange(this.days, this.shortLabel, this.label);

  final int days;
  final String shortLabel;
  final String label;
}

class DashboardState {
  final DashboardData? data;
  final bool isLoading;
  final Failure? error;
  final DateTime? lastUpdated;
  final TrendRange range;

  const DashboardState({
    this.data,
    this.isLoading = false,
    this.error,
    this.lastUpdated,
    this.range = TrendRange.month,
  });

  DashboardState copyWith({
    DashboardData? data,
    bool? isLoading,
    Failure? error,
    DateTime? lastUpdated,
    TrendRange? range,
    bool clearError = false,
  }) {
    return DashboardState(
      data: data ?? this.data,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      lastUpdated: lastUpdated ?? this.lastUpdated,
      range: range ?? this.range,
    );
  }

  /// True when a poll failed but we still have a previous payload to show.
  bool get isShowingStaleData => error != null && data != null;
}

/// Polls the dashboard endpoint on an interval and pauses when the app is
/// backgrounded (via WidgetsBindingObserver) to avoid wasted requests.
/// Swapping this for a WebSocket-driven stream later only means replacing
/// the Timer with a socket listener - the state shape stays the same.
class DashboardController extends StateNotifier<DashboardState> with WidgetsBindingObserver {
  final Ref ref;
  Timer? _pollTimer;
  Duration refreshInterval;

  DashboardController(this.ref, {this.refreshInterval = AppConstants.defaultRefreshInterval})
      : super(const DashboardState()) {
    WidgetsBinding.instance.addObserver(this);
    fetch();
    _startPolling();
  }

  Future<void> fetch({bool silent = false}) async {
    if (!silent) state = state.copyWith(isLoading: true, clearError: true);
    try {
      final data = await ref.read(dashboardServiceProvider).getDashboard(
            days: state.range.days,
          );
      state = state.copyWith(
        data: data,
        isLoading: false,
        lastUpdated: DateTime.now(),
        clearError: true,
      );
    } on Failure catch (f) {
      state = state.copyWith(isLoading: false, error: f);
    } catch (_) {
      state = state.copyWith(isLoading: false, error: const UnknownFailure());
    }
  }

  /// Switches the trend window. Keeps the existing payload on screen while the
  /// new one loads so the layout doesn't collapse to a skeleton on every tap.
  Future<void> setRange(TrendRange range) async {
    if (range == state.range) return;
    state = state.copyWith(range: range);
    await fetch(silent: true);
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(refreshInterval, (_) => fetch(silent: true));
  }

  void setRefreshInterval(Duration interval) {
    refreshInterval = interval;
    _startPolling();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState appState) {
    if (appState == AppLifecycleState.resumed) {
      fetch(silent: true);
      _startPolling();
    } else if (appState == AppLifecycleState.paused) {
      _pollTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

final dashboardControllerProvider = StateNotifierProvider<DashboardController, DashboardState>((ref) {
  return DashboardController(ref);
});
