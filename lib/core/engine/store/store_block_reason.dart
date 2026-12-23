/// Why an item can't be bought, in the order the reasons are checked.
enum StoreBlockReason {
  owned,
  livingHere,
  membershipActive,
  lifeStage,
  homeKind,
  homeWithSpaces,
  moreSpaces,
  money,
  moneyAfterSale,
  moneyFirstYear;

  /// The life already has it.
  bool get isAlreadyYours =>
      this == owned || this == livingHere || this == membershipActive;

  bool get isAboutHome =>
      this == homeKind || this == homeWithSpaces || this == moreSpaces;
}
