import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:equatable/equatable.dart';

@copyWith
class ErrorState extends Equatable {
  final int code;
  final String message;

  const ErrorState({required this.code, required this.message});

  @override
  List<Object?> get props => [
    code,
    message,
  ];

  ErrorState copyWith({int? code, String? message}) =>
    ErrorState(code: code ?? this.code, message: message ?? this.message);

}
