import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alma/core/models/education/education_level.dart';

part 'enrollment.freezed.dart';
part 'enrollment.g.dart';

@freezed
sealed class Enrollment with _$Enrollment {
  const Enrollment._();

  const factory Enrollment({
    required String programId,
    required EducationLevel level,
    required String programName,
    @Default(1) int yearInProgram,
    required int totalYears,
    @Default(0) int repeatsInLevel,
    @Default(true) bool isActive,
    String? branch,
  }) = _Enrollment;

  factory Enrollment.fromJson(Map<String, dynamic> json) =>
      _$EnrollmentFromJson(json);

  /// How old the player was in the first year of the program, being [age] in
  /// the current one.
  int startAgeAt(int age) => age - yearInProgram - repeatsInLevel + 1;
}
