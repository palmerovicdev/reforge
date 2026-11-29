// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../theme_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ThemeModel {

 ThemeMode get themeMode; FlexScheme get scheme; VisualDensityType get flexSchemeVisualDensity; bool get trueBlack; bool get denseTextFields;
/// Create a copy of ThemeModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ThemeModelCopyWith<ThemeModel> get copyWith => _$ThemeModelCopyWithImpl<ThemeModel>(this as ThemeModel, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ThemeModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ThemeModel&&(identical(other.themeMode, _this.themeMode) || other.themeMode == _this.themeMode)&&(identical(other.scheme, _this.scheme) || other.scheme == _this.scheme)&&(identical(other.flexSchemeVisualDensity, _this.flexSchemeVisualDensity) || other.flexSchemeVisualDensity == _this.flexSchemeVisualDensity)&&(identical(other.trueBlack, _this.trueBlack) || other.trueBlack == _this.trueBlack)&&(identical(other.denseTextFields, _this.denseTextFields) || other.denseTextFields == _this.denseTextFields));
}


@override
int get hashCode {
  final _this = this as ThemeModel;
  return Object.hash(runtimeType,_this.themeMode,_this.scheme,_this.flexSchemeVisualDensity,_this.trueBlack,_this.denseTextFields);
}

@override
String toString() {
  final _this = this as ThemeModel;
  return 'ThemeModel(themeMode: ${_this.themeMode}, scheme: ${_this.scheme}, flexSchemeVisualDensity: ${_this.flexSchemeVisualDensity}, trueBlack: ${_this.trueBlack}, denseTextFields: ${_this.denseTextFields})';
}


}

/// @nodoc
abstract mixin class $ThemeModelCopyWith<$Res>  {
  factory $ThemeModelCopyWith(ThemeModel value, $Res Function(ThemeModel) _then) = _$ThemeModelCopyWithImpl;
@useResult
$Res call({
 ThemeMode themeMode, FlexScheme scheme, VisualDensityType flexSchemeVisualDensity, bool trueBlack, bool denseTextFields
});




}
/// @nodoc
class _$ThemeModelCopyWithImpl<$Res>
    implements $ThemeModelCopyWith<$Res> {
  _$ThemeModelCopyWithImpl(this._self, this._then);

  final ThemeModel _self;
  final $Res Function(ThemeModel) _then;

/// Create a copy of ThemeModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? themeMode = null,Object? scheme = null,Object? flexSchemeVisualDensity = null,Object? trueBlack = null,Object? denseTextFields = null,}) {
  return _then(ThemeModel(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,scheme: null == scheme ? _self.scheme : scheme // ignore: cast_nullable_to_non_nullable
as FlexScheme,flexSchemeVisualDensity: null == flexSchemeVisualDensity ? _self.flexSchemeVisualDensity : flexSchemeVisualDensity // ignore: cast_nullable_to_non_nullable
as VisualDensityType,trueBlack: null == trueBlack ? _self.trueBlack : trueBlack // ignore: cast_nullable_to_non_nullable
as bool,denseTextFields: null == denseTextFields ? _self.denseTextFields : denseTextFields // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ThemeModel].
extension ThemeModelPatterns on ThemeModel {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ThemeModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ThemeModel() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ThemeModel value)  $default,){
final _that = this;
switch (_that) {
case _ThemeModel():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ThemeModel value)?  $default,){
final _that = this;
switch (_that) {
case _ThemeModel() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ThemeMode themeMode,  FlexScheme scheme,  VisualDensityType flexSchemeVisualDensity,  bool trueBlack,  bool denseTextFields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ThemeModel() when $default != null:
return $default(_that.themeMode,_that.scheme,_that.flexSchemeVisualDensity,_that.trueBlack,_that.denseTextFields);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ThemeMode themeMode,  FlexScheme scheme,  VisualDensityType flexSchemeVisualDensity,  bool trueBlack,  bool denseTextFields)  $default,) {final _that = this;
switch (_that) {
case _ThemeModel():
return $default(_that.themeMode,_that.scheme,_that.flexSchemeVisualDensity,_that.trueBlack,_that.denseTextFields);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ThemeMode themeMode,  FlexScheme scheme,  VisualDensityType flexSchemeVisualDensity,  bool trueBlack,  bool denseTextFields)?  $default,) {final _that = this;
switch (_that) {
case _ThemeModel() when $default != null:
return $default(_that.themeMode,_that.scheme,_that.flexSchemeVisualDensity,_that.trueBlack,_that.denseTextFields);case _:
  return null;

}
}

}

/// @nodoc


class _ThemeModel implements ThemeModel {
  const _ThemeModel({this.themeMode = ThemeMode.system, this.scheme = FlexScheme.blackWhite, this.flexSchemeVisualDensity = VisualDensityType.standard, this.trueBlack = false, this.denseTextFields = true});
  

@override@JsonKey() final  ThemeMode themeMode;
@override@JsonKey() final  FlexScheme scheme;
@override@JsonKey() final  VisualDensityType flexSchemeVisualDensity;
@override@JsonKey() final  bool trueBlack;
@override@JsonKey() final  bool denseTextFields;

/// Create a copy of ThemeModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ThemeModelCopyWith<_ThemeModel> get copyWith => __$ThemeModelCopyWithImpl<_ThemeModel>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ThemeModel&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.scheme, scheme) || other.scheme == scheme)&&(identical(other.flexSchemeVisualDensity, flexSchemeVisualDensity) || other.flexSchemeVisualDensity == flexSchemeVisualDensity)&&(identical(other.trueBlack, trueBlack) || other.trueBlack == trueBlack)&&(identical(other.denseTextFields, denseTextFields) || other.denseTextFields == denseTextFields));
}


@override
int get hashCode {
    return Object.hash(runtimeType,themeMode,scheme,flexSchemeVisualDensity,trueBlack,denseTextFields);
}

@override
String toString() {
    return 'ThemeModel(themeMode: $themeMode, scheme: $scheme, flexSchemeVisualDensity: $flexSchemeVisualDensity, trueBlack: $trueBlack, denseTextFields: $denseTextFields)';
}


}

/// @nodoc
abstract mixin class _$ThemeModelCopyWith<$Res> implements $ThemeModelCopyWith<$Res> {
  factory _$ThemeModelCopyWith(_ThemeModel value, $Res Function(_ThemeModel) _then) = __$ThemeModelCopyWithImpl;
@override @useResult
$Res call({
 ThemeMode themeMode, FlexScheme scheme, VisualDensityType flexSchemeVisualDensity, bool trueBlack, bool denseTextFields
});




}
/// @nodoc
class __$ThemeModelCopyWithImpl<$Res>
    implements _$ThemeModelCopyWith<$Res> {
  __$ThemeModelCopyWithImpl(this._self, this._then);

  final _ThemeModel _self;
  final $Res Function(_ThemeModel) _then;

/// Create a copy of ThemeModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? themeMode = null,Object? scheme = null,Object? flexSchemeVisualDensity = null,Object? trueBlack = null,Object? denseTextFields = null,}) {
  return _then(_ThemeModel(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as ThemeMode,scheme: null == scheme ? _self.scheme : scheme // ignore: cast_nullable_to_non_nullable
as FlexScheme,flexSchemeVisualDensity: null == flexSchemeVisualDensity ? _self.flexSchemeVisualDensity : flexSchemeVisualDensity // ignore: cast_nullable_to_non_nullable
as VisualDensityType,trueBlack: null == trueBlack ? _self.trueBlack : trueBlack // ignore: cast_nullable_to_non_nullable
as bool,denseTextFields: null == denseTextFields ? _self.denseTextFields : denseTextFields // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
