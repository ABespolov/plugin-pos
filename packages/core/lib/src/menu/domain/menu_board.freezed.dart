// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'menu_board.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MenuGroup {

 MenuCategory get category; List<MenuItem> get items;
/// Create a copy of MenuGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MenuGroupCopyWith<MenuGroup> get copyWith => _$MenuGroupCopyWithImpl<MenuGroup>(this as MenuGroup, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MenuGroup&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.items, items));
}


@override
int get hashCode => Object.hash(runtimeType,category,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'MenuGroup(category: $category, items: $items)';
}


}

/// @nodoc
abstract mixin class $MenuGroupCopyWith<$Res>  {
  factory $MenuGroupCopyWith(MenuGroup value, $Res Function(MenuGroup) _then) = _$MenuGroupCopyWithImpl;
@useResult
$Res call({
 MenuCategory category, List<MenuItem> items
});




}
/// @nodoc
class _$MenuGroupCopyWithImpl<$Res>
    implements $MenuGroupCopyWith<$Res> {
  _$MenuGroupCopyWithImpl(this._self, this._then);

  final MenuGroup _self;
  final $Res Function(MenuGroup) _then;

/// Create a copy of MenuGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? category = null,Object? items = null,}) {
  return _then(_self.copyWith(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as MenuCategory,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<MenuItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [MenuGroup].
extension MenuGroupPatterns on MenuGroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MenuGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MenuGroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MenuGroup value)  $default,){
final _that = this;
switch (_that) {
case _MenuGroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MenuGroup value)?  $default,){
final _that = this;
switch (_that) {
case _MenuGroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MenuCategory category,  List<MenuItem> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MenuGroup() when $default != null:
return $default(_that.category,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MenuCategory category,  List<MenuItem> items)  $default,) {final _that = this;
switch (_that) {
case _MenuGroup():
return $default(_that.category,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MenuCategory category,  List<MenuItem> items)?  $default,) {final _that = this;
switch (_that) {
case _MenuGroup() when $default != null:
return $default(_that.category,_that.items);case _:
  return null;

}
}

}

/// @nodoc


class _MenuGroup implements MenuGroup {
  const _MenuGroup({required this.category, required final  List<MenuItem> items}): _items = items;
  

@override final  MenuCategory category;
 final  List<MenuItem> _items;
@override List<MenuItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of MenuGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MenuGroupCopyWith<_MenuGroup> get copyWith => __$MenuGroupCopyWithImpl<_MenuGroup>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MenuGroup&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other._items, _items));
}


@override
int get hashCode => Object.hash(runtimeType,category,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'MenuGroup(category: $category, items: $items)';
}


}

/// @nodoc
abstract mixin class _$MenuGroupCopyWith<$Res> implements $MenuGroupCopyWith<$Res> {
  factory _$MenuGroupCopyWith(_MenuGroup value, $Res Function(_MenuGroup) _then) = __$MenuGroupCopyWithImpl;
@override @useResult
$Res call({
 MenuCategory category, List<MenuItem> items
});




}
/// @nodoc
class __$MenuGroupCopyWithImpl<$Res>
    implements _$MenuGroupCopyWith<$Res> {
  __$MenuGroupCopyWithImpl(this._self, this._then);

  final _MenuGroup _self;
  final $Res Function(_MenuGroup) _then;

/// Create a copy of MenuGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? category = null,Object? items = null,}) {
  return _then(_MenuGroup(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as MenuCategory,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<MenuItem>,
  ));
}


}

/// @nodoc
mixin _$MenuBoard {

 List<MenuGroup> get groups; int get itemCount; int get soldOutCount;
/// Create a copy of MenuBoard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MenuBoardCopyWith<MenuBoard> get copyWith => _$MenuBoardCopyWithImpl<MenuBoard>(this as MenuBoard, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MenuBoard&&const DeepCollectionEquality().equals(other.groups, groups)&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.soldOutCount, soldOutCount) || other.soldOutCount == soldOutCount));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(groups),itemCount,soldOutCount);

@override
String toString() {
  return 'MenuBoard(groups: $groups, itemCount: $itemCount, soldOutCount: $soldOutCount)';
}


}

/// @nodoc
abstract mixin class $MenuBoardCopyWith<$Res>  {
  factory $MenuBoardCopyWith(MenuBoard value, $Res Function(MenuBoard) _then) = _$MenuBoardCopyWithImpl;
@useResult
$Res call({
 List<MenuGroup> groups, int itemCount, int soldOutCount
});




}
/// @nodoc
class _$MenuBoardCopyWithImpl<$Res>
    implements $MenuBoardCopyWith<$Res> {
  _$MenuBoardCopyWithImpl(this._self, this._then);

  final MenuBoard _self;
  final $Res Function(MenuBoard) _then;

/// Create a copy of MenuBoard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? groups = null,Object? itemCount = null,Object? soldOutCount = null,}) {
  return _then(_self.copyWith(
groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<MenuGroup>,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,soldOutCount: null == soldOutCount ? _self.soldOutCount : soldOutCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [MenuBoard].
extension MenuBoardPatterns on MenuBoard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MenuBoard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MenuBoard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MenuBoard value)  $default,){
final _that = this;
switch (_that) {
case _MenuBoard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MenuBoard value)?  $default,){
final _that = this;
switch (_that) {
case _MenuBoard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<MenuGroup> groups,  int itemCount,  int soldOutCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MenuBoard() when $default != null:
return $default(_that.groups,_that.itemCount,_that.soldOutCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<MenuGroup> groups,  int itemCount,  int soldOutCount)  $default,) {final _that = this;
switch (_that) {
case _MenuBoard():
return $default(_that.groups,_that.itemCount,_that.soldOutCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<MenuGroup> groups,  int itemCount,  int soldOutCount)?  $default,) {final _that = this;
switch (_that) {
case _MenuBoard() when $default != null:
return $default(_that.groups,_that.itemCount,_that.soldOutCount);case _:
  return null;

}
}

}

/// @nodoc


class _MenuBoard extends MenuBoard {
  const _MenuBoard({required final  List<MenuGroup> groups, required this.itemCount, required this.soldOutCount}): _groups = groups,super._();
  

 final  List<MenuGroup> _groups;
@override List<MenuGroup> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}

@override final  int itemCount;
@override final  int soldOutCount;

/// Create a copy of MenuBoard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MenuBoardCopyWith<_MenuBoard> get copyWith => __$MenuBoardCopyWithImpl<_MenuBoard>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MenuBoard&&const DeepCollectionEquality().equals(other._groups, _groups)&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.soldOutCount, soldOutCount) || other.soldOutCount == soldOutCount));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_groups),itemCount,soldOutCount);

@override
String toString() {
  return 'MenuBoard(groups: $groups, itemCount: $itemCount, soldOutCount: $soldOutCount)';
}


}

/// @nodoc
abstract mixin class _$MenuBoardCopyWith<$Res> implements $MenuBoardCopyWith<$Res> {
  factory _$MenuBoardCopyWith(_MenuBoard value, $Res Function(_MenuBoard) _then) = __$MenuBoardCopyWithImpl;
@override @useResult
$Res call({
 List<MenuGroup> groups, int itemCount, int soldOutCount
});




}
/// @nodoc
class __$MenuBoardCopyWithImpl<$Res>
    implements _$MenuBoardCopyWith<$Res> {
  __$MenuBoardCopyWithImpl(this._self, this._then);

  final _MenuBoard _self;
  final $Res Function(_MenuBoard) _then;

/// Create a copy of MenuBoard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? groups = null,Object? itemCount = null,Object? soldOutCount = null,}) {
  return _then(_MenuBoard(
groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<MenuGroup>,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,soldOutCount: null == soldOutCount ? _self.soldOutCount : soldOutCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
