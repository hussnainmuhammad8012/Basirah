// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'work_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$WorkEntry {
  String get id => throw _privateConstructorUsedError;
  String get dayPlanId => throw _privateConstructorUsedError;
  String? get goalId => throw _privateConstructorUsedError;
  String? get requirementId => throw _privateConstructorUsedError;
  DateTime? get startedAt => throw _privateConstructorUsedError;
  DateTime? get endedAt => throw _privateConstructorUsedError;
  int? get workedMinutes => throw _privateConstructorUsedError;
  int? get qualityRating => throw _privateConstructorUsedError;
  String? get whatWorkedOn => throw _privateConstructorUsedError;
  String? get covered => throw _privateConstructorUsedError;
  String? get left => throw _privateConstructorUsedError;
  String? get note => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Create a copy of WorkEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $WorkEntryCopyWith<WorkEntry> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $WorkEntryCopyWith<$Res> {
  factory $WorkEntryCopyWith(WorkEntry value, $Res Function(WorkEntry) then) =
      _$WorkEntryCopyWithImpl<$Res, WorkEntry>;
  @useResult
  $Res call({
    String id,
    String dayPlanId,
    String? goalId,
    String? requirementId,
    DateTime? startedAt,
    DateTime? endedAt,
    int? workedMinutes,
    int? qualityRating,
    String? whatWorkedOn,
    String? covered,
    String? left,
    String? note,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$WorkEntryCopyWithImpl<$Res, $Val extends WorkEntry>
    implements $WorkEntryCopyWith<$Res> {
  _$WorkEntryCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of WorkEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? dayPlanId = null,
    Object? goalId = freezed,
    Object? requirementId = freezed,
    Object? startedAt = freezed,
    Object? endedAt = freezed,
    Object? workedMinutes = freezed,
    Object? qualityRating = freezed,
    Object? whatWorkedOn = freezed,
    Object? covered = freezed,
    Object? left = freezed,
    Object? note = freezed,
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
            startedAt: freezed == startedAt
                ? _value.startedAt
                : startedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            endedAt: freezed == endedAt
                ? _value.endedAt
                : endedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            workedMinutes: freezed == workedMinutes
                ? _value.workedMinutes
                : workedMinutes // ignore: cast_nullable_to_non_nullable
                      as int?,
            qualityRating: freezed == qualityRating
                ? _value.qualityRating
                : qualityRating // ignore: cast_nullable_to_non_nullable
                      as int?,
            whatWorkedOn: freezed == whatWorkedOn
                ? _value.whatWorkedOn
                : whatWorkedOn // ignore: cast_nullable_to_non_nullable
                      as String?,
            covered: freezed == covered
                ? _value.covered
                : covered // ignore: cast_nullable_to_non_nullable
                      as String?,
            left: freezed == left
                ? _value.left
                : left // ignore: cast_nullable_to_non_nullable
                      as String?,
            note: freezed == note
                ? _value.note
                : note // ignore: cast_nullable_to_non_nullable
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
abstract class _$$WorkEntryImplCopyWith<$Res>
    implements $WorkEntryCopyWith<$Res> {
  factory _$$WorkEntryImplCopyWith(
    _$WorkEntryImpl value,
    $Res Function(_$WorkEntryImpl) then,
  ) = __$$WorkEntryImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String dayPlanId,
    String? goalId,
    String? requirementId,
    DateTime? startedAt,
    DateTime? endedAt,
    int? workedMinutes,
    int? qualityRating,
    String? whatWorkedOn,
    String? covered,
    String? left,
    String? note,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class __$$WorkEntryImplCopyWithImpl<$Res>
    extends _$WorkEntryCopyWithImpl<$Res, _$WorkEntryImpl>
    implements _$$WorkEntryImplCopyWith<$Res> {
  __$$WorkEntryImplCopyWithImpl(
    _$WorkEntryImpl _value,
    $Res Function(_$WorkEntryImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of WorkEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? dayPlanId = null,
    Object? goalId = freezed,
    Object? requirementId = freezed,
    Object? startedAt = freezed,
    Object? endedAt = freezed,
    Object? workedMinutes = freezed,
    Object? qualityRating = freezed,
    Object? whatWorkedOn = freezed,
    Object? covered = freezed,
    Object? left = freezed,
    Object? note = freezed,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$WorkEntryImpl(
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
        startedAt: freezed == startedAt
            ? _value.startedAt
            : startedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        endedAt: freezed == endedAt
            ? _value.endedAt
            : endedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        workedMinutes: freezed == workedMinutes
            ? _value.workedMinutes
            : workedMinutes // ignore: cast_nullable_to_non_nullable
                  as int?,
        qualityRating: freezed == qualityRating
            ? _value.qualityRating
            : qualityRating // ignore: cast_nullable_to_non_nullable
                  as int?,
        whatWorkedOn: freezed == whatWorkedOn
            ? _value.whatWorkedOn
            : whatWorkedOn // ignore: cast_nullable_to_non_nullable
                  as String?,
        covered: freezed == covered
            ? _value.covered
            : covered // ignore: cast_nullable_to_non_nullable
                  as String?,
        left: freezed == left
            ? _value.left
            : left // ignore: cast_nullable_to_non_nullable
                  as String?,
        note: freezed == note
            ? _value.note
            : note // ignore: cast_nullable_to_non_nullable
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

class _$WorkEntryImpl implements _WorkEntry {
  const _$WorkEntryImpl({
    required this.id,
    required this.dayPlanId,
    this.goalId,
    this.requirementId,
    this.startedAt,
    this.endedAt,
    this.workedMinutes,
    this.qualityRating,
    this.whatWorkedOn,
    this.covered,
    this.left,
    this.note,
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
  final DateTime? startedAt;
  @override
  final DateTime? endedAt;
  @override
  final int? workedMinutes;
  @override
  final int? qualityRating;
  @override
  final String? whatWorkedOn;
  @override
  final String? covered;
  @override
  final String? left;
  @override
  final String? note;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'WorkEntry(id: $id, dayPlanId: $dayPlanId, goalId: $goalId, requirementId: $requirementId, startedAt: $startedAt, endedAt: $endedAt, workedMinutes: $workedMinutes, qualityRating: $qualityRating, whatWorkedOn: $whatWorkedOn, covered: $covered, left: $left, note: $note, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$WorkEntryImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.dayPlanId, dayPlanId) ||
                other.dayPlanId == dayPlanId) &&
            (identical(other.goalId, goalId) || other.goalId == goalId) &&
            (identical(other.requirementId, requirementId) ||
                other.requirementId == requirementId) &&
            (identical(other.startedAt, startedAt) ||
                other.startedAt == startedAt) &&
            (identical(other.endedAt, endedAt) || other.endedAt == endedAt) &&
            (identical(other.workedMinutes, workedMinutes) ||
                other.workedMinutes == workedMinutes) &&
            (identical(other.qualityRating, qualityRating) ||
                other.qualityRating == qualityRating) &&
            (identical(other.whatWorkedOn, whatWorkedOn) ||
                other.whatWorkedOn == whatWorkedOn) &&
            (identical(other.covered, covered) || other.covered == covered) &&
            (identical(other.left, left) || other.left == left) &&
            (identical(other.note, note) || other.note == note) &&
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
    startedAt,
    endedAt,
    workedMinutes,
    qualityRating,
    whatWorkedOn,
    covered,
    left,
    note,
    createdAt,
    updatedAt,
  );

  /// Create a copy of WorkEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$WorkEntryImplCopyWith<_$WorkEntryImpl> get copyWith =>
      __$$WorkEntryImplCopyWithImpl<_$WorkEntryImpl>(this, _$identity);
}

abstract class _WorkEntry implements WorkEntry {
  const factory _WorkEntry({
    required final String id,
    required final String dayPlanId,
    final String? goalId,
    final String? requirementId,
    final DateTime? startedAt,
    final DateTime? endedAt,
    final int? workedMinutes,
    final int? qualityRating,
    final String? whatWorkedOn,
    final String? covered,
    final String? left,
    final String? note,
    required final DateTime createdAt,
    required final DateTime updatedAt,
  }) = _$WorkEntryImpl;

  @override
  String get id;
  @override
  String get dayPlanId;
  @override
  String? get goalId;
  @override
  String? get requirementId;
  @override
  DateTime? get startedAt;
  @override
  DateTime? get endedAt;
  @override
  int? get workedMinutes;
  @override
  int? get qualityRating;
  @override
  String? get whatWorkedOn;
  @override
  String? get covered;
  @override
  String? get left;
  @override
  String? get note;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of WorkEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$WorkEntryImplCopyWith<_$WorkEntryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
