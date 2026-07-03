// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'goal.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$Goal {
  String get id => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  String? get why => throw _privateConstructorUsedError;
  String? get fulfillmentPlan => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime? get expectedStartAt => throw _privateConstructorUsedError;
  DateTime? get expectedEndAt => throw _privateConstructorUsedError;
  double? get minimumHoursValue => throw _privateConstructorUsedError;
  MinimumHoursPeriod? get minimumHoursPeriod =>
      throw _privateConstructorUsedError;
  int get activeDaysMask => throw _privateConstructorUsedError;
  GoalStatus get status => throw _privateConstructorUsedError;
  GoalProgressStrategy get progressStrategy =>
      throw _privateConstructorUsedError;
  DateTime? get completedAt => throw _privateConstructorUsedError;
  String? get finalResult => throw _privateConstructorUsedError;
  String? get lessons => throw _privateConstructorUsedError;
  String? get mistakesToAvoid => throw _privateConstructorUsedError;
  String? get futureImprovements => throw _privateConstructorUsedError;
  int get sortOrder => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  DateTime? get deletedAt => throw _privateConstructorUsedError;

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $GoalCopyWith<Goal> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $GoalCopyWith<$Res> {
  factory $GoalCopyWith(Goal value, $Res Function(Goal) then) =
      _$GoalCopyWithImpl<$Res, Goal>;
  @useResult
  $Res call({
    String id,
    String title,
    String? description,
    String? why,
    String? fulfillmentPlan,
    DateTime createdAt,
    DateTime? expectedStartAt,
    DateTime? expectedEndAt,
    double? minimumHoursValue,
    MinimumHoursPeriod? minimumHoursPeriod,
    int activeDaysMask,
    GoalStatus status,
    GoalProgressStrategy progressStrategy,
    DateTime? completedAt,
    String? finalResult,
    String? lessons,
    String? mistakesToAvoid,
    String? futureImprovements,
    int sortOrder,
    DateTime updatedAt,
    DateTime? deletedAt,
  });
}

/// @nodoc
class _$GoalCopyWithImpl<$Res, $Val extends Goal>
    implements $GoalCopyWith<$Res> {
  _$GoalCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? why = freezed,
    Object? fulfillmentPlan = freezed,
    Object? createdAt = null,
    Object? expectedStartAt = freezed,
    Object? expectedEndAt = freezed,
    Object? minimumHoursValue = freezed,
    Object? minimumHoursPeriod = freezed,
    Object? activeDaysMask = null,
    Object? status = null,
    Object? progressStrategy = null,
    Object? completedAt = freezed,
    Object? finalResult = freezed,
    Object? lessons = freezed,
    Object? mistakesToAvoid = freezed,
    Object? futureImprovements = freezed,
    Object? sortOrder = null,
    Object? updatedAt = null,
    Object? deletedAt = freezed,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            description: freezed == description
                ? _value.description
                : description // ignore: cast_nullable_to_non_nullable
                      as String?,
            why: freezed == why
                ? _value.why
                : why // ignore: cast_nullable_to_non_nullable
                      as String?,
            fulfillmentPlan: freezed == fulfillmentPlan
                ? _value.fulfillmentPlan
                : fulfillmentPlan // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
            expectedStartAt: freezed == expectedStartAt
                ? _value.expectedStartAt
                : expectedStartAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            expectedEndAt: freezed == expectedEndAt
                ? _value.expectedEndAt
                : expectedEndAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            minimumHoursValue: freezed == minimumHoursValue
                ? _value.minimumHoursValue
                : minimumHoursValue // ignore: cast_nullable_to_non_nullable
                      as double?,
            minimumHoursPeriod: freezed == minimumHoursPeriod
                ? _value.minimumHoursPeriod
                : minimumHoursPeriod // ignore: cast_nullable_to_non_nullable
                      as MinimumHoursPeriod?,
            activeDaysMask: null == activeDaysMask
                ? _value.activeDaysMask
                : activeDaysMask // ignore: cast_nullable_to_non_nullable
                      as int,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as GoalStatus,
            progressStrategy: null == progressStrategy
                ? _value.progressStrategy
                : progressStrategy // ignore: cast_nullable_to_non_nullable
                      as GoalProgressStrategy,
            completedAt: freezed == completedAt
                ? _value.completedAt
                : completedAt // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            finalResult: freezed == finalResult
                ? _value.finalResult
                : finalResult // ignore: cast_nullable_to_non_nullable
                      as String?,
            lessons: freezed == lessons
                ? _value.lessons
                : lessons // ignore: cast_nullable_to_non_nullable
                      as String?,
            mistakesToAvoid: freezed == mistakesToAvoid
                ? _value.mistakesToAvoid
                : mistakesToAvoid // ignore: cast_nullable_to_non_nullable
                      as String?,
            futureImprovements: freezed == futureImprovements
                ? _value.futureImprovements
                : futureImprovements // ignore: cast_nullable_to_non_nullable
                      as String?,
            sortOrder: null == sortOrder
                ? _value.sortOrder
                : sortOrder // ignore: cast_nullable_to_non_nullable
                      as int,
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
abstract class _$$GoalImplCopyWith<$Res> implements $GoalCopyWith<$Res> {
  factory _$$GoalImplCopyWith(
    _$GoalImpl value,
    $Res Function(_$GoalImpl) then,
  ) = __$$GoalImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String? description,
    String? why,
    String? fulfillmentPlan,
    DateTime createdAt,
    DateTime? expectedStartAt,
    DateTime? expectedEndAt,
    double? minimumHoursValue,
    MinimumHoursPeriod? minimumHoursPeriod,
    int activeDaysMask,
    GoalStatus status,
    GoalProgressStrategy progressStrategy,
    DateTime? completedAt,
    String? finalResult,
    String? lessons,
    String? mistakesToAvoid,
    String? futureImprovements,
    int sortOrder,
    DateTime updatedAt,
    DateTime? deletedAt,
  });
}

/// @nodoc
class __$$GoalImplCopyWithImpl<$Res>
    extends _$GoalCopyWithImpl<$Res, _$GoalImpl>
    implements _$$GoalImplCopyWith<$Res> {
  __$$GoalImplCopyWithImpl(_$GoalImpl _value, $Res Function(_$GoalImpl) _then)
    : super(_value, _then);

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? why = freezed,
    Object? fulfillmentPlan = freezed,
    Object? createdAt = null,
    Object? expectedStartAt = freezed,
    Object? expectedEndAt = freezed,
    Object? minimumHoursValue = freezed,
    Object? minimumHoursPeriod = freezed,
    Object? activeDaysMask = null,
    Object? status = null,
    Object? progressStrategy = null,
    Object? completedAt = freezed,
    Object? finalResult = freezed,
    Object? lessons = freezed,
    Object? mistakesToAvoid = freezed,
    Object? futureImprovements = freezed,
    Object? sortOrder = null,
    Object? updatedAt = null,
    Object? deletedAt = freezed,
  }) {
    return _then(
      _$GoalImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _value.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        why: freezed == why
            ? _value.why
            : why // ignore: cast_nullable_to_non_nullable
                  as String?,
        fulfillmentPlan: freezed == fulfillmentPlan
            ? _value.fulfillmentPlan
            : fulfillmentPlan // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        expectedStartAt: freezed == expectedStartAt
            ? _value.expectedStartAt
            : expectedStartAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        expectedEndAt: freezed == expectedEndAt
            ? _value.expectedEndAt
            : expectedEndAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        minimumHoursValue: freezed == minimumHoursValue
            ? _value.minimumHoursValue
            : minimumHoursValue // ignore: cast_nullable_to_non_nullable
                  as double?,
        minimumHoursPeriod: freezed == minimumHoursPeriod
            ? _value.minimumHoursPeriod
            : minimumHoursPeriod // ignore: cast_nullable_to_non_nullable
                  as MinimumHoursPeriod?,
        activeDaysMask: null == activeDaysMask
            ? _value.activeDaysMask
            : activeDaysMask // ignore: cast_nullable_to_non_nullable
                  as int,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as GoalStatus,
        progressStrategy: null == progressStrategy
            ? _value.progressStrategy
            : progressStrategy // ignore: cast_nullable_to_non_nullable
                  as GoalProgressStrategy,
        completedAt: freezed == completedAt
            ? _value.completedAt
            : completedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        finalResult: freezed == finalResult
            ? _value.finalResult
            : finalResult // ignore: cast_nullable_to_non_nullable
                  as String?,
        lessons: freezed == lessons
            ? _value.lessons
            : lessons // ignore: cast_nullable_to_non_nullable
                  as String?,
        mistakesToAvoid: freezed == mistakesToAvoid
            ? _value.mistakesToAvoid
            : mistakesToAvoid // ignore: cast_nullable_to_non_nullable
                  as String?,
        futureImprovements: freezed == futureImprovements
            ? _value.futureImprovements
            : futureImprovements // ignore: cast_nullable_to_non_nullable
                  as String?,
        sortOrder: null == sortOrder
            ? _value.sortOrder
            : sortOrder // ignore: cast_nullable_to_non_nullable
                  as int,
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

class _$GoalImpl implements _Goal {
  const _$GoalImpl({
    required this.id,
    required this.title,
    this.description,
    this.why,
    this.fulfillmentPlan,
    required this.createdAt,
    this.expectedStartAt,
    this.expectedEndAt,
    this.minimumHoursValue,
    this.minimumHoursPeriod,
    this.activeDaysMask = 127,
    this.status = GoalStatus.draft,
    this.progressStrategy = GoalProgressStrategy.basedOnRequirements,
    this.completedAt,
    this.finalResult,
    this.lessons,
    this.mistakesToAvoid,
    this.futureImprovements,
    this.sortOrder = 0,
    required this.updatedAt,
    this.deletedAt,
  });

  @override
  final String id;
  @override
  final String title;
  @override
  final String? description;
  @override
  final String? why;
  @override
  final String? fulfillmentPlan;
  @override
  final DateTime createdAt;
  @override
  final DateTime? expectedStartAt;
  @override
  final DateTime? expectedEndAt;
  @override
  final double? minimumHoursValue;
  @override
  final MinimumHoursPeriod? minimumHoursPeriod;
  @override
  @JsonKey()
  final int activeDaysMask;
  @override
  @JsonKey()
  final GoalStatus status;
  @override
  @JsonKey()
  final GoalProgressStrategy progressStrategy;
  @override
  final DateTime? completedAt;
  @override
  final String? finalResult;
  @override
  final String? lessons;
  @override
  final String? mistakesToAvoid;
  @override
  final String? futureImprovements;
  @override
  @JsonKey()
  final int sortOrder;
  @override
  final DateTime updatedAt;
  @override
  final DateTime? deletedAt;

  @override
  String toString() {
    return 'Goal(id: $id, title: $title, description: $description, why: $why, fulfillmentPlan: $fulfillmentPlan, createdAt: $createdAt, expectedStartAt: $expectedStartAt, expectedEndAt: $expectedEndAt, minimumHoursValue: $minimumHoursValue, minimumHoursPeriod: $minimumHoursPeriod, activeDaysMask: $activeDaysMask, status: $status, progressStrategy: $progressStrategy, completedAt: $completedAt, finalResult: $finalResult, lessons: $lessons, mistakesToAvoid: $mistakesToAvoid, futureImprovements: $futureImprovements, sortOrder: $sortOrder, updatedAt: $updatedAt, deletedAt: $deletedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$GoalImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.why, why) || other.why == why) &&
            (identical(other.fulfillmentPlan, fulfillmentPlan) ||
                other.fulfillmentPlan == fulfillmentPlan) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.expectedStartAt, expectedStartAt) ||
                other.expectedStartAt == expectedStartAt) &&
            (identical(other.expectedEndAt, expectedEndAt) ||
                other.expectedEndAt == expectedEndAt) &&
            (identical(other.minimumHoursValue, minimumHoursValue) ||
                other.minimumHoursValue == minimumHoursValue) &&
            (identical(other.minimumHoursPeriod, minimumHoursPeriod) ||
                other.minimumHoursPeriod == minimumHoursPeriod) &&
            (identical(other.activeDaysMask, activeDaysMask) ||
                other.activeDaysMask == activeDaysMask) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.progressStrategy, progressStrategy) ||
                other.progressStrategy == progressStrategy) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.finalResult, finalResult) ||
                other.finalResult == finalResult) &&
            (identical(other.lessons, lessons) || other.lessons == lessons) &&
            (identical(other.mistakesToAvoid, mistakesToAvoid) ||
                other.mistakesToAvoid == mistakesToAvoid) &&
            (identical(other.futureImprovements, futureImprovements) ||
                other.futureImprovements == futureImprovements) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.deletedAt, deletedAt) ||
                other.deletedAt == deletedAt));
  }

  @override
  int get hashCode => Object.hashAll([
    runtimeType,
    id,
    title,
    description,
    why,
    fulfillmentPlan,
    createdAt,
    expectedStartAt,
    expectedEndAt,
    minimumHoursValue,
    minimumHoursPeriod,
    activeDaysMask,
    status,
    progressStrategy,
    completedAt,
    finalResult,
    lessons,
    mistakesToAvoid,
    futureImprovements,
    sortOrder,
    updatedAt,
    deletedAt,
  ]);

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$GoalImplCopyWith<_$GoalImpl> get copyWith =>
      __$$GoalImplCopyWithImpl<_$GoalImpl>(this, _$identity);
}

abstract class _Goal implements Goal {
  const factory _Goal({
    required final String id,
    required final String title,
    final String? description,
    final String? why,
    final String? fulfillmentPlan,
    required final DateTime createdAt,
    final DateTime? expectedStartAt,
    final DateTime? expectedEndAt,
    final double? minimumHoursValue,
    final MinimumHoursPeriod? minimumHoursPeriod,
    final int activeDaysMask,
    final GoalStatus status,
    final GoalProgressStrategy progressStrategy,
    final DateTime? completedAt,
    final String? finalResult,
    final String? lessons,
    final String? mistakesToAvoid,
    final String? futureImprovements,
    final int sortOrder,
    required final DateTime updatedAt,
    final DateTime? deletedAt,
  }) = _$GoalImpl;

  @override
  String get id;
  @override
  String get title;
  @override
  String? get description;
  @override
  String? get why;
  @override
  String? get fulfillmentPlan;
  @override
  DateTime get createdAt;
  @override
  DateTime? get expectedStartAt;
  @override
  DateTime? get expectedEndAt;
  @override
  double? get minimumHoursValue;
  @override
  MinimumHoursPeriod? get minimumHoursPeriod;
  @override
  int get activeDaysMask;
  @override
  GoalStatus get status;
  @override
  GoalProgressStrategy get progressStrategy;
  @override
  DateTime? get completedAt;
  @override
  String? get finalResult;
  @override
  String? get lessons;
  @override
  String? get mistakesToAvoid;
  @override
  String? get futureImprovements;
  @override
  int get sortOrder;
  @override
  DateTime get updatedAt;
  @override
  DateTime? get deletedAt;

  /// Create a copy of Goal
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$GoalImplCopyWith<_$GoalImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
