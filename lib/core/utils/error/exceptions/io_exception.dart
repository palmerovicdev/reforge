part of 'app_exception.dart';

final class IoException extends AppException {
  const IoException({
    super.message,
    required super.code,
    required super.tag,
    super.cause,
    super.stackTrace,
  });
}
