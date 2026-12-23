/// What came of asking for an event in the debug screens.
enum DebugTriggerResult {
  /// It waits in the life for the player's choice.
  triggered,

  /// Another event waits, which must be answered first.
  anotherIsWaiting,

  /// The life has ended, or nobody in it can fill the cast.
  impossible,
}
