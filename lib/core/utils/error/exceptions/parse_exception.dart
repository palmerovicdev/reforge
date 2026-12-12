part of 'app_exception.dart';

final class ParseException extends AppException {
  const ParseException({
    super.message,
    required super.code,
    required super.tag,
    super.cause,
    super.stackTrace,
  });
}
