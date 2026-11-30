/// API-specific exception types for Widgetly data repositories.
///
/// These allow the UI to distinguish between different failure modes
/// (timeout vs. HTTP error vs. parse error) for better error messaging.

/// Thrown when an API request times out.
class ApiTimeout implements Exception {
  final Duration timeout;
  final String widgetType;

  ApiTimeout({required this.timeout, required this.widgetType});

  @override
  String toString() =>
      'ApiTimeout: Request for $widgetType timed out after ${timeout.inSeconds}s';
}

/// Thrown when an API request returns a non-200 status code.
class ApiHttpError implements Exception {
  final int statusCode;
  final String widgetType;
  final String? body;

  ApiHttpError({
    required this.statusCode,
    required this.widgetType,
    this.body,
  });

  @override
  String toString() {
    if (body != null) {
      return 'ApiHttpError: $statusCode for $widgetType - $body';
    }
    return 'ApiHttpError: $statusCode for $widgetType';
  }
}

/// Thrown when the API response cannot be parsed as valid JSON.
class ApiParseError implements Exception {
  final String widgetType;
  final Object cause;

  ApiParseError({required this.widgetType, required this.cause});

  @override
  String toString() => 'ApiParseError: Invalid JSON for $widgetType - $cause';
}
