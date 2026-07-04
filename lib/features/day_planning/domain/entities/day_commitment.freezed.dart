// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_commitment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$DayCommitment {
  String get id => throw _privateConstructorUsedError;
  String get dayPlanId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get details => throw _privateConstructorUsedError;
  String? get linkedGoalId => throw _privateConstructorUsedError;
  String? get linkedRequirementId => throw _privateConstructorUsedError;
  CommitmentStatus get status => throw _privateConstructorUsedError;
  String? get resultNote => throw _privateConstructorUsedError;
  int get sortOrder => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  /// Create a copy of DayCommitment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $DayCommitmentCopyWith<DayCommitment> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $DayCommitmentCopyWith<$Res> {
  factory $DayCommitmentCopyWith(
    DayCommitment value,
    $Res Function(DayCommitment) then,
  ) = _$DayCommitmentCopyWithImpl<$Res, DayCommitment>;
  @useResult
  $Res call({
    String id,
    String dayPlanId,
    String title,
    String? details,
    String? linkedGoalId,
    String? linkedRequirementId,
    CommitmentStatus status,
    String? resultNote,
    int sortOrder,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$DayCommitmentCopyWithImpl<$Res, $Val extends DayCommitment>
    implements $DayCommitmentCopyWith<$Res> {
  _$DayCommitmentCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of DayCommitment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? dayPlanId = null,
    Object? title = null,
    Object? details = freezed,
    Object? linkedGoalId = freezed,
    Object? linkedRequirementId = freezed,
    Object? status = null,
    Object? resultNote = freezed,
    Object? sortOrder = null,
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
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            details: freezed == details
                ? _value.details
                : details // ignore: cast_nullable_to_non_nullable
                      as String?,
            linkedGoalId: freezed == linkedGoalId
                ? _value.linkedGoalId
                : linkedGoalId // ignore: cast_nullable_to_non_nullable
                      as String?,
            linkedRequirementId: freezed == linkedRequirementId
                ? _value.linkedRequirementId
                : linkedRequirementId // ignore: cast_nullable_to_non_nullable
                      as String?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as CommitmentStatus,
            resultNote: freezed == resultNote
                ? _value.resultNote
                : resultNote // ignore: cast_nullable_to_non_nullable
                      as String?,
            sortOrder: null == sortOrder
                ? _value.sortOrder
                : sortOrder // ignore: cast_nullable_to_non_nullable
                      as int,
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
abstract class _$$DayCommitmentImplCopyWith<$Res>
    implements $DayCommitmentCopyWith<$Res> {
  factory _$$DayCommitmentImplCopyWith(
    _$DayCommitmentImpl value,
    $Res Function(_$DayCommitmentImpl) then,
  ) = __$$DayCommitmentImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String dayPlanId,
    String title,
    String? details,
    String? linkedGoalId,
    String? linkedRequirementId,
    CommitmentStatus status,
    String? resultNote,
    int sortOrder,
    DateTime createdAt,
    DateTime updatedAt,
  });
}

/// @nodoc
class __$$DayCommitmentImplCopyWithImpl<$Res>
    extends _$DayCommitmentCopyWithImpl<$Res, _$DayCommitmentImpl>
    implements _$$DayCommitmentImplCopyWith<$Res> {
  __$$DayCommitmentImplCopyWithImpl(
    _$DayCommitmentImpl _value,
    $Res Function(_$DayCommitmentImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of DayCommitment
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? dayPlanId = null,
    Object? title = null,
    Object? details = freezed,
    Object? linkedGoalId = freezed,
    Object? linkedRequirementId = freezed,
    Object? status = null,
    Object? resultNote = freezed,
    Object? sortOrder = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _$DayCommitmentImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        dayPlanId: null == dayPlanId
            ? _value.dayPlanId
            : dayPlanId // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        details: freezed == details
            ? _value.details
            : details // ignore: cast_nullable_to_non_nullable
                  as String?,
        linkedGoalId: freezed == linkedGoalId
            ? _value.linkedGoalId
            : linkedGoalId // ignore: cast_nullable_to_non_nullable
                  as String?,
        linkedRequirementId: freezed == linkedRequirementId
            ? _value.linkedRequirementId
            : linkedRequirementId // ignore: cast_nullable_to_non_nullable
                  as String?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as CommitmentStatus,
        resultNote: freezed == resultNote
            ? _value.resultNote
            : resultNote // ignore: cast_nullable_to_non_nullable
                  as String?,
        sortOrder: null == sortOrder
            ? _value.sortOrder
            : sortOrder // ignore: cast_nullable_to_non_nullable
                  as int,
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

class _$DayCommitmentImpl implements _DayCommitment {
  const _$DayCommitmentImpl({
    required this.id,
    required this.dayPlanId,
    required this.title,
    this.details,
    this.linkedGoalId,
    this.linkedRequirementId,
    this.status = CommitmentStatus.pending,
    this.resultNote,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  final String id;
  @override
  final String dayPlanId;
  @override
  final String title;
  @override
  final String? details;
  @override
  final String? linkedGoalId;
  @override
  final String? linkedRequirementId;
  @override
  @JsonKey()
  final CommitmentStatus status;
  @override
  final String? resultNote;
  @override
  @JsonKey()
  final int sortOrder;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'DayCommitment(id: $id, dayPlanId: $dayPlanId, title: $title, details: $details, linkedGoalId: $linkedGoalId, linkedRequirementId: $linkedRequirementId, status: $status, resultNote: $resultNote, sortOrder: $sortOrder, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$DayCommitmentImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.dayPlanId, dayPlanId) ||
                other.dayPlanId == dayPlanId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.details, details) || other.details == details) &&
            (identical(other.linkedGoalId, linkedGoalId) ||
                other.linkedGoalId == linkedGoalId) &&
            (identical(other.linkedRequirementId, linkedRequirementId) ||
                other.linkedRequirementId == linkedRequirementId) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.resultNote, resultNote) ||
                other.resultNote == resultNote) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder) &&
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
    title,
    details,
    linkedGoalId,
    linkedRequirementId,
    status,
    resultNote,
    sortOrder,
    createdAt,
    updatedAt,
  );

  /// Create a copy of DayCommitment
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$DayCommitmentImplCopyWith<_$DayCommitmentImpl> get copyWith =>
      __$$DayCommitmentImplCopyWithImpl<_$DayCommitmentImpl>(this, _$identity);
}

abstract class _DayCommitment implements DayCommitment {
  const factory _DayCommitment({
    required final String id,
    required final String dayPlanId,
    required final String title,
    final String? details,
    final String? linkedGoalId,
    final String? linkedRequirementId,
    final CommitmentStatus status,
    final String? resultNote,
    final int sortOrder,
    required final DateTime createdAt,
    required final DateTime updatedAt,
  }) = _$DayCommitmentImpl;

  @override
  String get id;
  @override
  String get dayPlanId;
  @override
  String get title;
  @override
  String? get details;
  @override
  String? get linkedGoalId;
  @override
  String? get linkedRequirementId;
  @override
  CommitmentStatus get status;
  @override
  String? get resultNote;
  @override
  int get sortOrder;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;

  /// Create a copy of DayCommitment
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$DayCommitmentImplCopyWith<_$DayCommitmentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
