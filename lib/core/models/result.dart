/// Proper sealed Result type for error handling.
///
/// Usage with switch (preferred):
///   switch (result) {
///     case Ok(value: v): print('Got: $v');
///     case Err(error: e): print('Error: $e');
///   }
///
/// Or use is checks:
///   if (result is Ok) { doSomething(result.value); }
///   if (result is Err) { handle(result.error); }
sealed class Result<T, E> {
  const Result();
}

final class Ok<T, E> extends Result<T, E> {
  const Ok(this.value);
  final T value;
}

final class Err<T, E> extends Result<T, E> {
  const Err(this.error);
  final E error;
}

/// Convenience extension for success/error checks
extension ResultExtensions<T, E> on Result<T, E> {
  bool get isSuccess => this is Ok;
  bool get isError => this is Err;
}
