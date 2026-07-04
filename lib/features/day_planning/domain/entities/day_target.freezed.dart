// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_target.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$DayTarget {
  String get id => throw _privateConstructorUsedError;
  String get dayPlanId => throw _privateConstructorUsedError;
  String? get goalId => throw _privateConstructorUsedError;
  String? get requirementId => throw _privateConstructorUsedError;
  int? get plannedMinutes => throw _privateConstructorUsedError;
  int? get actualMinutes => throw _privateConstructorUsedError;
  int? get qualityRating => throw _privateConstructorUsedError;
  String? get note => throw _privateConstructorUsedError;
  String? get covered => throw _privateConstructorUsedError;
  String? get left => throw _privateConstructorUsedError;
  DayTargetStatus get status => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Create a copy of DayTarget
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DayTargetCopyWith<DayTarget> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DayTargetCopyWith<$Res> {
  factory $DayTargetCopyWith(DayTarget value, $Res Function(DayTarget) then) =
      _$DayTargetCopyWithImpl<$Res, DayTarget>;
  @useResult
  $Res call({
    String id,
    String dayPlanId,
    String? goalId,
    String? requirementId,
    int? plannedMinutes,
    int? actualMinutes,
    int? qualityRating,
    String? note,
    String? covered,
    String? left,
    DayTargetStatus status,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$DayTargetCopyWithImpl<$Res, $Val extends DayTarget>
    implements $DayTargetCopyWith<$Res> {
  _$DayTargetCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DayTarget
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? dayPlanId = null,
    Object? goalId = freezed,
    Object? requirementId = freezed,
    Object? plannedMinutes = freezed,
    Object? actualMinutes = freezed,
    Object? qualityRating = freezed,
    Object? note = freezed,
    Object? covered = freezed,
    Object? left = freezed,
    Object? status = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            dayPlanId: null == dayPlanId
                ? _value.dayPlanId
                : dayPlanId // ignore: cast_nullable_to_non_nullable
                      as String,
            goalId: freezed == goalId
                ? _value.goalId
                : goalId // ignore: cast_nullable_to_non_nullable
                      as String?,
            requirementId: freezed == requirementId
                ? _value.requirementId
                : requirementId // ignore: cast_nullable_to_non_nullable
                      as String?,
            plannedMinutes: freezed == plannedMinutes
                ? _value.plannedMinutes
                : plannedMinutes // ignore: cast_nullable_to_non_nullable
                      as int?,
            actualMinutes: freezed == actualMinutes
                ? _value.actualMinutes
                : actualMinutes // ignore: cast_nullable_to_non_nullable
                      as int?,
            qualityRating: freezed == qualityRating
                ? _value.qualityRating
                : qualityRating // ignore: cast_nullable_to_non_nullable
                      as int?,
            note: freezed == note
                ? _value.note
                : note // ignore: cast_nullable_to_non_nullable
                      as String?,
            covered: freezed == covered
                ? _value.covered
                : covered // ignore: cast_nullable_to_non_nullable
                      as String?,
            left: freezed == left
                ? _value.left
                : left // ignore: cast_nullable_to_non_nullable
                      as String?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as DayTargetStatus,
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
abstract class _$$DayTargetImplCopyWith<$Res>
    implements $DayTargetCopyWith<$Res> {
  factory _$$DayTargetImplCopyWith(
    _$DayTargetImpl value,
    $Res Function(_$DayTargetImpl) then,
  ) = __$$DayTargetImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String dayPlanId,
    String? goalId,
    String? requirementId,
    int? plannedMinutes,
    int? actualMinutes,
    int? qualityRating,
    String? note,
    String? covered,
    String? left,
    DayTargetStatus status,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class __$$DayTargetImplCopyWithImpl<$Res>
    extends _$DayTargetCopyWithImpl<$Res, _$DayTargetImpl>
    implements _$$DayTargetImplCopyWith<$Res> {
  __$$DayTargetImplCopyWithImpl(
    _$DayTargetImpl _value,
    $Res Function(_$DayTargetImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DayTarget
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? dayPlanId = null,
    Object? goalId = freezed,
    Object? requirementId = freezed,
    Object? plannedMinutes = freezed,
    Object? actualMinutes = freezed,
    Object? qualityRating = freezed,
    Object? note = freezed,
    Object? covered = freezed,
    Object? left = freezed,
    Object? status = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$DayTargetImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        dayPlanId: null == dayPlanId
            ? _value.dayPlanId
            : dayPlanId // ignore: cast_nullable_to_non_nullable
                  as String,
        goalId: freezed == goalId
            ? _value.goalId
            : goalId // ignore: cast_nullable_to_non_nullable
                  as String?,
        requirementId: freezed == requirementId
            ? _value.requirementId
            : requirementId // ignore: cast_nullable_to_non_nullable
                  as String?,
        plannedMinutes: freezed == plannedMinutes
            ? _value.plannedMinutes
            : plannedMinutes // ignore: cast_nullable_to_non_nullable
                  as int?,
        actualMinutes: freezed == actualMinutes
            ? _value.actualMinutes
            : actualMinutes // ignore: cast_nullable_to_non_nullable
                  as int?,
        qualityRating: freezed == qualityRating
            ? _value.qualityRating
            : qualityRating // ignore: cast_nullable_to_non_nullable
                  as int?,
        note: freezed == note
            ? _value.note
            : note // ignore: cast_nullable_to_non_nullable
                  as String?,
        covered: freezed == covered
            ? _value.covered
            : covered // ignore: cast_nullable_to_non_nullable
                  as String?,
        left: freezed == left
            ? _value.left
            : left // ignore: cast_nullable_to_non_nullable
                  as String?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as DayTargetStatus,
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

class _$DayTargetImpl implements _DayTarget {
  const _$DayTargetImpl({
    required this.id,
    required this.dayPlanId,
    this.goalId,
    this.requirementId,
    this.plannedMinutes,
    this.actualMinutes,
    this.qualityRating,
    this.note,
    this.covered,
    this.left,
    this.status = DayTargetStatus.pending,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  final String id;
  @override
  final String dayPlanId;
  @override
  final String? goalId;
  @override
  final String? requirementId;
  @override
  final int? plannedMinutes;
  @override
  final int? actualMinutes;
  @override
  final int? qualityRating;
  @override
  final String? note;
  @override
  final String? covered;
  @override
  final String? left;
  @override
  @JsonKey()
  final DayTargetStatus status;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'DayTarget(id: $id, dayPlanId: $dayPlanId, goalId: $goalId, requirementId: $requirementId, plannedMinutes: $plannedMinutes, actualMinutes: $actualMinutes, qualityRating: $qualityRating, note: $note, covered: $covered, left: $left, status: $status, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DayTargetImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.dayPlanId, dayPlanId) ||
                other.dayPlanId == dayPlanId) &&
            (identical(other.goalId, goalId) || other.goalId == goalId) &&
            (identical(other.requirementId, requirementId) ||
                other.requirementId == requirementId) &&
            (identical(other.plannedMinutes, plannedMinutes) ||
                other.plannedMinutes == plannedMinutes) &&
            (identical(other.actualMinutes, actualMinutes) ||
                other.actualMinutes == actualMinutes) &&
            (identical(other.qualityRating, qualityRating) ||
                other.qualityRating == qualityRating) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.covered, covered) || other.covered == covered) &&
            (identical(other.left, left) || other.left == left) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    dayPlanId,
    goalId,
    requirementId,
    plannedMinutes,
    actualMinutes,
    qualityRating,
    note,
    covered,
    left,
    status,
    createdAt,
    updatedAt,
  );

  /// Create a copy of DayTarget
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DayTargetImplCopyWith<_$DayTargetImpl> get copyWith =>
      __$$DayTargetImplCopyWithImpl<_$DayTargetImpl>(this, _$identity);
}

abstract class _DayTarget implements DayTarget {
  const factory _DayTarget({
    required final String id,
    required final String dayPlanId,
    final String? goalId,
    final String? requirementId,
    final int? plannedMinutes,
    final int? actualMinutes,
    final int? qualityRating,
    final String? note,
    final String? covered,
    final String? left,
    final DayTargetStatus status,
    required final DateTime createdAt,
    required final DateTime updatedAt,
  }) = _$DayTargetImpl;

  @override
  String get id;
  @override
  String get dayPlanId;
  @override
  String? get goalId;
  @override
  String? get requirementId;
  @override
  int? get plannedMinutes;
  @override
  int? get actualMinutes;
  @override
  int? get qualityRating;
  @override
  String? get note;
  @override
  String? get covered;
  @override
  String? get left;
  @override
  DayTargetStatus get status;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of DayTarget
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DayTargetImplCopyWith<_$DayTargetImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
