// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$DayPlan {
  String get id => throw _privateConstructorUsedError;
  DateTime get localDate => throw _privateConstructorUsedError;
  DayType get dayType => throw _privateConstructorUsedError;
  String? get title => throw _privateConstructorUsedError;
  DateTime? get plannedStartAt => throw _privateConstructorUsedError;
  DateTime? get plannedEndAt => throw _privateConstructorUsedError;
  DateTime? get endOfDayAt => throw _privateConstructorUsedError;
  DayStatus get status => throw _privateConstructorUsedError;
  String? get summary => throw _privateConstructorUsedError;
  String? get reflection => throw _privateConstructorUsedError;
  String? get tomorrowRisk => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Create a copy of DayPlan
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DayPlanCopyWith<DayPlan> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DayPlanCopyWith<$Res> {
  factory $DayPlanCopyWith(DayPlan value, $Res Function(DayPlan) then) =
      _$DayPlanCopyWithImpl<$Res, DayPlan>;
  @useResult
  $Res call({
    String id,
    DateTime localDate,
    DayType dayType,
    String? title,
    DateTime? plannedStartAt,
    DateTime? plannedEndAt,
    DateTime? endOfDayAt,
    DayStatus status,
    String? summary,
    String? reflection,
    String? tomorrowRisk,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$DayPlanCopyWithImpl<$Res, $Val extends DayPlan>
    implements $DayPlanCopyWith<$Res> {
  _$DayPlanCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DayPlan
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? localDate = null,
    Object? dayType = null,
    Object? title = freezed,
    Object? plannedStartAt = freezed,
    Object? plannedEndAt = freezed,
    Object? endOfDayAt = freezed,
    Object? status = null,
    Object? summary = freezed,
    Object? reflection = freezed,
    Object? tomorrowRisk = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            localDate: null == localDate
                ? _value.localDate
                : localDate // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            dayType: null == dayType
                ? _value.dayType
                : dayType // ignore: cast_nullable_to_non_nullable
                      as DayType,
            title: freezed == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String?,
            plannedStartAt: freezed == plannedStartAt
                ? _value.plannedStartAt
                : plannedStartAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            plannedEndAt: freezed == plannedEndAt
                ? _value.plannedEndAt
                : plannedEndAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            endOfDayAt: freezed == endOfDayAt
                ? _value.endOfDayAt
                : endOfDayAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as DayStatus,
            summary: freezed == summary
                ? _value.summary
                : summary // ignore: cast_nullable_to_non_nullable
                      as String?,
            reflection: freezed == reflection
                ? _value.reflection
                : reflection // ignore: cast_nullable_to_non_nullable
                      as String?,
            tomorrowRisk: freezed == tomorrowRisk
                ? _value.tomorrowRisk
                : tomorrowRisk // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            updatedAt: null == updatedAt
                ? _value.updatedAt
                : updatedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$DayPlanImplCopyWith<$Res> implements $DayPlanCopyWith<$Res> {
  factory _$$DayPlanImplCopyWith(
    _$DayPlanImpl value,
    $Res Function(_$DayPlanImpl) then,
  ) = __$$DayPlanImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    DateTime localDate,
    DayType dayType,
    String? title,
    DateTime? plannedStartAt,
    DateTime? plannedEndAt,
    DateTime? endOfDayAt,
    DayStatus status,
    String? summary,
    String? reflection,
    String? tomorrowRisk,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class __$$DayPlanImplCopyWithImpl<$Res>
    extends _$DayPlanCopyWithImpl<$Res, _$DayPlanImpl>
    implements _$$DayPlanImplCopyWith<$Res> {
  __$$DayPlanImplCopyWithImpl(
    _$DayPlanImpl _value,
    $Res Function(_$DayPlanImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DayPlan
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? localDate = null,
    Object? dayType = null,
    Object? title = freezed,
    Object? plannedStartAt = freezed,
    Object? plannedEndAt = freezed,
    Object? endOfDayAt = freezed,
    Object? status = null,
    Object? summary = freezed,
    Object? reflection = freezed,
    Object? tomorrowRisk = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$DayPlanImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        localDate: null == localDate
            ? _value.localDate
            : localDate // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        dayType: null == dayType
            ? _value.dayType
            : dayType // ignore: cast_nullable_to_non_nullable
                  as DayType,
        title: freezed == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String?,
        plannedStartAt: freezed == plannedStartAt
            ? _value.plannedStartAt
            : plannedStartAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        plannedEndAt: freezed == plannedEndAt
            ? _value.plannedEndAt
            : plannedEndAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        endOfDayAt: freezed == endOfDayAt
            ? _value.endOfDayAt
            : endOfDayAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as DayStatus,
        summary: freezed == summary
            ? _value.summary
            : summary // ignore: cast_nullable_to_non_nullable
                  as String?,
        reflection: freezed == reflection
            ? _value.reflection
            : reflection // ignore: cast_nullable_to_non_nullable
                  as String?,
        tomorrowRisk: freezed == tomorrowRisk
            ? _value.tomorrowRisk
            : tomorrowRisk // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: null == updatedAt
            ? _value.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc

class _$DayPlanImpl implements _DayPlan {
  const _$DayPlanImpl({
    required this.id,
    required this.localDate,
    this.dayType = DayType.singleGoal,
    this.title,
    this.plannedStartAt,
    this.plannedEndAt,
    this.endOfDayAt,
    this.status = DayStatus.planned,
    this.summary,
    this.reflection,
    this.tomorrowRisk,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  final String id;
  @override
  final DateTime localDate;
  @override
  @JsonKey()
  final DayType dayType;
  @override
  final String? title;
  @override
  final DateTime? plannedStartAt;
  @override
  final DateTime? plannedEndAt;
  @override
  final DateTime? endOfDayAt;
  @override
  @JsonKey()
  final DayStatus status;
  @override
  final String? summary;
  @override
  final String? reflection;
  @override
  final String? tomorrowRisk;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'DayPlan(id: $id, localDate: $localDate, dayType: $dayType, title: $title, plannedStartAt: $plannedStartAt, plannedEndAt: $plannedEndAt, endOfDayAt: $endOfDayAt, status: $status, summary: $summary, reflection: $reflection, tomorrowRisk: $tomorrowRisk, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DayPlanImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.localDate, localDate) ||
                other.localDate == localDate) &&
            (identical(other.dayType, dayType) || other.dayType == dayType) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.plannedStartAt, plannedStartAt) ||
                other.plannedStartAt == plannedStartAt) &&
            (identical(other.plannedEndAt, plannedEndAt) ||
                other.plannedEndAt == plannedEndAt) &&
            (identical(other.endOfDayAt, endOfDayAt) ||
                other.endOfDayAt == endOfDayAt) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.summary, summary) || other.summary == summary) &&
            (identical(other.reflection, reflection) ||
                other.reflection == reflection) &&
            (identical(other.tomorrowRisk, tomorrowRisk) ||
                other.tomorrowRisk == tomorrowRisk) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    localDate,
    dayType,
    title,
    plannedStartAt,
    plannedEndAt,
    endOfDayAt,
    status,
    summary,
    reflection,
    tomorrowRisk,
    createdAt,
    updatedAt,
  );

  /// Create a copy of DayPlan
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DayPlanImplCopyWith<_$DayPlanImpl> get copyWith =>
      __$$DayPlanImplCopyWithImpl<_$DayPlanImpl>(this, _$identity);
}

abstract class _DayPlan implements DayPlan {
  const factory _DayPlan({
    required final String id,
    required final DateTime localDate,
    final DayType dayType,
    final String? title,
    final DateTime? plannedStartAt,
    final DateTime? plannedEndAt,
    final DateTime? endOfDayAt,
    final DayStatus status,
    final String? summary,
    final String? reflection,
    final String? tomorrowRisk,
    required final DateTime createdAt,
    required final DateTime updatedAt,
  }) = _$DayPlanImpl;

  @override
  String get id;
  @override
  DateTime get localDate;
  @override
  DayType get dayType;
  @override
  String? get title;
  @override
  DateTime? get plannedStartAt;
  @override
  DateTime? get plannedEndAt;
  @override
  DateTime? get endOfDayAt;
  @override
  DayStatus get status;
  @override
  String? get summary;
  @override
  String? get reflection;
  @override
  String? get tomorrowRisk;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of DayPlan
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DayPlanImplCopyWith<_$DayPlanImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
