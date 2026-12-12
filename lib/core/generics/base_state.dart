import 'package:analyzer_kit_annotation/analyzer_kit_annotation.dart';
import 'package:equatable/equatable.dart';
import 'package:reforge/core/error/exceptions/app_exception.dart';

@copyWith
class BaseState<T> with Equatable {
  final T data;
  final T? draft;
  final AppException? error;

  const BaseState({
    required this.data,
    this.draft,
    this.error,
  });

  T get dataOrDraft => draft ?? data;

  BaseState<T> withData({T? data}) {
    return BaseState(
      data: data ?? this.data,
      draft: data != null ? null : draft,
      error: null,
    );
  }

  BaseState<T> withError({
    required AppException error,
  }) {
    return BaseState(
      data: data,
      draft: draft,
      error: error,
    );
  }

  BaseState<T> withDraft({T? data}) {
    return BaseState(
      data: this.data,
      draft: data,
      error: null,
    );
  }

  bool get hasError => error != null;

  bool get hasData => data != null;

  bool get hasDraft => draft != null;

  @override
  List<Object?> get props => [
    data,
    draft,
    error,
  ];

  BaseState<T> copyWith({T? data, T? draft, AppException? error}) =>
      BaseState<T>(
        data: data ?? this.data,
        draft: draft ?? this.draft,
        error: error ?? this.error,
      );
}
