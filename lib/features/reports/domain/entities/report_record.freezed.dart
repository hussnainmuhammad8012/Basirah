// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'report_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ReportRecord {
  String get id => throw _privateConstructorUsedError;
  ReportType get reportType => throw _privateConstructorUsedError;
  ReportFormat get format => throw _privateConstructorUsedError;
  String get title => throw _privateConstructorUsedError;
  DateTime? get dateRangeStart => throw _privateConstructorUsedError;
  DateTime? get dateRangeEnd => throw _privateConstructorUsedError;
  String? get goalId => throw _privateConstructorUsedError;
  String? get requirementId => throw _privateConstructorUsedError;
  String? get filePath => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;

  /// Create a copy of ReportRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ReportRecordCopyWith<ReportRecord> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReportRecordCopyWith<$Res> {
  factory $ReportRecordCopyWith(
    ReportRecord value,
    $Res Function(ReportRecord) then,
  ) = _$ReportRecordCopyWithImpl<$Res, ReportRecord>;
  @useResult
  $Res call({
    String id,
    ReportType reportType,
    ReportFormat format,
    String title,
    DateTime? dateRangeStart,
    DateTime? dateRangeEnd,
    String? goalId,
    String? requirementId,
    String? filePath,
    DateTime createdAt,
  });
}

/// @nodoc
class _$ReportRecordCopyWithImpl<$Res, $Val extends ReportRecord>
    implements $ReportRecordCopyWith<$Res> {
  _$ReportRecordCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ReportRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? reportType = null,
    Object? format = null,
    Object? title = null,
    Object? dateRangeStart = freezed,
    Object? dateRangeEnd = freezed,
    Object? goalId = freezed,
    Object? requirementId = freezed,
    Object? filePath = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            reportType: null == reportType
                ? _value.reportType
                : reportType // ignore: cast_nullable_to_non_nullable
                      as ReportType,
            format: null == format
                ? _value.format
                : format // ignore: cast_nullable_to_non_nullable
                      as ReportFormat,
            title: null == title
                ? _value.title
                : title // ignore: cast_nullable_to_non_nullable
                      as String,
            dateRangeStart: freezed == dateRangeStart
                ? _value.dateRangeStart
                : dateRangeStart // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            dateRangeEnd: freezed == dateRangeEnd
                ? _value.dateRangeEnd
                : dateRangeEnd // ignore: cast_nullable_to_non_nullable
                      as DateTime?,
            goalId: freezed == goalId
                ? _value.goalId
                : goalId // ignore: cast_nullable_to_non_nullable
                      as String?,
            requirementId: freezed == requirementId
                ? _value.requirementId
                : requirementId // ignore: cast_nullable_to_non_nullable
                      as String?,
            filePath: freezed == filePath
                ? _value.filePath
                : filePath // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as DateTime,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$ReportRecordImplCopyWith<$Res>
    implements $ReportRecordCopyWith<$Res> {
  factory _$$ReportRecordImplCopyWith(
    _$ReportRecordImpl value,
    $Res Function(_$ReportRecordImpl) then,
  ) = __$$ReportRecordImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    ReportType reportType,
    ReportFormat format,
    String title,
    DateTime? dateRangeStart,
    DateTime? dateRangeEnd,
    String? goalId,
    String? requirementId,
    String? filePath,
    DateTime createdAt,
  });
}

/// @nodoc
class __$$ReportRecordImplCopyWithImpl<$Res>
    extends _$ReportRecordCopyWithImpl<$Res, _$ReportRecordImpl>
    implements _$$ReportRecordImplCopyWith<$Res> {
  __$$ReportRecordImplCopyWithImpl(
    _$ReportRecordImpl _value,
    $Res Function(_$ReportRecordImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ReportRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? reportType = null,
    Object? format = null,
    Object? title = null,
    Object? dateRangeStart = freezed,
    Object? dateRangeEnd = freezed,
    Object? goalId = freezed,
    Object? requirementId = freezed,
    Object? filePath = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _$ReportRecordImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        reportType: null == reportType
            ? _value.reportType
            : reportType // ignore: cast_nullable_to_non_nullable
                  as ReportType,
        format: null == format
            ? _value.format
            : format // ignore: cast_nullable_to_non_nullable
                  as ReportFormat,
        title: null == title
            ? _value.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        dateRangeStart: freezed == dateRangeStart
            ? _value.dateRangeStart
            : dateRangeStart // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        dateRangeEnd: freezed == dateRangeEnd
            ? _value.dateRangeEnd
            : dateRangeEnd // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        goalId: freezed == goalId
            ? _value.goalId
            : goalId // ignore: cast_nullable_to_non_nullable
                  as String?,
        requirementId: freezed == requirementId
            ? _value.requirementId
            : requirementId // ignore: cast_nullable_to_non_nullable
                  as String?,
        filePath: freezed == filePath
            ? _value.filePath
            : filePath // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// @nodoc

class _$ReportRecordImpl implements _ReportRecord {
  const _$ReportRecordImpl({
    required this.id,
    required this.reportType,
    this.format = ReportFormat.markdown,
    required this.title,
    this.dateRangeStart,
    this.dateRangeEnd,
    this.goalId,
    this.requirementId,
    this.filePath,
    required this.createdAt,
  });

  @override
  final String id;
  @override
  final ReportType reportType;
  @override
  @JsonKey()
  final ReportFormat format;
  @override
  final String title;
  @override
  final DateTime? dateRangeStart;
  @override
  final DateTime? dateRangeEnd;
  @override
  final String? goalId;
  @override
  final String? requirementId;
  @override
  final String? filePath;
  @override
  final DateTime createdAt;

  @override
  String toString() {
    return 'ReportRecord(id: $id, reportType: $reportType, format: $format, title: $title, dateRangeStart: $dateRangeStart, dateRangeEnd: $dateRangeEnd, goalId: $goalId, requirementId: $requirementId, filePath: $filePath, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReportRecordImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.reportType, reportType) ||
                other.reportType == reportType) &&
            (identical(other.format, format) || other.format == format) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.dateRangeStart, dateRangeStart) ||
                other.dateRangeStart == dateRangeStart) &&
            (identical(other.dateRangeEnd, dateRangeEnd) ||
                other.dateRangeEnd == dateRangeEnd) &&
            (identical(other.goalId, goalId) || other.goalId == goalId) &&
            (identical(other.requirementId, requirementId) ||
                other.requirementId == requirementId) &&
            (identical(other.filePath, filePath) ||
                other.filePath == filePath) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    reportType,
    format,
    title,
    dateRangeStart,
    dateRangeEnd,
    goalId,
    requirementId,
    filePath,
    createdAt,
  );

  /// Create a copy of ReportRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ReportRecordImplCopyWith<_$ReportRecordImpl> get copyWith =>
      __$$ReportRecordImplCopyWithImpl<_$ReportRecordImpl>(this, _$identity);
}

abstract class _ReportRecord implements ReportRecord {
  const factory _ReportRecord({
    required final String id,
    required final ReportType reportType,
    final ReportFormat format,
    required final String title,
    final DateTime? dateRangeStart,
    final DateTime? dateRangeEnd,
    final String? goalId,
    final String? requirementId,
    final String? filePath,
    required final DateTime createdAt,
  }) = _$ReportRecordImpl;

  @override
  String get id;
  @override
  ReportType get reportType;
  @override
  ReportFormat get format;
  @override
  String get title;
  @override
  DateTime? get dateRangeStart;
  @override
  DateTime? get dateRangeEnd;
  @override
  String? get goalId;
  @override
  String? get requirementId;
  @override
  String? get filePath;
  @override
  DateTime get createdAt;

  /// Create a copy of ReportRecord
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ReportRecordImplCopyWith<_$ReportRecordImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
