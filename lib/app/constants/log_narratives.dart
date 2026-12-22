import 'package:alma/app/utils/number_format.dart';
import 'package:alma/core/models/store/store_effect_type.dart';

/// Narrative log messages for life simulation events.
/// Used when creating user-friendly log entries (education, work, life flows).
class LogNarratives {
  LogNarratives._();

  // --- Life ---
  static const String lifeBorn = 'A new life began.';
  static String lifeTurnedAge(int age) => 'You turned $age years old.';
  static const String lifeDiedHealth = 'Your health gave out.';
  static const String lifeDiedOldAge = 'You lived to a ripe old age.';
  static const String lifeDiedNatural = 'You passed away peacefully.';
  static String lifeDiedEvent(String eventTitle) =>
      'Your life ended during: $eventTitle.';

  // --- Education ---
  static String educationEnrolled(String programName) =>
      'You enrolled in $programName.';
  static String educationPassedYear(int year, String programName) =>
      'You passed year $year of $programName.';
  static String educationFailedYear(int year, String programName) =>
      'You did not pass year $year of $programName.';
  static String educationFailedYearRepeating(int year, String programName) =>
      'You had to repeat year $year of $programName.';
  static String educationGraduated(String programName, int grade) =>
      'You graduated from $programName with a final grade of $grade%.';
  static String educationKickedOut(String programName) =>
      'You were asked to leave $programName.';
  static String educationDroppedOut(String programName) =>
      'You decided to leave $programName.';

  // --- Work: applications & hiring ---
  static String workHired(String jobTitle, String jobName) =>
      'You were hired as $jobTitle at $jobName.';
  static String workApplicationRejected(String jobName) =>
      'Your application to $jobName was not successful.';
  static String workInterviewRejected(String jobName) =>
      'After the interview, $jobName decided to go with another candidate.';

  // --- Work: employment ---
  static String workQuit(String jobName) => 'You left your job at $jobName.';
  static String workFired(String jobName) => 'You were let go from $jobName.';
  static String workPromoted(String newTitle, String jobName) =>
      'You were promoted to $newTitle at $jobName.';
  static String workPromotionDenied(String jobName) =>
      'Your request for a promotion at $jobName was not approved.';
  static String workCasualCompleted(String jobName, String amount) =>
      'Your casual role at $jobName ended. You earned $amount.';
  static String workEarnedSalary(String jobName, String amount) =>
      'You earned $amount from your work at $jobName.';

  // --- Social ---
  static String socialMetNpc(String npcName, String typeLabel) =>
      'You met $npcName, a new $typeLabel.';
  static String socialActionDeclined(String npcName, String actionName) =>
      '$npcName declined your invitation to ${actionName.toLowerCase()}.';
  static String socialRelationshipForgotten(String npcName) =>
      'You lost touch with $npcName.';
  static String socialRelationshipUpgraded(String npcName, String newType) =>
      'Your relationship with $npcName evolved — they are now your $newType.';

  // --- Store: items are in lower case, amounts are already formatted ---
  static String storeBought(String itemWithArticle, String amount) =>
      'You bought $itemWithArticle for $amount.';
  static String storeSignedUp(String itemWithArticle) =>
      'You signed up for $itemWithArticle.';
  static String storeBoughtHome(String itemWithArticle, String amount) =>
      'You bought $itemWithArticle for $amount and moved in.';
  static String storeRentedHome(String itemWithArticle, String amount) =>
      'You moved into $itemWithArticle. The rent is $amount a year.';
  static String storeSold(String item, String amount) =>
      'You sold your $item for $amount.';
  static String storeLeftHome(String item) => 'You moved out of your $item.';
  static const String storeBackToFamilyHome =
      'You went back to the family home.';
  static String storeObjectsDidNotFit(String amount, List<String> items) =>
      "You sold what didn't fit in the new home for $amount: "
      '${_joinNames(items)}.';
  static String storeObjectsSoldWithHome(String amount, List<String> items) =>
      'With no space left for them, you sold your home objects for $amount: '
      '${_joinNames(items)}.';
  static String storeCancelled(String item) => 'You cancelled your $item.';
  static String storeWoreOut(String item, int years) =>
      'Your $item wore out after $years ${years == 1 ? 'year' : 'years'}.';
  static String storeYearlyCostsPaid(String amount) =>
      'You paid $amount in yearly costs.';
  static String storeLostRentedHome(String item) =>
      "You couldn't pay the rent and had to leave your $item.";
  static String storeLostOwnedHome(String item, String amount) =>
      "You couldn't pay the upkeep and had to sell your $item for $amount.";
  static String storeLostMembership(String item) =>
      "You couldn't pay for your $item, so it was cancelled.";
  static String storeLostObject(String item, String amount) =>
      "You sold your $item for $amount because you couldn't pay its yearly "
      'cost.';
  static String storeYearlyEffects(List<String> effects) =>
      'What you own made a difference this year: ${effects.join(', ')}.';
  static const String storeNoYearlyEffects =
      'What you own made no difference this year.';

  /// One effect inside [storeYearlyEffects].
  static String storeEffect(StoreEffectType type, double value) {
    final String signed = formatSignedNumber(value);
    final int count = value.round();
    return switch (type) {
      StoreEffectType.workPerformance => 'work performance $signed',
      StoreEffectType.studyPerformance => 'study performance $signed',
      StoreEffectType.freeDays =>
        count == 1 ? '1 more free day' : '$count more free days',
      StoreEffectType.physical => 'physical health $signed',
      StoreEffectType.mental => 'mental health $signed',
      StoreEffectType.stress => 'stress $signed',
      StoreEffectType.slowerDecline => 'health declines $count% slower',
    };
  }

  static String _joinNames(List<String> names) => names.length < 2
      ? names.join()
      : '${names.take(names.length - 1).join(', ')} and ${names.last}';
}
