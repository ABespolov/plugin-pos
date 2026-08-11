// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'smoke.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Smoke {

 String get id; int get priceMinor;
/// Create a copy of Smoke
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SmokeCopyWith<Smoke> get copyWith => _$SmokeCopyWithImpl<Smoke>(this as Smoke, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Smoke&&(identical(other.id, id) || other.id == id)&&(identical(other.priceMinor, priceMinor) || other.priceMinor == priceMinor));
}


@override
int get hashCode => Object.hash(runtimeType,id,priceMinor);

@override
String toString() {
  return 'Smoke(id: $id, priceMinor: $priceMinor)';
}


}

/// @nodoc
abstract mixin class $SmokeCopyWith<$Res>  {
  factory $SmokeCopyWith(Smoke value, $Res Function(Smoke) _then) = _$SmokeCopyWithImpl;
@useResult
$Res call({
 String id, int priceMinor
});




}
/// @nodoc
class _$SmokeCopyWithImpl<$Res>
    implements $SmokeCopyWith<$Res> {
  _$SmokeCopyWithImpl(this._self, this._then);

  final Smoke _self;
  final $Res Function(Smoke) _then;

/// Create a copy of Smoke
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? priceMinor = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,priceMinor: null == priceMinor ? _self.priceMinor : priceMinor // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Smoke].
extension SmokePatterns on Smoke {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Smoke value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Smoke() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Smoke value)  $default,){
final _that = this;
switch (_that) {
case _Smoke():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Smoke value)?  $default,){
final _that = this;
switch (_that) {
case _Smoke() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int priceMinor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Smoke() when $default != null:
return $default(_that.id,_that.priceMinor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int priceMinor)  $default,) {final _that = this;
switch (_that) {
case _Smoke():
return $default(_that.id,_that.priceMinor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int priceMinor)?  $default,) {final _that = this;
switch (_that) {
case _Smoke() when $default != null:
return $default(_that.id,_that.priceMinor);case _:
  return null;

}
}

}

/// @nodoc


class _Smoke implements Smoke {
  const _Smoke({required this.id, required this.priceMinor});
  

@override final  String id;
@override final  int priceMinor;

/// Create a copy of Smoke
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SmokeCopyWith<_Smoke> get copyWith => __$SmokeCopyWithImpl<_Smoke>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Smoke&&(identical(other.id, id) || other.id == id)&&(identical(other.priceMinor, priceMinor) || other.priceMinor == priceMinor));
}


@override
int get hashCode => Object.hash(runtimeType,id,priceMinor);

@override
String toString() {
  return 'Smoke(id: $id, priceMinor: $priceMinor)';
}


}

/// @nodoc
abstract mixin class _$SmokeCopyWith<$Res> implements $SmokeCopyWith<$Res> {
  factory _$SmokeCopyWith(_Smoke value, $Res Function(_Smoke) _then) = __$SmokeCopyWithImpl;
@override @useResult
$Res call({
 String id, int priceMinor
});




}
/// @nodoc
class __$SmokeCopyWithImpl<$Res>
    implements _$SmokeCopyWith<$Res> {
  __$SmokeCopyWithImpl(this._self, this._then);

  final _Smoke _self;
  final $Res Function(_Smoke) _then;

/// Create a copy of Smoke
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? priceMinor = null,}) {
  return _then(_Smoke(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,priceMinor: null == priceMinor ? _self.priceMinor : priceMinor // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
