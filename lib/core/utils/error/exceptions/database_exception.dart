part of 'app_exception.dart';

final class DatabaseException extends AppException {
  const DatabaseException({
    required super.code,
    required super.tag,
    super.message,
    super.cause,
    super.stackTrace,
  });
}
