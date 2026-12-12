part of 'app_exception.dart';

final class UnknownException extends AppException {
  const UnknownException({
    super.message,
    super.code = 9001,
    super.tag = ErrorTag.unknown,
    super.cause,
    super.stackTrace,
  });
}
