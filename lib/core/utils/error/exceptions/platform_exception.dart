part of 'app_exception.dart';

final class PlatformChannelException extends AppException {
  const PlatformChannelException({
    super.message,
    required super.code,
    required super.tag,
    super.cause,
    super.stackTrace,
  });
}
