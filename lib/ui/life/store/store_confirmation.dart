/// The texts of one confirmation, in the order they are read.
class StoreConfirmation {
  const StoreConfirmation({
    required this.title,
    required this.messages,
    required this.confirmLabel,
    required this.dismissLabel,
    this.soldHeader,
    this.soldRows = const [],
    this.keptMessage,
    this.total,
  });

  final String title;
  final List<String> messages;

  /// Said before [soldRows], when there are any.
  final String? soldHeader;
  final List<String> soldRows;
  final String? keptMessage;

  /// The money at the end, set apart from the rest.
  final String? total;
  final String confirmLabel;
  final String dismissLabel;
}
