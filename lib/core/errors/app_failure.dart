/// Defines the sealed set of failures that can occur across Basirah.
///
/// Repositories and use cases should translate low-level exceptions
/// (database errors, IO errors, crypto errors) into an [AppFailure] so the
/// presentation layer never has to deal with raw exception types.
library;

sealed class AppFailure {
  const AppFailure(this.message);

  final String message;
}

final class DatabaseFailure extends AppFailure {
  const DatabaseFailure(super.message);
}

final class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message);
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure(super.message);
}

final class SecurityFailure extends AppFailure {
  const SecurityFailure(super.message);
}

final class BackupFailure extends AppFailure {
  const BackupFailure(super.message);
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure(super.message);
}
