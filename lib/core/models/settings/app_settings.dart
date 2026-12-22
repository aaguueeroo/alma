import 'package:alma/core/models/settings/text_size.dart';

/// Preferences of the device, shared by every soul and life.
class AppSettings {
  const AppSettings({
    this.textSize = TextSize.normal,
    this.showDebugButton = false,
  });

  final TextSize textSize;
  final bool showDebugButton;

  AppSettings copyWith({TextSize? textSize, bool? showDebugButton}) {
    return AppSettings(
      textSize: textSize ?? this.textSize,
      showDebugButton: showDebugButton ?? this.showDebugButton,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.textSize == textSize &&
      other.showDebugButton == showDebugButton;

  @override
  int get hashCode => Object.hash(textSize, showDebugButton);
}
