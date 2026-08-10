/// Typed failures so the UI layer can decide exactly what to show
/// (retry button, login redirect, "no internet" banner, etc.) instead of
/// pattern-matching on exception strings.
sealed class Failure {
  final String message;
  const Failure(this.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection. Please check your network.']);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'The request timed out. Please try again.']);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Your session has expired. Please log in again.']);
}

class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.message = "You don't have permission to view this."]);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'The requested data was not found.']);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Something went wrong on our end. Please try again.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
