part of 'app_exception.dart';

final class ParseException extends AppException {
  const ParseException({
    required super.code,
    required super.tag,
    super.cause,
    super.stackTrace,
  });
}
