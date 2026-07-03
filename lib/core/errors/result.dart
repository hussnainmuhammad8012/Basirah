/// Defines a lightweight `Result` type used by use cases and repositories.
///
/// This avoids throwing exceptions across architecture layers. Domain and
/// data layers return [Result] so the presentation layer can pattern-match
/// on success/failure explicitly.
library;

import 'app_failure.dart';

sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  R when<R>({
    required R Function(T value) success,
    required R Function(AppFailure failure) failure,
  }) {
    final Result<T> self = this;
    if (self is Success<T>) {
      return success(self.value);
    }
    if (self is Failure<T>) {
      return failure(self.failure);
    }
    throw StateError('Unreachable Result subtype');
  }
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.failure);

  final AppFailure failure;
}
