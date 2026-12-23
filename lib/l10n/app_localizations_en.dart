// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Alma';

  @override
  String get newGame => 'New Game';

  @override
  String get loadGame => 'Load Game';

  @override
  String get achievements => 'Achievements';

  @override
  String get settings => 'Settings';

  @override
  String get continueSoul => 'Continue Soul';

  @override
  String get createNewSoul => 'Create New Soul';

  @override
  String get archive => 'Archive';

  @override
  String get soulWorld => 'Soul World';

  @override
  String livesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lives remaining',
      one: '1 life remaining',
    );
    return '$_temp0';
  }

  @override
  String get soulSubjects => 'Soul Subjects';

  @override
  String get chooseLife => 'Choose a Life';

  @override
  String get startLife => 'Start Life';

  @override
  String get nextYear => 'Next Year';

  @override
  String timeRemaining(String time) {
    return 'Time Remaining: $time';
  }

  @override
  String year(int year) {
    return 'Year $year';
  }

  @override
  String age(int age) {
    return 'Age $age';
  }

  @override
  String get skills => 'Skills';

  @override
  String get traits => 'Traits';

  @override
  String get habits => 'Habits';

  @override
  String get relationships => 'Relationships';

  @override
  String get education => 'Education';

  @override
  String get work => 'Work';

  @override
  String get health => 'Health';

  @override
  String get social => 'Social';

  @override
  String get intelligence => 'Intelligence';

  @override
  String get creativity => 'Creativity';

  @override
  String get communication => 'Communication';

  @override
  String get emotionalStability => 'Emotional Stability';

  @override
  String get fitness => 'Fitness';

  @override
  String get compassion => 'Compassion';

  @override
  String get compassionDescription => 'Empathy and kindness toward others.';

  @override
  String get discipline => 'Discipline';

  @override
  String get disciplineDescription => 'Self-control and dedication to goals.';

  @override
  String get courage => 'Courage';

  @override
  String get courageDescription => 'Bravery in facing challenges and fears.';

  @override
  String get wisdom => 'Wisdom';

  @override
  String get wisdomDescription => 'Insight and sound judgment from experience.';

  @override
  String get fun => 'Fun';

  @override
  String get funDescription => 'Joy, playfulness, and enjoyment of life.';

  @override
  String get humility => 'Humility';

  @override
  String get humilityDescription =>
      'Modesty and awareness of one\'s limitations.';

  @override
  String get nirvana => 'Nirvana';

  @override
  String get nirvanaMessage => 'Your soul has achieved enlightenment.';

  @override
  String get gameOver => 'Game Over';

  @override
  String get gameOverMessage => 'Your soul has exhausted all its lives.';

  @override
  String get lifeSummary => 'Life Summary';

  @override
  String get pastLivesSummary => 'Past Lives Summary';

  @override
  String get noPastLivesYet =>
      'No past lives yet. Complete a life to see its summary here.';

  @override
  String get viewPastLives => 'View Past Lives';

  @override
  String get death => 'Death';

  @override
  String get deleteSoul => 'Delete Soul';

  @override
  String get confirmDelete => 'Are you sure you want to delete this soul?';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get back => 'Back';

  @override
  String get emptySaveSlot => 'Empty Slot';

  @override
  String get saveSlots => 'Save Slots';

  @override
  String get returnToMenu => 'Return to Menu';

  @override
  String get noSoulsYet => 'No souls yet. Create one to get started!';

  @override
  String get noAchievementsYet =>
      'No achievements yet. Complete lives to unlock them.';

  @override
  String get createSoulError => 'Could not create soul. Please try again.';

  @override
  String get retry => 'Retry';

  @override
  String get achievementsLoadError =>
      'Could not load achievements. Please try again.';

  @override
  String get createSoul => 'Create Soul';

  @override
  String get soulName => 'Soul Name';

  @override
  String get passed => 'Passed';

  @override
  String get notPassed => 'Not Passed';

  @override
  String get actions => 'Actions';

  @override
  String get performAction => 'Perform';

  @override
  String get continueLife => 'Continue Life';

  @override
  String currentLifeInfo(String templateName, int year, int age) {
    return '$templateName • Year $year, Age $age';
  }

  @override
  String get tabWork => 'Work';

  @override
  String get tabEducation => 'Education';

  @override
  String get tabLife => 'Life';

  @override
  String get tabHealth => 'Health';

  @override
  String get tabRelations => 'Social';

  @override
  String get store => 'Store';

  @override
  String storeMoney(String amount) {
    return 'You have $amount';
  }

  @override
  String get storeMyThings => 'My Things';

  @override
  String get storeShelfHome => 'Home';

  @override
  String get storeShelfWork => 'Work';

  @override
  String get storeShelfStudy => 'Study';

  @override
  String get storeShelfHealth => 'Health';

  @override
  String get storeShelfEmpty => 'Nothing on this shelf yet.';

  @override
  String get storeLoadError => 'Could not load the store. Please try again.';

  @override
  String get storeClosedEvent =>
      'Answer this year\'s event first. Then the store will open.';

  @override
  String get storeClosedDeath => 'This life has ended, so the store is closed.';

  @override
  String get storeKindRentedHome => 'Rented home';

  @override
  String get storeKindOwnedHome => 'Home to buy';

  @override
  String get storeKindObject => 'Object';

  @override
  String get storeKindHomeObject => 'Home object';

  @override
  String get storeKindMembership => 'Membership';

  @override
  String get storePriceLabel => 'Price';

  @override
  String get storeRentLabel => 'Rent';

  @override
  String get storeUpkeepLabel => 'Upkeep';

  @override
  String get storeYearlyCostLabel => 'Yearly cost';

  @override
  String storeAmountPerYear(String amount) {
    return '$amount a year';
  }

  @override
  String get storeLastsLabel => 'Lasts';

  @override
  String storeLastsYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get storeSpacesLabel => 'Spaces';

  @override
  String storeHomeSpaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spaces',
      one: '1 space',
      zero: 'No spaces',
    );
    return '$_temp0';
  }

  @override
  String storeTakesSpaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Takes $count spaces',
      one: 'Takes 1 space',
    );
    return '$_temp0';
  }

  @override
  String get storeSpacesHint =>
      'Home objects, like a home office, each take up spaces.';

  @override
  String get storeEffectsLabel => 'Each year';

  @override
  String get storeEffectsHint =>
      'Effects start at the end of this year. Work and study effects only count while you work or study.';

  @override
  String get storeDaysHint => 'You get the extra days from next year.';

  @override
  String storeEffectWork(String value) {
    return 'Work performance $value';
  }

  @override
  String storeEffectStudy(String value) {
    return 'Study performance $value';
  }

  @override
  String storeEffectFreeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more free days',
      one: '1 more free day',
    );
    return '$_temp0';
  }

  @override
  String storeEffectPhysical(String value) {
    return 'Physical health $value';
  }

  @override
  String storeEffectMental(String value) {
    return 'Mental health $value';
  }

  @override
  String storeEffectStress(String value) {
    return 'Stress $value';
  }

  @override
  String storeEffectSlowerDecline(int percent) {
    return 'Health declines $percent% slower';
  }

  @override
  String storeEffectUntilAge(String effect, int age) {
    return '$effect until age $age';
  }

  @override
  String storeEffectExpired(int age) {
    return 'No effect after age $age';
  }

  @override
  String storeEffectNotAdded(String item) {
    return 'Slower health decline doesn\'t add up with your $item. Only the stronger one counts.';
  }

  @override
  String get storeOwned => 'Owned';

  @override
  String get storeYourHome => 'You live here';

  @override
  String get storeMembershipActive => 'You\'re a member';

  @override
  String get storeUnlocksTeenager => 'Unlocks as a teenager';

  @override
  String get storeUnlocksAdult => 'Unlocks as an adult';

  @override
  String get storeUnlocksSenior => 'Unlocks as a senior';

  @override
  String storeNeedsHomeKind(String homeKind) {
    return 'Needs $homeKind';
  }

  @override
  String storeNeedsHomeSpaces(int needed) {
    String _temp0 = intl.Intl.pluralLogic(
      needed,
      locale: localeName,
      other: 'Needs a home with $needed free spaces',
      one: 'Needs a home with 1 free space',
    );
    return '$_temp0';
  }

  @override
  String storeNeedsMoreSpaces(int needed, int free) {
    String _temp0 = intl.Intl.pluralLogic(
      needed,
      locale: localeName,
      other: 'Needs $needed free spaces',
      one: 'Needs 1 free space',
    );
    return '$_temp0. Your home has $free.';
  }

  @override
  String storeNeedsMoney(String amount) {
    return 'You need $amount more';
  }

  @override
  String storeNeedsMoneyAfterSale(String amount, String oldHome) {
    return 'You need $amount more, even after selling your $oldHome';
  }

  @override
  String storeNeedsMoneyFirstYear(String amount) {
    return 'You need $amount more to cover the first year';
  }

  @override
  String get storeBuy => 'Buy';

  @override
  String get storeRent => 'Rent';

  @override
  String get storeSignUp => 'Sign Up';

  @override
  String get storeMoveIn => 'Move In';

  @override
  String get storeMoveHome => 'Move Home';

  @override
  String get storeSell => 'Sell';

  @override
  String get storeMoveOut => 'Move Out';

  @override
  String get storeCancelMembership => 'Cancel Membership';

  @override
  String get storeKeep => 'Keep';

  @override
  String get storeStay => 'Stay';

  @override
  String storeBuyTitle(String itemWithArticle) {
    return 'Buy $itemWithArticle?';
  }

  @override
  String storeBuyMessage(String amount) {
    return 'You\'ll pay $amount now.';
  }

  @override
  String storeSignUpTitle(String itemWithArticle) {
    return 'Sign up for $itemWithArticle?';
  }

  @override
  String storeYearlyCostNotice(String amount) {
    return 'It costs $amount at the end of each year.';
  }

  @override
  String get storeUnpaidSoldNotice => 'If you can\'t pay, it will be sold.';

  @override
  String get storeUnpaidCancelledNotice =>
      'If you can\'t pay, it will be cancelled.';

  @override
  String storeMoveTitle(String itemWithArticle) {
    return 'Move into $itemWithArticle?';
  }

  @override
  String storeRentNotice(String amount) {
    return 'The rent is $amount, paid at the end of each year. If you can\'t pay, you\'ll have to leave.';
  }

  @override
  String storeMoveOldHomeSold(String oldHome, String amount) {
    return 'Your $oldHome will be sold for $amount.';
  }

  @override
  String storeMoveOldHomeLeft(String oldHome) {
    return 'You\'ll leave your $oldHome.';
  }

  @override
  String get storeMoveSoldHeader =>
      'These don\'t fit in the new home and will be sold:';

  @override
  String storeSoldRow(String itemName, String amount) {
    return '$itemName: $amount';
  }

  @override
  String storeMoveKept(String items) {
    return 'These move with you: $items.';
  }

  @override
  String storeMoneyAfter(String amount) {
    return 'You\'ll have $amount left.';
  }

  @override
  String storeSellTitle(String item) {
    return 'Sell your $item?';
  }

  @override
  String storeSellMessage(String amount, String price) {
    return 'You\'ll get $amount. You paid $price.';
  }

  @override
  String storeSellHomeMessage(String amount, int percent, String price) {
    return 'You\'ll get $amount, after a $percent% selling cost. You paid $price.';
  }

  @override
  String storeMoveOutTitle(String item) {
    return 'Move out of your $item?';
  }

  @override
  String get storeMoveOutMessage => 'Moving out costs nothing.';

  @override
  String get storeBackToFamilyHome => 'You\'ll go back to the family home.';

  @override
  String get storeLeaveSoldHeader =>
      'The family home has no space for these, so they will be sold:';

  @override
  String storeLeaveTotal(String amount) {
    return 'You\'ll get $amount in total.';
  }

  @override
  String storeCancelMembershipTitle(String item) {
    return 'Cancel your $item?';
  }

  @override
  String get storeCancelMembershipMessage =>
      'Cancelling costs nothing. You\'ll stop getting its effects.';

  @override
  String get storeMyHome => 'Home';

  @override
  String get storeFamilyHome => 'Family home';

  @override
  String get storeFamilyHomeDescription =>
      'Free to live in, with no spaces for home objects.';

  @override
  String storeSpacesUsed(int used, int total, int free) {
    return '$used of $total spaces used, $free free';
  }

  @override
  String get storeNoSpaces => 'No spaces for home objects';

  @override
  String get storeMyObjects => 'Objects';

  @override
  String get storeMyMemberships => 'Memberships';

  @override
  String storeYearsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years left',
      one: '1 year left',
    );
    return '$_temp0';
  }

  @override
  String storeSellsFor(String amount) {
    return 'Sells for $amount';
  }

  @override
  String storeTotalYearlyCost(String amount) {
    return 'Total yearly cost: $amount';
  }

  @override
  String get storeNoYearlyCosts => 'No yearly costs';

  @override
  String get storeMyThingsEmpty =>
      'You don\'t own any objects yet. What you buy in the store will appear here.';

  @override
  String get storeGoToStore => 'Go to Store';

  @override
  String get storeItemLocked => 'Locked';

  @override
  String storeItemSemantics(String itemName, String cost, String status) {
    return '$itemName, $cost, $status';
  }

  @override
  String storeSellSemantics(String item) {
    return 'Sell your $item';
  }

  @override
  String storeCancelSemantics(String item) {
    return 'Cancel your $item';
  }

  @override
  String storeMoveOutSemantics(String item) {
    return 'Move out of your $item';
  }

  @override
  String get storeLogFilter => 'Store';

  @override
  String storeListPair(String first, String last) {
    return '$first and $last';
  }

  @override
  String storeListMore(String first, String next) {
    return '$first, $next';
  }

  @override
  String get exitLife => 'Exit Life';

  @override
  String get exitLifeConfirmTitle => 'Leave this life?';

  @override
  String get exitLifeConfirmMessage =>
      'You will return to the soul world. Your progress is saved.';

  @override
  String get notImplementedYet => 'Not yet implemented';

  @override
  String get nextYearSkipRemaining => 'Next Year';

  @override
  String get jobTitle => 'Job';

  @override
  String get salary => 'Salary';

  @override
  String salaryAmount(String amount) {
    return '$amount/yr';
  }

  @override
  String get getJob => 'Get Job';

  @override
  String get jobActions => 'Actions';

  @override
  String get noWorkHistory => 'No work history yet';

  @override
  String get noWorkEvents => 'No work events yet';

  @override
  String get effort => 'Effort';

  @override
  String get cv => 'CV';

  @override
  String get availableJobs => 'Available Jobs';

  @override
  String get noJobsAvailable => 'No jobs available yet';

  @override
  String get studyTitle => 'Studies';

  @override
  String get grade => 'Grade';

  @override
  String get enroll => 'Enroll';

  @override
  String get dropOut => 'Drop out';

  @override
  String get enrollDialogTitle => 'Enroll in a program';

  @override
  String get enrollDialogDescription =>
      'Select a program you wish to enroll in.';

  @override
  String get noProgramsAvailable => 'No programs available to enroll in.';

  @override
  String get educationLevelPreschool => 'Preschool';

  @override
  String get educationLevelMiddleSchool => 'Middle School';

  @override
  String get educationLevelHighSchool => 'High School';

  @override
  String get educationLevelUniversity => 'University';

  @override
  String get educationLevelMaster => 'Master';

  @override
  String get educationLevelDoctorate => 'Doctorate';

  @override
  String get studyActions => 'Actions';

  @override
  String get noStudyHistory => 'No degrees obtained yet';

  @override
  String get noEducationEvents => 'No education events yet';

  @override
  String get degrees => 'Degrees';

  @override
  String get availableDegrees => 'Available Degrees';

  @override
  String get noDegreesAvailable => 'No degrees available yet';

  @override
  String healthStatus(int value) {
    return 'Health: $value';
  }

  @override
  String get healthActions => 'Health Actions';

  @override
  String get physicalHealth => 'Physical Health';

  @override
  String get mentalHealth => 'Mental Health';

  @override
  String get diagnosedConditions => 'Diagnosed Conditions';

  @override
  String get symptoms => 'Symptoms';

  @override
  String youFeelSymptoms(String symptoms) {
    return 'You feel: $symptoms';
  }

  @override
  String get hospital => 'Hospital';

  @override
  String get noHealthActionsAvailable =>
      'No health actions available this year.';

  @override
  String get healthBlocksWork =>
      'Your health condition prevents you from working this year.';

  @override
  String get healthBlocksStudy =>
      'Your health condition prevents you from studying this year.';

  @override
  String get healthBlocksWorkAndStudy =>
      'Your health condition prevents you from working and studying this year.';

  @override
  String get filterAll => 'All';

  @override
  String get filterFamily => 'Family';

  @override
  String get filterFriends => 'Friends';

  @override
  String get filterLove => 'Love';

  @override
  String get filterWork => 'Work';

  @override
  String get noRelationships => 'No relationships yet';

  @override
  String get noOneInCategory => 'No one in this category';

  @override
  String get noInteractionsRecorded => 'No interactions recorded yet';

  @override
  String get relationshipProgress => 'Relationship';

  @override
  String get roleParent => 'Parent';

  @override
  String get roleSibling => 'Sibling';

  @override
  String get roleFriend => 'Friend';

  @override
  String get rolePartner => 'Partner';

  @override
  String get roleCoworker => 'Coworker';

  @override
  String get roleMentor => 'Mentor';

  @override
  String get roleRival => 'Rival';

  @override
  String get roleChild => 'Child';

  @override
  String get eventLog => 'Event Log';

  @override
  String get noEventsRecorded => 'No events recorded yet';

  @override
  String get life => 'Life';

  @override
  String performancePercent(int value) {
    return '$value%';
  }

  @override
  String get notEnrolled => 'Not enrolled';

  @override
  String get noStudyActionsAvailable =>
      'No more study actions available this year.';

  @override
  String enrollmentYear(int current, int total) {
    return 'Year $current of $total';
  }

  @override
  String yearRepeated(int count) {
    return 'Year repeated ($count times)';
  }

  @override
  String get continueEducation => 'Continue Education?';

  @override
  String get chooseStudies => 'Choose Your Studies';

  @override
  String get decline => 'Decline';

  @override
  String get graduated => 'Graduated';

  @override
  String get kickedOut => 'Kicked Out';

  @override
  String educationGradeLabel(int grade) {
    return 'Final grade: $grade%';
  }

  @override
  String educationYearsLabel(int start, int end) {
    return 'Ages $start-$end';
  }

  @override
  String timeCostLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get quitJob => 'Quit Job';

  @override
  String get quitJobConfirmTitle => 'Quit your job?';

  @override
  String quitJobConfirmMessage(String jobName) {
    return 'Are you sure you want to quit $jobName?';
  }

  @override
  String get askPromotion => 'Ask for Promotion';

  @override
  String get unemployed => 'Unemployed';

  @override
  String get jobTypeFullTime => 'Full-time';

  @override
  String get jobTypePartTime => 'Part-time';

  @override
  String get jobTypeCasual => 'Casual';

  @override
  String jobLevel(int level) {
    return 'Level $level';
  }

  @override
  String jobSalary(String amount) {
    return '$amount/yr';
  }

  @override
  String jobNotEnoughTime(int days) {
    return 'Not enough time left this year. This job requires $days days.';
  }

  @override
  String get applyToJob => 'Apply';

  @override
  String workYearsLabel(int start, int end) {
    return 'Ages $start-$end';
  }

  @override
  String get workRecordQuit => 'Quit';

  @override
  String get workRecordFired => 'Fired';

  @override
  String get workRecordCasualCompleted => 'Completed';

  @override
  String get workRecordCurrent => 'Current';

  @override
  String get noCurrentJob => 'Not employed';

  @override
  String get currentJobs => 'Current Jobs';

  @override
  String get interviewInvite => 'Interview';

  @override
  String get applicationRejected => 'Rejected';

  @override
  String get hired => 'Hired!';

  @override
  String get notHired => 'Not Hired';

  @override
  String get promotionGranted => 'Promoted!';

  @override
  String get promotionDenied => 'Promotion Denied';

  @override
  String get ok => 'OK';

  @override
  String get eventResultDialogTitle => 'What happened';

  @override
  String get socialActionResultDialogTitle => 'What happened';

  @override
  String get actionsThisYear => 'Actions done this year';

  @override
  String logAgePrefix(int age) {
    return '[Age $age]';
  }

  @override
  String get lifeLog => 'Life Log';

  @override
  String get noLogsRecorded => 'No logs recorded yet';

  @override
  String get viewAllLogs => 'View all logs';

  @override
  String get filterEducation => 'Education';

  @override
  String get filterEvent => 'Event';

  @override
  String get filterLife => 'Life';

  @override
  String get filterHealth => 'Health';

  @override
  String get filterSocial => 'Social';

  @override
  String get socialLog => 'Social Log';

  @override
  String get socialActions => 'Social Actions';

  @override
  String get socialGenericActions => 'General Actions';

  @override
  String get npcActions => 'Actions';

  @override
  String get selectNpc => 'Choose person';

  @override
  String get noSocialActionsAvailable => 'No actions available';

  @override
  String get affection => 'Affection';

  @override
  String get trust => 'Trust';

  @override
  String get respect => 'Respect';

  @override
  String get attraction => 'Attraction';

  @override
  String get conflict => 'Conflict';

  @override
  String get usedActions => 'Performed Actions';

  @override
  String get roleAcquaintance => 'Acquaintance';

  @override
  String get roleBestFriend => 'Best Friend';

  @override
  String get roleClassmate => 'Classmate';

  @override
  String get roleBoss => 'Boss';

  @override
  String get roleWorkSpouse => 'Work Spouse';

  @override
  String get roleFiance => 'Fiancé';

  @override
  String get roleSpouse => 'Spouse';

  @override
  String get roleEx => 'Ex';

  @override
  String get roleGrandparent => 'Grandparent';

  @override
  String get roleUncle => 'Uncle/Aunt';

  @override
  String get roleCousin => 'Cousin';

  @override
  String get roleNephew => 'Nephew/Niece';

  @override
  String get roleGrandchild => 'Grandchild';
}
