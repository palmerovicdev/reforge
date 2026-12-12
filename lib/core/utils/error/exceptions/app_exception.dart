import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:reforge/core/utils/error/error_tag.dart';

part 'database_exception.dart';
part 'io_exception.dart';
part 'parse_exception.dart';
part 'platform_exception.dart';
part 'unknown_exception.dart';

@overrideEquality
sealed class AppException implements Exception {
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
  int get hashCode => Object.hash(code, tag, cause, stackTrace, message);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppException &&
        other.code == code &&
        other.tag == tag &&
        other.cause == cause &&
        other.stackTrace == stackTrace &&
        other.message == message;
  }
}
