/// Every failure that leaves the data layer is one of these.
/// Sealed: a `switch` over it must name every case, or it does not compile.
sealed class ApiException implements Exception {
  const ApiException();
}

/// No answer at all: no network, DNS failed, or the 10-second timeout.
final class NoConnectionException extends ApiException {
  const NoConnectionException();
}

/// 401 / 403: the token is missing, wrong or expired.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException();
}

/// 404: the thing is not on the server (any more).
final class NotFoundException extends ApiException {
  const NotFoundException();
}

/// 400 / 422: the server refused what we sent, and usually says why.
final class ValidationException extends ApiException {
  const ValidationException(this.message);
  final String message;
}

/// 5xx: their server broke. Retry may help.
final class ServerException extends ApiException {
  const ServerException(this.status);
  final int status;
}

/// The answer came but we cannot read it: a bug report, not a Retry.
final class BadResponseException extends ApiException {
  const BadResponseException(this.detail);
  final String detail;

  @override
  String toString() => 'BadResponseException: $detail';
}
