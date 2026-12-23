part of 'app_exception.dart';

final class DatabaseException extends AppException {
  const new({
    required super.code,
    required super.tag,
    super.message,
    super.cause,
    super.stackTrace,
  });
}
