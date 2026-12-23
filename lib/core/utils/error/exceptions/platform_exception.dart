part of 'app_exception.dart';

final class PlatformChannelException extends AppException {
  const new({
    required super.code, required super.tag, super.message,
    super.cause,
    super.stackTrace,
  });
}
