/// Why a request failed, so the UI can show the right message.
enum ApiErrorType { noConnection, timeout, server, unknown }

/// A readable error that widgets can show without knowing anything about dio.
class ApiException implements Exception {
  const ApiException(this.type, this.message);

  final ApiErrorType type;
  final String message;

  @override
  String toString() => message;
}
