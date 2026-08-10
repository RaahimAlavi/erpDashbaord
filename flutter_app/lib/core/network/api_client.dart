import 'package:dio/dio.dart';
import '../config/server_config.dart';
import '../constants/app_constants.dart';
import '../errors/failure.dart';
import '../storage/token_storage.dart';

/// Thin wrapper around Dio.
///
/// - Attaches the JWT to every request automatically.
/// - Translates DioExceptions into typed [Failure]s so callers never deal
///   with raw Dio/HTTP errors.
/// - Calls [onUnauthorized] on a 401 so the app can clear session state and
///   redirect to login from one place, regardless of which screen triggered it.
class ApiClient {
  final Dio dio;
  final TokenStorage tokenStorage;
  final Future<void> Function()? onUnauthorized;

  /// The host this client is pointed at. Surfaced in error messages so a
  /// failed connection tells you *which* address didn't answer.
  final String baseUrl;

  ApiClient({
    required this.tokenStorage,
    String? baseUrl,
    this.onUnauthorized,
  })  : baseUrl = baseUrl ?? AppConstants.apiBaseUrl,
        dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? AppConstants.apiBaseUrl,
            connectTimeout: AppConstants.requestTimeout,
            receiveTimeout: AppConstants.requestTimeout,
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenStorage.readToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            await onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  /// Converts a DioException (or any thrown error) into a typed Failure.
  ///
  /// [serverUrl], when supplied, is woven into connection-failure messages.
  /// Without it a wrong host looks identical to a genuinely offline device,
  /// which is exactly the confusion this app used to create.
  static Failure mapErrorToFailure(Object error, {String? serverUrl}) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return TimeoutFailure(
            serverUrl == null
                ? 'The request timed out. Please try again.'
                : "Couldn't get a response from ${ServerConfig.toDisplay(serverUrl)}. "
                    'Is the backend still running?',
          );
        case DioExceptionType.connectionError:
          return NetworkFailure(_connectionMessage(serverUrl));
        case DioExceptionType.badCertificate:
          return const NetworkFailure(
            'The server\'s security certificate could not be verified.',
          );
        case DioExceptionType.badResponse:
          final status = error.response?.statusCode;
          final serverMessage = _extractMessage(error.response?.data);
          switch (status) {
            case 400:
              return ValidationFailure(serverMessage ?? 'Invalid request.');
            case 401:
              return UnauthorizedFailure(serverMessage ?? 'Session expired.');
            case 403:
              return ForbiddenFailure(serverMessage ?? "You don't have permission.");
            case 404:
              return NotFoundFailure(serverMessage ?? 'Not found.');
            case 429:
              return ServerFailure(
                serverMessage ?? 'Too many attempts. Please wait a moment and try again.',
              );
            default:
              return ServerFailure(serverMessage ?? 'Server error, please try again.');
          }
        case DioExceptionType.cancel:
          return const UnknownFailure('Request was cancelled.');
        default:
          return const UnknownFailure();
      }
    }
    return const UnknownFailure();
  }

  /// A connection error means the request never reached a server. Say that,
  /// and name the address - "no internet connection" sends people to check
  /// their Wi-Fi when the real cause is usually a wrong host or a stopped
  /// backend.
  static String _connectionMessage(String? serverUrl) {
    if (serverUrl == null) {
      return "Couldn't reach the server. Check that the backend is running.";
    }
    final display = ServerConfig.toDisplay(serverUrl);
    final buffer = StringBuffer("Couldn't reach the server at $display.");

    if (display.contains('localhost') || display.contains('127.0.0.1')) {
      buffer.write(
        '\n\nOn Android, "localhost" points at the device itself. Use '
        '10.0.2.2 for an emulator, or your computer\'s LAN IP for a real '
        'phone - tap Server settings below to change it.',
      );
    } else {
      buffer.write(
        '\n\nCheck the backend is running and that this device is on the '
        'same network. Tap Server settings below to change the address.',
      );
    }
    return buffer.toString();
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    return null;
  }
}
