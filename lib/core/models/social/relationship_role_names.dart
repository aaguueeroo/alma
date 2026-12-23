import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:alma/core/models/enums/gender.dart';

part 'relationship_role_names.freezed.dart';
part 'relationship_role_names.g.dart';

/// The word for what a person is to the player, as used inside a sentence.
@freezed
sealed class RelationshipRoleNames with _$RelationshipRoleNames {
  const RelationshipRoleNames._();

  const factory RelationshipRoleNames({
    required String male,
    required String female,
    required String neutral,
  }) = _RelationshipRoleNames;

  factory RelationshipRoleNames.fromJson(Map<String, dynamic> json) =>
      _$RelationshipRoleNamesFromJson(json);

  String forGender(Gender? gender) => switch (gender) {
    Gender.male => male,
    Gender.female => female,
    Gender.other || null => neutral,
  };
}
