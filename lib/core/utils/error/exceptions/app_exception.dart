import 'package:equatable/equatable.dart';
import 'package:reforge/core/utils/error/error_tag.dart';

part 'database_exception.dart';
part 'io_exception.dart';
part 'parse_exception.dart';
part 'platform_exception.dart';
part 'unknown_exception.dart';

sealed class AppException extends Equatable implements Exception {
  const AppException({
    required this.code,
    required this.tag,
    this.message,
    this.cause,
    this.stackTrace,
  });

  final int code;
  final ErrorTag tag;
  final Object? cause;
  final StackTrace? stackTrace;
  final String? message;

  @override
  String toString() =>
      '$runtimeType($code, $tag)${message == null ? '' : ': $message'}';

  @override
  List<Object?> get props => [
    code,
    tag,
    cause,
    stackTrace,
    message,
  ];
}
