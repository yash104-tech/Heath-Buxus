/// Common failure type returned by repositories instead of throwing raw
/// exceptions, so UI code can pattern-match on a stable shape regardless
/// of whether the underlying repository is a mock or a real API client.
sealed class Failure {
  const Failure(this.message);
  final String message;
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network error. Please try again.']);
}

final class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Not found.']);
}

final class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'You do not have access to this.']);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Something went wrong.']);
}
