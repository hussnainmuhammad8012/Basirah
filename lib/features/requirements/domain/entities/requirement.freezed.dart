// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'requirement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$Requirement {
  String get id => throw _privateConstructorUsedError;
  String? get goalId => throw _privateConstructorUsedError;
  String? get parentRequirementId => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  String? get whyFits => throw _privateConstructorUsedError;
  int? get importanceRating => throw _privateConstructorUsedError;
  DateTime? get expectedStartAt => throw _privateConstructorUsedError;
  DateTime? get expectedEndAt => throw _privateConstructorUsedError;
  DateTime? get startedAt => throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;
  RequirementStatus get status => throw _privateConstructorUsedError;
  String? get overallExperience => throw _privateConstructorUsedError;
  String? get lessons => throw _privateConstructorUsedError;
  int get sortOrder => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  DateTime? get deletedAt => throw _privateConstructorUsedError;

  /// Create a copy of Requirement
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RequirementCopyWith<Requirement> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RequirementCopyWith<$Res> {
  factory $RequirementCopyWith(
    Requirement value,
    $Res Function(Requirement) then,
  ) = _$RequirementCopyWithImpl<$Res, Requirement>;
  @useResult
  $Res call({
    String id,
    String? goalId,
    String? parentRequirementId,
    String title,
    String? description,
    String? whyFits,
    int? importanceRating,
    DateTime? expectedStartAt,
    DateTime? expectedEndAt,
    DateTime? startedAt,
    DateTime? completedAt,
    RequirementStatus status,
    String? overallExperience,
    String? lessons,
    int sortOrder,
    DateTime createdAt,
    DateTime updatedAt,
    DateTime? deletedAt,
  });
}

/// @nodoc
class _$RequirementCopyWithImpl<$Res, $Val extends Requirement>
    implements $RequirementCopyWith<$Res> {
  _$RequirementCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Requirement
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? goalId = freezed,
    Object? parentRequirementId = freezed,
    Object? title = null,
    Object? description = freezed,
    Object? whyFits = freezed,
    Object? importanceRating = freezed,
    Object? expectedStartAt = freezed,
    Object? expectedEndAt = freezed,
    Object? startedAt = freezed,
    Object? completedAt = freezed,
    Object? status = null,
    Object? overallExperience = freezed,
    Object? lessons = freezed,
    Object? sortOrder = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? deletedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            goalId: freezed == goalId
                ? _value.goalId
                : goalId // ignore: cast_nullable_to_non_nullable
                      as String?,
            parentRequirementId: freezed == parentRequirementId
                ? _value.parentRequirementId
                : parentRequirementId // ignore: cast_nullable_to_non_nullable
                      as String?,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            whyFits: freezed == whyFits
                ? _value.whyFits
                : whyFits // ignore: cast_nullable_to_non_nullable
                      as String?,
            importanceRating: freezed == importanceRating
                ? _value.importanceRating
                : importanceRating // ignore: cast_nullable_to_non_nullable
                      as int?,
            expectedStartAt: freezed == expectedStartAt
                ? _value.expectedStartAt
                : expectedStartAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            expectedEndAt: freezed == expectedEndAt
                ? _value.expectedEndAt
                : expectedEndAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            startedAt: freezed == startedAt
                ? _value.startedAt
                : startedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            completedAt: freezed == completedAt
                ? _value.completedAt
                : completedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as RequirementStatus,
            overallExperience: freezed == overallExperience
                ? _value.overallExperience
                : overallExperience // ignore: cast_nullable_to_non_nullable
                      as String?,
            lessons: freezed == lessons
                ? _value.lessons
                : lessons // ignore: cast_nullable_to_non_nullable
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
            deletedAt: freezed == deletedAt
                ? _value.deletedAt
                : deletedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$RequirementImplCopyWith<$Res>
    implements $RequirementCopyWith<$Res> {
  factory _$$RequirementImplCopyWith(
    _$RequirementImpl value,
    $Res Function(_$RequirementImpl) then,
  ) = __$$RequirementImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String? goalId,
    String? parentRequirementId,
    String title,
    String? description,
    String? whyFits,
    int? importanceRating,
    DateTime? expectedStartAt,
    DateTime? expectedEndAt,
    DateTime? startedAt,
    DateTime? completedAt,
    RequirementStatus status,
    String? overallExperience,
    String? lessons,
    int sortOrder,
    DateTime createdAt,
    DateTime updatedAt,
    DateTime? deletedAt,
  });
}

/// @nodoc
class __$$RequirementImplCopyWithImpl<$Res>
    extends _$RequirementCopyWithImpl<$Res, _$RequirementImpl>
    implements _$$RequirementImplCopyWith<$Res> {
  __$$RequirementImplCopyWithImpl(
    _$RequirementImpl _value,
    $Res Function(_$RequirementImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of Requirement
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? goalId = freezed,
    Object? parentRequirementId = freezed,
    Object? title = null,
    Object? description = freezed,
    Object? whyFits = freezed,
    Object? importanceRating = freezed,
    Object? expectedStartAt = freezed,
    Object? expectedEndAt = freezed,
    Object? startedAt = freezed,
    Object? completedAt = freezed,
    Object? status = null,
    Object? overallExperience = freezed,
    Object? lessons = freezed,
    Object? sortOrder = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? deletedAt = freezed,
  }) {
    return _then(
      _$RequirementImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        goalId: freezed == goalId
            ? _value.goalId
            : goalId // ignore: cast_nullable_to_non_nullable
                  as String?,
        parentRequirementId: freezed == parentRequirementId
            ? _value.parentRequirementId
            : parentRequirementId // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        whyFits: freezed == whyFits
            ? _value.whyFits
            : whyFits // ignore: cast_nullable_to_non_nullable
                  as String?,
        importanceRating: freezed == importanceRating
            ? _value.importanceRating
            : importanceRating // ignore: cast_nullable_to_non_nullable
                  as int?,
        expectedStartAt: freezed == expectedStartAt
            ? _value.expectedStartAt
            : expectedStartAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        expectedEndAt: freezed == expectedEndAt
            ? _value.expectedEndAt
            : expectedEndAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        startedAt: freezed == startedAt
            ? _value.startedAt
            : startedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        completedAt: freezed == completedAt
            ? _value.completedAt
            : completedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as RequirementStatus,
        overallExperience: freezed == overallExperience
            ? _value.overallExperience
            : overallExperience // ignore: cast_nullable_to_non_nullable
                  as String?,
        lessons: freezed == lessons
            ? _value.lessons
            : lessons // ignore: cast_nullable_to_non_nullable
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
        deletedAt: freezed == deletedAt
            ? _value.deletedAt
            : deletedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc

class _$RequirementImpl implements _Requirement {
  const _$RequirementImpl({
    required this.id,
    this.goalId,
    this.parentRequirementId,
    required this.title,
    this.description,
    this.whyFits,
    this.importanceRating,
    this.expectedStartAt,
    this.expectedEndAt,
    this.startedAt,
    this.completedAt,
    this.status = RequirementStatus.notStarted,
    this.overallExperience,
    this.lessons,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  @override
  final String? goalId;
  @override
  final String? parentRequirementId;
  @override
  final String title;
  @override
  final String? description;
  @override
  final String? whyFits;
  @override
  final int? importanceRating;
  @override
  final DateTime? expectedStartAt;
  @override
  final DateTime? expectedEndAt;
  @override
  final DateTime? startedAt;
  @override
  final DateTime? completedAt;
  @override
  @JsonKey()
  final RequirementStatus status;
  @override
  final String? overallExperience;
  @override
  final String? lessons;
  @override
  @JsonKey()
  final int sortOrder;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String toString() {
    return 'Requirement(id: $id, goalId: $goalId, parentRequirementId: $parentRequirementId, title: $title, description: $description, whyFits: $whyFits, importanceRating: $importanceRating, expectedStartAt: $expectedStartAt, expectedEndAt: $expectedEndAt, startedAt: $startedAt, completedAt: $completedAt, status: $status, overallExperience: $overallExperience, lessons: $lessons, sortOrder: $sortOrder, createdAt: $createdAt, updatedAt: $updatedAt, deletedAt: $deletedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RequirementImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.goalId, goalId) || other.goalId == goalId) &&
            (identical(other.parentRequirementId, parentRequirementId) ||
                other.parentRequirementId == parentRequirementId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.whyFits, whyFits) || other.whyFits == whyFits) &&
            (identical(other.importanceRating, importanceRating) ||
                other.importanceRating == importanceRating) &&
            (identical(other.expectedStartAt, expectedStartAt) ||
                other.expectedStartAt == expectedStartAt) &&
            (identical(other.expectedEndAt, expectedEndAt) ||
                other.expectedEndAt == expectedEndAt) &&
            (identical(other.startedAt, startedAt) ||
                other.startedAt == startedAt) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.overallExperience, overallExperience) ||
                other.overallExperience == overallExperience) &&
            (identical(other.lessons, lessons) || other.lessons == lessons) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.deletedAt, deletedAt) ||
                other.deletedAt == deletedAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    goalId,
    parentRequirementId,
    title,
    description,
    whyFits,
    importanceRating,
    expectedStartAt,
    expectedEndAt,
    startedAt,
    completedAt,
    status,
    overallExperience,
    lessons,
    sortOrder,
    createdAt,
    updatedAt,
    deletedAt,
  );

  /// Create a copy of Requirement
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RequirementImplCopyWith<_$RequirementImpl> get copyWith =>
      __$$RequirementImplCopyWithImpl<_$RequirementImpl>(this, _$identity);
}

abstract class _Requirement implements Requirement {
  const factory _Requirement({
    required final String id,
    final String? goalId,
    final String? parentRequirementId,
    required final String title,
    final String? description,
    final String? whyFits,
    final int? importanceRating,
    final DateTime? expectedStartAt,
    final DateTime? expectedEndAt,
    final DateTime? startedAt,
    final DateTime? completedAt,
    final RequirementStatus status,
    final String? overallExperience,
    final String? lessons,
    final int sortOrder,
    required final DateTime createdAt,
    required final DateTime updatedAt,
    final DateTime? deletedAt,
  }) = _$RequirementImpl;

  @override
  String get id;
  @override
  String? get goalId;
  @override
  String? get parentRequirementId;
  @override
  String get title;
  @override
  String? get description;
  @override
  String? get whyFits;
  @override
  int? get importanceRating;
  @override
  DateTime? get expectedStartAt;
  @override
  DateTime? get expectedEndAt;
  @override
  DateTime? get startedAt;
  @override
  DateTime? get completedAt;
  @override
  RequirementStatus get status;
  @override
  String? get overallExperience;
  @override
  String? get lessons;
  @override
  int get sortOrder;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  DateTime? get deletedAt;

  /// Create a copy of Requirement
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RequirementImplCopyWith<_$RequirementImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
