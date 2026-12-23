import 'package:freezed_annotation/freezed_annotation.dart';

part 'store_home_kind.freezed.dart';
part 'store_home_kind.g.dart';

@freezed
sealed class StoreHomeKind with _$StoreHomeKind {
  const factory StoreHomeKind({
    required String id,
    required String nameWithArticle,
  }) = _StoreHomeKind;

  factory StoreHomeKind.fromJson(Map<String, dynamic> json) =>
      _$StoreHomeKindFromJson(json);
}
