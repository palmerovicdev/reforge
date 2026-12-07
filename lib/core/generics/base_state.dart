import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:reforge/core/error/exceptions/app_exception.dart';

@copyWith
class BaseState<T> extends Equatable {
  final T? data;
  final T? lastData;
  final AppException? error;

  const BaseState({
    this.data,
    this.lastData,
    this.error,
  });

  T? get dataLastOrNull => data ?? lastData;

  BaseState<T> withData({T? data}) {
    return BaseState(
      data: data ?? this.data,
      lastData: data != null ? this.data ?? lastData : lastData,
      error: null,
    );
  }

  BaseState<T> withError({
    required AppException error,
  }) {
    return BaseState(
      data: null,
      lastData: data ?? lastData,
      error: error,
    );
  }

  bool get hasError => error != null;

  bool get hasData => data != null;

  bool get hasLastData => lastData != null;

  @override
  List<Object?> get props => [
    data,
    lastData,
    error,
  ];

  BaseState<T> copyWith({T? data, T? lastData, AppException? error}) =>
    BaseState<T>(
      data: data ?? this.data,
      lastData: lastData ?? this.lastData,
      error: error ?? this.error,
    );
}
