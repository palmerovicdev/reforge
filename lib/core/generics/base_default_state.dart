import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:reforge/core/error/exceptions/app_exception.dart';
import 'package:reforge/core/generics/base_state.dart';

@copyWith
class BaseDefaultState<T> extends BaseState<T> {
  final T defaultData;

  const BaseDefaultState({
    super.data,
    super.lastData,
    super.error,
    required this.defaultData,
  });

  T get dataLastOrDef => data ?? lastData ?? defaultData;

  @override
  BaseDefaultState<T> withData({T? data}) {
    return BaseDefaultState(
      data: data ?? this.data,
      lastData: data != null ? this.data ?? lastData : lastData,
      error: null,
      defaultData: defaultData,
    );
  }

  @override
  BaseDefaultState<T> withError({
    required AppException error,
  }) {
    return BaseDefaultState(
      data: null,
      lastData: data ?? lastData,
      error: error,
      defaultData: defaultData,
    );
  }

  @override
  List<Object?> get props => [
    data,
    lastData,
    error,
    defaultData,
  ];

  @override
  BaseDefaultState<T> copyWith({
    T? data,
    T? lastData,
    AppException? error,
    T? defaultData,
  }) => BaseDefaultState<T>(
    data: data ?? this.data,
    lastData: lastData ?? this.lastData,
    error: error ?? this.error,
    defaultData: defaultData ?? this.defaultData,
  );
}
