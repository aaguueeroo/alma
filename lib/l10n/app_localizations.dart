import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Alma'**
  String get appTitle;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New Game'**
  String get newGame;

  /// No description provided for @loadGame.
  ///
  /// In en, this message translates to:
  /// **'Load Game'**
  String get loadGame;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @continueSoul.
  ///
  /// In en, this message translates to:
  /// **'Continue Soul'**
  String get continueSoul;

  /// No description provided for @createNewSoul.
  ///
  /// In en, this message translates to:
  /// **'Create New Soul'**
  String get createNewSoul;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @soulWorld.
  ///
  /// In en, this message translates to:
  /// **'Soul World'**
  String get soulWorld;

  /// No description provided for @livesRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 life remaining} other{{count} lives remaining}}'**
  String livesRemaining(int count);

  /// No description provided for @soulSubjects.
  ///
  /// In en, this message translates to:
  /// **'Soul Subjects'**
  String get soulSubjects;

  /// No description provided for @chooseLife.
  ///
  /// In en, this message translates to:
  /// **'Choose a Life'**
  String get chooseLife;

  /// No description provided for @startLife.
  ///
  /// In en, this message translates to:
  /// **'Start Life'**
  String get startLife;

  /// No description provided for @nextYear.
  ///
  /// In en, this message translates to:
  /// **'Next Year'**
  String get nextYear;

  /// No description provided for @timeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Time Remaining: {time}'**
  String timeRemaining(String time);

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year {year}'**
  String year(int year);

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'Age {age}'**
  String age(int age);

  /// No description provided for @skills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get skills;

  /// No description provided for @traits.
  ///
  /// In en, this message translates to:
  /// **'Traits'**
  String get traits;

  /// No description provided for @habits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habits;

  /// No description provided for @relationships.
  ///
  /// In en, this message translates to:
  /// **'Relationships'**
  String get relationships;

  /// No description provided for @education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get education;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get health;

  /// No description provided for @social.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get social;

  /// No description provided for @intelligence.
  ///
  /// In en, this message translates to:
  /// **'Intelligence'**
  String get intelligence;

  /// No description provided for @creativity.
  ///
  /// In en, this message translates to:
  /// **'Creativity'**
  String get creativity;

  /// No description provided for @communication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get communication;

  /// No description provided for @emotionalStability.
  ///
  /// In en, this message translates to:
  /// **'Emotional Stability'**
  String get emotionalStability;

  /// No description provided for @fitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get fitness;

  /// No description provided for @compassion.
  ///
  /// In en, this message translates to:
  /// **'Compassion'**
  String get compassion;

  /// No description provided for @compassionDescription.
  ///
  /// In en, this message translates to:
  /// **'Empathy and kindness toward others.'**
  String get compassionDescription;

  /// No description provided for @discipline.
  ///
  /// In en, this message translates to:
  /// **'Discipline'**
  String get discipline;

  /// No description provided for @disciplineDescription.
  ///
  /// In en, this message translates to:
  /// **'Self-control and dedication to goals.'**
  String get disciplineDescription;

  /// No description provided for @courage.
  ///
  /// In en, this message translates to:
  /// **'Courage'**
  String get courage;

  /// No description provided for @courageDescription.
  ///
  /// In en, this message translates to:
  /// **'Bravery in facing challenges and fears.'**
  String get courageDescription;

  /// No description provided for @wisdom.
  ///
  /// In en, this message translates to:
  /// **'Wisdom'**
  String get wisdom;

  /// No description provided for @wisdomDescription.
  ///
  /// In en, this message translates to:
  /// **'Insight and sound judgment from experience.'**
  String get wisdomDescription;

  /// No description provided for @fun.
  ///
  /// In en, this message translates to:
  /// **'Fun'**
  String get fun;

  /// No description provided for @funDescription.
  ///
  /// In en, this message translates to:
  /// **'Joy, playfulness, and enjoyment of life.'**
  String get funDescription;

  /// No description provided for @humility.
  ///
  /// In en, this message translates to:
  /// **'Humility'**
  String get humility;

  /// No description provided for @humilityDescription.
  ///
  /// In en, this message translates to:
  /// **'Modesty and awareness of one\'s limitations.'**
  String get humilityDescription;

  /// No description provided for @nirvana.
  ///
  /// In en, this message translates to:
  /// **'Nirvana'**
  String get nirvana;

  /// No description provided for @nirvanaMessage.
  ///
  /// In en, this message translates to:
  /// **'Your soul has achieved enlightenment.'**
  String get nirvanaMessage;

  /// No description provided for @gameOver.
  ///
  /// In en, this message translates to:
  /// **'Game Over'**
  String get gameOver;

  /// No description provided for @gameOverMessage.
  ///
  /// In en, this message translates to:
  /// **'Your soul has exhausted all its lives.'**
  String get gameOverMessage;

  /// No description provided for @lifeSummary.
  ///
  /// In en, this message translates to:
  /// **'Life Summary'**
  String get lifeSummary;

  /// No description provided for @pastLivesSummary.
  ///
  /// In en, this message translates to:
  /// **'Past Lives Summary'**
  String get pastLivesSummary;

  /// No description provided for @noPastLivesYet.
  ///
  /// In en, this message translates to:
  /// **'No past lives yet. Complete a life to see its summary here.'**
  String get noPastLivesYet;

  /// No description provided for @viewPastLives.
  ///
  /// In en, this message translates to:
  /// **'View Past Lives'**
  String get viewPastLives;

  /// No description provided for @death.
  ///
  /// In en, this message translates to:
  /// **'Death'**
  String get death;

  /// No description provided for @deleteSoul.
  ///
  /// In en, this message translates to:
  /// **'Delete Soul'**
  String get deleteSoul;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this soul?'**
  String get confirmDelete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @emptySaveSlot.
  ///
  /// In en, this message translates to:
  /// **'Empty Slot'**
  String get emptySaveSlot;

  /// No description provided for @saveSlots.
  ///
  /// In en, this message translates to:
  /// **'Save Slots'**
  String get saveSlots;

  /// No description provided for @returnToMenu.
  ///
  /// In en, this message translates to:
  /// **'Return to Menu'**
  String get returnToMenu;

  /// No description provided for @noSoulsYet.
  ///
  /// In en, this message translates to:
  /// **'No souls yet. Create one to get started!'**
  String get noSoulsYet;

  /// No description provided for @noAchievementsYet.
  ///
  /// In en, this message translates to:
  /// **'No achievements yet. Complete lives to unlock them.'**
  String get noAchievementsYet;

  /// No description provided for @createSoulError.
  ///
  /// In en, this message translates to:
  /// **'Could not create soul. Please try again.'**
  String get createSoulError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @achievementsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load achievements. Please try again.'**
  String get achievementsLoadError;

  /// No description provided for @createSoul.
  ///
  /// In en, this message translates to:
  /// **'Create Soul'**
  String get createSoul;

  /// No description provided for @soulName.
  ///
  /// In en, this message translates to:
  /// **'Soul Name'**
  String get soulName;

  /// No description provided for @passed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get passed;

  /// No description provided for @notPassed.
  ///
  /// In en, this message translates to:
  /// **'Not Passed'**
  String get notPassed;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @performAction.
  ///
  /// In en, this message translates to:
  /// **'Perform'**
  String get performAction;

  /// No description provided for @continueLife.
  ///
  /// In en, this message translates to:
  /// **'Continue Life'**
  String get continueLife;

  /// No description provided for @currentLifeInfo.
  ///
  /// In en, this message translates to:
  /// **'{templateName} • Year {year}, Age {age}'**
  String currentLifeInfo(String templateName, int year, int age);

  /// No description provided for @tabWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get tabWork;

  /// No description provided for @tabEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get tabEducation;

  /// No description provided for @tabLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get tabLife;

  /// No description provided for @tabHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get tabHealth;

  /// No description provided for @tabRelations.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get tabRelations;

  /// No description provided for @store.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get store;

  /// No description provided for @storeMoney.
  ///
  /// In en, this message translates to:
  /// **'You have {amount}'**
  String storeMoney(String amount);

  /// No description provided for @storeMyThings.
  ///
  /// In en, this message translates to:
  /// **'My Things'**
  String get storeMyThings;

  /// No description provided for @storeShelfHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get storeShelfHome;

  /// No description provided for @storeShelfWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get storeShelfWork;

  /// No description provided for @storeShelfStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get storeShelfStudy;

  /// No description provided for @storeShelfHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get storeShelfHealth;

  /// No description provided for @storeShelfEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this shelf yet.'**
  String get storeShelfEmpty;

  /// No description provided for @storeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the store. Please try again.'**
  String get storeLoadError;

  /// No description provided for @storeClosedEvent.
  ///
  /// In en, this message translates to:
  /// **'Answer this year\'s event first. Then the store will open.'**
  String get storeClosedEvent;

  /// No description provided for @storeClosedDeath.
  ///
  /// In en, this message translates to:
  /// **'This life has ended, so the store is closed.'**
  String get storeClosedDeath;

  /// No description provided for @storeKindRentedHome.
  ///
  /// In en, this message translates to:
  /// **'Rented home'**
  String get storeKindRentedHome;

  /// No description provided for @storeKindOwnedHome.
  ///
  /// In en, this message translates to:
  /// **'Home to buy'**
  String get storeKindOwnedHome;

  /// No description provided for @storeKindObject.
  ///
  /// In en, this message translates to:
  /// **'Object'**
  String get storeKindObject;

  /// No description provided for @storeKindHomeObject.
  ///
  /// In en, this message translates to:
  /// **'Home object'**
  String get storeKindHomeObject;

  /// No description provided for @storeKindMembership.
  ///
  /// In en, this message translates to:
  /// **'Membership'**
  String get storeKindMembership;

  /// No description provided for @storePriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get storePriceLabel;

  /// No description provided for @storeRentLabel.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get storeRentLabel;

  /// No description provided for @storeUpkeepLabel.
  ///
  /// In en, this message translates to:
  /// **'Upkeep'**
  String get storeUpkeepLabel;

  /// No description provided for @storeYearlyCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Yearly cost'**
  String get storeYearlyCostLabel;

  /// No description provided for @storeAmountPerYear.
  ///
  /// In en, this message translates to:
  /// **'{amount} a year'**
  String storeAmountPerYear(String amount);

  /// No description provided for @storeLastsLabel.
  ///
  /// In en, this message translates to:
  /// **'Lasts'**
  String get storeLastsLabel;

  /// No description provided for @storeLastsYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String storeLastsYears(int count);

  /// No description provided for @storeSpacesLabel.
  ///
  /// In en, this message translates to:
  /// **'Spaces'**
  String get storeSpacesLabel;

  /// No description provided for @storeHomeSpaces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No spaces} =1{1 space} other{{count} spaces}}'**
  String storeHomeSpaces(int count);

  /// No description provided for @storeTakesSpaces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Takes 1 space} other{Takes {count} spaces}}'**
  String storeTakesSpaces(int count);

  /// No description provided for @storeSpacesHint.
  ///
  /// In en, this message translates to:
  /// **'Home objects, like a home office, each take up spaces.'**
  String get storeSpacesHint;

  /// No description provided for @storeEffectsLabel.
  ///
  /// In en, this message translates to:
  /// **'Each year'**
  String get storeEffectsLabel;

  /// No description provided for @storeEffectsHint.
  ///
  /// In en, this message translates to:
  /// **'Effects start at the end of this year. Work and study effects only count while you work or study.'**
  String get storeEffectsHint;

  /// No description provided for @storeDaysHint.
  ///
  /// In en, this message translates to:
  /// **'You get the extra days from next year.'**
  String get storeDaysHint;

  /// No description provided for @storeEffectWork.
  ///
  /// In en, this message translates to:
  /// **'Work performance {value}'**
  String storeEffectWork(String value);

  /// No description provided for @storeEffectStudy.
  ///
  /// In en, this message translates to:
  /// **'Study performance {value}'**
  String storeEffectStudy(String value);

  /// No description provided for @storeEffectFreeDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more free day} other{{count} more free days}}'**
  String storeEffectFreeDays(int count);

  /// No description provided for @storeEffectPhysical.
  ///
  /// In en, this message translates to:
  /// **'Physical health {value}'**
  String storeEffectPhysical(String value);

  /// No description provided for @storeEffectMental.
  ///
  /// In en, this message translates to:
  /// **'Mental health {value}'**
  String storeEffectMental(String value);

  /// No description provided for @storeEffectStress.
  ///
  /// In en, this message translates to:
  /// **'Stress {value}'**
  String storeEffectStress(String value);

  /// No description provided for @storeEffectSlowerDecline.
  ///
  /// In en, this message translates to:
  /// **'Health declines {percent}% slower'**
  String storeEffectSlowerDecline(int percent);

  /// No description provided for @storeEffectUntilAge.
  ///
  /// In en, this message translates to:
  /// **'{effect} until age {age}'**
  String storeEffectUntilAge(String effect, int age);

  /// No description provided for @storeEffectExpired.
  ///
  /// In en, this message translates to:
  /// **'No effect after age {age}'**
  String storeEffectExpired(int age);

  /// No description provided for @storeEffectNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Slower health decline doesn\'t add up with your {item}. Only the stronger one counts.'**
  String storeEffectNotAdded(String item);

  /// No description provided for @storeOwned.
  ///
  /// In en, this message translates to:
  /// **'Owned'**
  String get storeOwned;

  /// No description provided for @storeYourHome.
  ///
  /// In en, this message translates to:
  /// **'You live here'**
  String get storeYourHome;

  /// No description provided for @storeMembershipActive.
  ///
  /// In en, this message translates to:
  /// **'You\'re a member'**
  String get storeMembershipActive;

  /// No description provided for @storeUnlocksTeenager.
  ///
  /// In en, this message translates to:
  /// **'Unlocks as a teenager'**
  String get storeUnlocksTeenager;

  /// No description provided for @storeUnlocksAdult.
  ///
  /// In en, this message translates to:
  /// **'Unlocks as an adult'**
  String get storeUnlocksAdult;

  /// No description provided for @storeUnlocksSenior.
  ///
  /// In en, this message translates to:
  /// **'Unlocks as a senior'**
  String get storeUnlocksSenior;

  /// No description provided for @storeNeedsHomeKind.
  ///
  /// In en, this message translates to:
  /// **'Needs {homeKind}'**
  String storeNeedsHomeKind(String homeKind);

  /// No description provided for @storeNeedsHomeSpaces.
  ///
  /// In en, this message translates to:
  /// **'{needed, plural, =1{Needs a home with 1 free space} other{Needs a home with {needed} free spaces}}'**
  String storeNeedsHomeSpaces(int needed);

  /// No description provided for @storeNeedsMoreSpaces.
  ///
  /// In en, this message translates to:
  /// **'{needed, plural, =1{Needs 1 free space} other{Needs {needed} free spaces}}. Your home has {free}.'**
  String storeNeedsMoreSpaces(int needed, int free);

  /// No description provided for @storeNeedsMoney.
  ///
  /// In en, this message translates to:
  /// **'You need {amount} more'**
  String storeNeedsMoney(String amount);

  /// No description provided for @storeNeedsMoneyAfterSale.
  ///
  /// In en, this message translates to:
  /// **'You need {amount} more, even after selling your {oldHome}'**
  String storeNeedsMoneyAfterSale(String amount, String oldHome);

  /// No description provided for @storeNeedsMoneyFirstYear.
  ///
  /// In en, this message translates to:
  /// **'You need {amount} more to cover the first year'**
  String storeNeedsMoneyFirstYear(String amount);

  /// No description provided for @storeBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get storeBuy;

  /// No description provided for @storeRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get storeRent;

  /// No description provided for @storeSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get storeSignUp;

  /// No description provided for @storeMoveIn.
  ///
  /// In en, this message translates to:
  /// **'Move In'**
  String get storeMoveIn;

  /// No description provided for @storeMoveHome.
  ///
  /// In en, this message translates to:
  /// **'Move Home'**
  String get storeMoveHome;

  /// No description provided for @storeSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get storeSell;

  /// No description provided for @storeMoveOut.
  ///
  /// In en, this message translates to:
  /// **'Move Out'**
  String get storeMoveOut;

  /// No description provided for @storeCancelMembership.
  ///
  /// In en, this message translates to:
  /// **'Cancel Membership'**
  String get storeCancelMembership;

  /// No description provided for @storeKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get storeKeep;

  /// No description provided for @storeStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get storeStay;

  /// No description provided for @storeBuyTitle.
  ///
  /// In en, this message translates to:
  /// **'Buy {itemWithArticle}?'**
  String storeBuyTitle(String itemWithArticle);

  /// No description provided for @storeBuyMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ll pay {amount} now.'**
  String storeBuyMessage(String amount);

  /// No description provided for @storeSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign up for {itemWithArticle}?'**
  String storeSignUpTitle(String itemWithArticle);

  /// No description provided for @storeYearlyCostNotice.
  ///
  /// In en, this message translates to:
  /// **'It costs {amount} at the end of each year.'**
  String storeYearlyCostNotice(String amount);

  /// No description provided for @storeUnpaidSoldNotice.
  ///
  /// In en, this message translates to:
  /// **'If you can\'t pay, it will be sold.'**
  String get storeUnpaidSoldNotice;

  /// No description provided for @storeUnpaidCancelledNotice.
  ///
  /// In en, this message translates to:
  /// **'If you can\'t pay, it will be cancelled.'**
  String get storeUnpaidCancelledNotice;

  /// No description provided for @storeMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move into {itemWithArticle}?'**
  String storeMoveTitle(String itemWithArticle);

  /// No description provided for @storeRentNotice.
  ///
  /// In en, this message translates to:
  /// **'The rent is {amount}, paid at the end of each year. If you can\'t pay, you\'ll have to leave.'**
  String storeRentNotice(String amount);

  /// No description provided for @storeMoveOldHomeSold.
  ///
  /// In en, this message translates to:
  /// **'Your {oldHome} will be sold for {amount}.'**
  String storeMoveOldHomeSold(String oldHome, String amount);

  /// No description provided for @storeMoveOldHomeLeft.
  ///
  /// In en, this message translates to:
  /// **'You\'ll leave your {oldHome}.'**
  String storeMoveOldHomeLeft(String oldHome);

  /// No description provided for @storeMoveSoldHeader.
  ///
  /// In en, this message translates to:
  /// **'These don\'t fit in the new home and will be sold:'**
  String get storeMoveSoldHeader;

  /// No description provided for @storeSoldRow.
  ///
  /// In en, this message translates to:
  /// **'{itemName}: {amount}'**
  String storeSoldRow(String itemName, String amount);

  /// No description provided for @storeMoveKept.
  ///
  /// In en, this message translates to:
  /// **'These move with you: {items}.'**
  String storeMoveKept(String items);

  /// No description provided for @storeMoneyAfter.
  ///
  /// In en, this message translates to:
  /// **'You\'ll have {amount} left.'**
  String storeMoneyAfter(String amount);

  /// No description provided for @storeSellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell your {item}?'**
  String storeSellTitle(String item);

  /// No description provided for @storeSellMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get {amount}. You paid {price}.'**
  String storeSellMessage(String amount, String price);

  /// No description provided for @storeSellHomeMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get {amount}, after a {percent}% selling cost. You paid {price}.'**
  String storeSellHomeMessage(String amount, int percent, String price);

  /// No description provided for @storeMoveOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Move out of your {item}?'**
  String storeMoveOutTitle(String item);

  /// No description provided for @storeMoveOutMessage.
  ///
  /// In en, this message translates to:
  /// **'Moving out costs nothing.'**
  String get storeMoveOutMessage;

  /// No description provided for @storeBackToFamilyHome.
  ///
  /// In en, this message translates to:
  /// **'You\'ll go back to the family home.'**
  String get storeBackToFamilyHome;

  /// No description provided for @storeLeaveSoldHeader.
  ///
  /// In en, this message translates to:
  /// **'The family home has no space for these, so they will be sold:'**
  String get storeLeaveSoldHeader;

  /// No description provided for @storeLeaveTotal.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get {amount} in total.'**
  String storeLeaveTotal(String amount);

  /// No description provided for @storeCancelMembershipTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel your {item}?'**
  String storeCancelMembershipTitle(String item);

  /// No description provided for @storeCancelMembershipMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancelling costs nothing. You\'ll stop getting its effects.'**
  String get storeCancelMembershipMessage;

  /// No description provided for @storeMyHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get storeMyHome;

  /// No description provided for @storeFamilyHome.
  ///
  /// In en, this message translates to:
  /// **'Family home'**
  String get storeFamilyHome;

  /// No description provided for @storeFamilyHomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Free to live in, with no spaces for home objects.'**
  String get storeFamilyHomeDescription;

  /// No description provided for @storeSpacesUsed.
  ///
  /// In en, this message translates to:
  /// **'{used} of {total} spaces used, {free} free'**
  String storeSpacesUsed(int used, int total, int free);

  /// No description provided for @storeNoSpaces.
  ///
  /// In en, this message translates to:
  /// **'No spaces for home objects'**
  String get storeNoSpaces;

  /// No description provided for @storeMyObjects.
  ///
  /// In en, this message translates to:
  /// **'Objects'**
  String get storeMyObjects;

  /// No description provided for @storeMyMemberships.
  ///
  /// In en, this message translates to:
  /// **'Memberships'**
  String get storeMyMemberships;

  /// No description provided for @storeYearsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year left} other{{count} years left}}'**
  String storeYearsLeft(int count);

  /// No description provided for @storeSellsFor.
  ///
  /// In en, this message translates to:
  /// **'Sells for {amount}'**
  String storeSellsFor(String amount);

  /// No description provided for @storeTotalYearlyCost.
  ///
  /// In en, this message translates to:
  /// **'Total yearly cost: {amount}'**
  String storeTotalYearlyCost(String amount);

  /// No description provided for @storeNoYearlyCosts.
  ///
  /// In en, this message translates to:
  /// **'No yearly costs'**
  String get storeNoYearlyCosts;

  /// No description provided for @storeMyThingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'You don\'t own any objects yet. What you buy in the store will appear here.'**
  String get storeMyThingsEmpty;

  /// No description provided for @storeGoToStore.
  ///
  /// In en, this message translates to:
  /// **'Go to Store'**
  String get storeGoToStore;

  /// No description provided for @storeItemLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get storeItemLocked;

  /// No description provided for @storeItemSemantics.
  ///
  /// In en, this message translates to:
  /// **'{itemName}, {cost}, {status}'**
  String storeItemSemantics(String itemName, String cost, String status);

  /// No description provided for @storeSellSemantics.
  ///
  /// In en, this message translates to:
  /// **'Sell your {item}'**
  String storeSellSemantics(String item);

  /// No description provided for @storeCancelSemantics.
  ///
  /// In en, this message translates to:
  /// **'Cancel your {item}'**
  String storeCancelSemantics(String item);

  /// No description provided for @storeMoveOutSemantics.
  ///
  /// In en, this message translates to:
  /// **'Move out of your {item}'**
  String storeMoveOutSemantics(String item);

  /// No description provided for @storeLogFilter.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get storeLogFilter;

  /// No description provided for @storeListPair.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String storeListPair(String first, String last);

  /// No description provided for @storeListMore.
  ///
  /// In en, this message translates to:
  /// **'{first}, {next}'**
  String storeListMore(String first, String next);

  /// No description provided for @exitLife.
  ///
  /// In en, this message translates to:
  /// **'Exit Life'**
  String get exitLife;

  /// No description provided for @exitLifeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this life?'**
  String get exitLifeConfirmTitle;

  /// No description provided for @exitLifeConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'You will return to the soul world. Your progress is saved.'**
  String get exitLifeConfirmMessage;

  /// No description provided for @notImplementedYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet implemented'**
  String get notImplementedYet;

  /// No description provided for @nextYearSkipRemaining.
  ///
  /// In en, this message translates to:
  /// **'Next Year'**
  String get nextYearSkipRemaining;

  /// No description provided for @jobTitle.
  ///
  /// In en, this message translates to:
  /// **'Job'**
  String get jobTitle;

  /// No description provided for @salary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get salary;

  /// No description provided for @salaryAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount}/yr'**
  String salaryAmount(String amount);

  /// No description provided for @getJob.
  ///
  /// In en, this message translates to:
  /// **'Get Job'**
  String get getJob;

  /// No description provided for @jobActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get jobActions;

  /// No description provided for @noWorkHistory.
  ///
  /// In en, this message translates to:
  /// **'No work history yet'**
  String get noWorkHistory;

  /// No description provided for @noWorkEvents.
  ///
  /// In en, this message translates to:
  /// **'No work events yet'**
  String get noWorkEvents;

  /// No description provided for @effort.
  ///
  /// In en, this message translates to:
  /// **'Effort'**
  String get effort;

  /// No description provided for @cv.
  ///
  /// In en, this message translates to:
  /// **'CV'**
  String get cv;

  /// No description provided for @availableJobs.
  ///
  /// In en, this message translates to:
  /// **'Available Jobs'**
  String get availableJobs;

  /// No description provided for @noJobsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No jobs available yet'**
  String get noJobsAvailable;

  /// No description provided for @studyTitle.
  ///
  /// In en, this message translates to:
  /// **'Studies'**
  String get studyTitle;

  /// No description provided for @grade.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get grade;

  /// No description provided for @enroll.
  ///
  /// In en, this message translates to:
  /// **'Enroll'**
  String get enroll;

  /// No description provided for @dropOut.
  ///
  /// In en, this message translates to:
  /// **'Drop out'**
  String get dropOut;

  /// No description provided for @enrollDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Enroll in a program'**
  String get enrollDialogTitle;

  /// No description provided for @enrollDialogDescription.
  ///
  /// In en, this message translates to:
  /// **'Select a program you wish to enroll in.'**
  String get enrollDialogDescription;

  /// No description provided for @noProgramsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No programs available to enroll in.'**
  String get noProgramsAvailable;

  /// No description provided for @educationLevelPreschool.
  ///
  /// In en, this message translates to:
  /// **'Preschool'**
  String get educationLevelPreschool;

  /// No description provided for @educationLevelMiddleSchool.
  ///
  /// In en, this message translates to:
  /// **'Middle School'**
  String get educationLevelMiddleSchool;

  /// No description provided for @educationLevelHighSchool.
  ///
  /// In en, this message translates to:
  /// **'High School'**
  String get educationLevelHighSchool;

  /// No description provided for @educationLevelUniversity.
  ///
  /// In en, this message translates to:
  /// **'University'**
  String get educationLevelUniversity;

  /// No description provided for @educationLevelMaster.
  ///
  /// In en, this message translates to:
  /// **'Master'**
  String get educationLevelMaster;

  /// No description provided for @educationLevelDoctorate.
  ///
  /// In en, this message translates to:
  /// **'Doctorate'**
  String get educationLevelDoctorate;

  /// No description provided for @studyActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get studyActions;

  /// No description provided for @noStudyHistory.
  ///
  /// In en, this message translates to:
  /// **'No degrees obtained yet'**
  String get noStudyHistory;

  /// No description provided for @noEducationEvents.
  ///
  /// In en, this message translates to:
  /// **'No education events yet'**
  String get noEducationEvents;

  /// No description provided for @degrees.
  ///
  /// In en, this message translates to:
  /// **'Degrees'**
  String get degrees;

  /// No description provided for @availableDegrees.
  ///
  /// In en, this message translates to:
  /// **'Available Degrees'**
  String get availableDegrees;

  /// No description provided for @noDegreesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No degrees available yet'**
  String get noDegreesAvailable;

  /// No description provided for @healthStatus.
  ///
  /// In en, this message translates to:
  /// **'Health: {value}'**
  String healthStatus(int value);

  /// No description provided for @healthActions.
  ///
  /// In en, this message translates to:
  /// **'Health Actions'**
  String get healthActions;

  /// No description provided for @physicalHealth.
  ///
  /// In en, this message translates to:
  /// **'Physical Health'**
  String get physicalHealth;

  /// No description provided for @mentalHealth.
  ///
  /// In en, this message translates to:
  /// **'Mental Health'**
  String get mentalHealth;

  /// No description provided for @diagnosedConditions.
  ///
  /// In en, this message translates to:
  /// **'Diagnosed Conditions'**
  String get diagnosedConditions;

  /// No description provided for @symptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get symptoms;

  /// No description provided for @youFeelSymptoms.
  ///
  /// In en, this message translates to:
  /// **'You feel: {symptoms}'**
  String youFeelSymptoms(String symptoms);

  /// No description provided for @hospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get hospital;

  /// No description provided for @noHealthActionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No health actions available this year.'**
  String get noHealthActionsAvailable;

  /// No description provided for @healthBlocksWork.
  ///
  /// In en, this message translates to:
  /// **'Your health condition prevents you from working this year.'**
  String get healthBlocksWork;

  /// No description provided for @healthBlocksStudy.
  ///
  /// In en, this message translates to:
  /// **'Your health condition prevents you from studying this year.'**
  String get healthBlocksStudy;

  /// No description provided for @healthBlocksWorkAndStudy.
  ///
  /// In en, this message translates to:
  /// **'Your health condition prevents you from working and studying this year.'**
  String get healthBlocksWorkAndStudy;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get filterFamily;

  /// No description provided for @filterFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get filterFriends;

  /// No description provided for @filterLove.
  ///
  /// In en, this message translates to:
  /// **'Love'**
  String get filterLove;

  /// No description provided for @filterWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get filterWork;

  /// No description provided for @noRelationships.
  ///
  /// In en, this message translates to:
  /// **'No relationships yet'**
  String get noRelationships;

  /// No description provided for @noOneInCategory.
  ///
  /// In en, this message translates to:
  /// **'No one in this category'**
  String get noOneInCategory;

  /// No description provided for @noInteractionsRecorded.
  ///
  /// In en, this message translates to:
  /// **'No interactions recorded yet'**
  String get noInteractionsRecorded;

  /// No description provided for @relationshipProgress.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get relationshipProgress;

  /// No description provided for @roleParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get roleParent;

  /// No description provided for @roleSibling.
  ///
  /// In en, this message translates to:
  /// **'Sibling'**
  String get roleSibling;

  /// No description provided for @roleFriend.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get roleFriend;

  /// No description provided for @rolePartner.
  ///
  /// In en, this message translates to:
  /// **'Partner'**
  String get rolePartner;

  /// No description provided for @roleCoworker.
  ///
  /// In en, this message translates to:
  /// **'Coworker'**
  String get roleCoworker;

  /// No description provided for @roleMentor.
  ///
  /// In en, this message translates to:
  /// **'Mentor'**
  String get roleMentor;

  /// No description provided for @roleRival.
  ///
  /// In en, this message translates to:
  /// **'Rival'**
  String get roleRival;

  /// No description provided for @roleChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get roleChild;

  /// No description provided for @eventLog.
  ///
  /// In en, this message translates to:
  /// **'Event Log'**
  String get eventLog;

  /// No description provided for @noEventsRecorded.
  ///
  /// In en, this message translates to:
  /// **'No events recorded yet'**
  String get noEventsRecorded;

  /// No description provided for @life.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get life;

  /// No description provided for @performancePercent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String performancePercent(int value);

  /// No description provided for @notEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Not enrolled'**
  String get notEnrolled;

  /// No description provided for @noStudyActionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No more study actions available this year.'**
  String get noStudyActionsAvailable;

  /// No description provided for @enrollmentYear.
  ///
  /// In en, this message translates to:
  /// **'Year {current} of {total}'**
  String enrollmentYear(int current, int total);

  /// No description provided for @yearRepeated.
  ///
  /// In en, this message translates to:
  /// **'Year repeated ({count} times)'**
  String yearRepeated(int count);

  /// No description provided for @continueEducation.
  ///
  /// In en, this message translates to:
  /// **'Continue Education?'**
  String get continueEducation;

  /// No description provided for @chooseStudies.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Studies'**
  String get chooseStudies;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @graduated.
  ///
  /// In en, this message translates to:
  /// **'Graduated'**
  String get graduated;

  /// No description provided for @kickedOut.
  ///
  /// In en, this message translates to:
  /// **'Kicked Out'**
  String get kickedOut;

  /// No description provided for @educationGradeLabel.
  ///
  /// In en, this message translates to:
  /// **'Final grade: {grade}%'**
  String educationGradeLabel(int grade);

  /// No description provided for @educationYearsLabel.
  ///
  /// In en, this message translates to:
  /// **'Ages {start}-{end}'**
  String educationYearsLabel(int start, int end);

  /// No description provided for @timeCostLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String timeCostLabel(int count);

  /// No description provided for @quitJob.
  ///
  /// In en, this message translates to:
  /// **'Quit Job'**
  String get quitJob;

  /// No description provided for @quitJobConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Quit your job?'**
  String get quitJobConfirmTitle;

  /// No description provided for @quitJobConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to quit {jobName}?'**
  String quitJobConfirmMessage(String jobName);

  /// No description provided for @askPromotion.
  ///
  /// In en, this message translates to:
  /// **'Ask for Promotion'**
  String get askPromotion;

  /// No description provided for @unemployed.
  ///
  /// In en, this message translates to:
  /// **'Unemployed'**
  String get unemployed;

  /// No description provided for @jobTypeFullTime.
  ///
  /// In en, this message translates to:
  /// **'Full-time'**
  String get jobTypeFullTime;

  /// No description provided for @jobTypePartTime.
  ///
  /// In en, this message translates to:
  /// **'Part-time'**
  String get jobTypePartTime;

  /// No description provided for @jobTypeCasual.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get jobTypeCasual;

  /// No description provided for @jobLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String jobLevel(int level);

  /// No description provided for @jobSalary.
  ///
  /// In en, this message translates to:
  /// **'{amount}/yr'**
  String jobSalary(String amount);

  /// No description provided for @jobNotEnoughTime.
  ///
  /// In en, this message translates to:
  /// **'Not enough time left this year. This job requires {days} days.'**
  String jobNotEnoughTime(int days);

  /// No description provided for @applyToJob.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyToJob;

  /// No description provided for @workYearsLabel.
  ///
  /// In en, this message translates to:
  /// **'Ages {start}-{end}'**
  String workYearsLabel(int start, int end);

  /// No description provided for @workRecordQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get workRecordQuit;

  /// No description provided for @workRecordFired.
  ///
  /// In en, this message translates to:
  /// **'Fired'**
  String get workRecordFired;

  /// No description provided for @workRecordCasualCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get workRecordCasualCompleted;

  /// No description provided for @workRecordCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get workRecordCurrent;

  /// No description provided for @noCurrentJob.
  ///
  /// In en, this message translates to:
  /// **'Not employed'**
  String get noCurrentJob;

  /// No description provided for @currentJobs.
  ///
  /// In en, this message translates to:
  /// **'Current Jobs'**
  String get currentJobs;

  /// No description provided for @interviewInvite.
  ///
  /// In en, this message translates to:
  /// **'Interview'**
  String get interviewInvite;

  /// No description provided for @applicationRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get applicationRejected;

  /// No description provided for @hired.
  ///
  /// In en, this message translates to:
  /// **'Hired!'**
  String get hired;

  /// No description provided for @notHired.
  ///
  /// In en, this message translates to:
  /// **'Not Hired'**
  String get notHired;

  /// No description provided for @promotionGranted.
  ///
  /// In en, this message translates to:
  /// **'Promoted!'**
  String get promotionGranted;

  /// No description provided for @promotionDenied.
  ///
  /// In en, this message translates to:
  /// **'Promotion Denied'**
  String get promotionDenied;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @eventResultDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get eventResultDialogTitle;

  /// No description provided for @socialActionResultDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'What happened'**
  String get socialActionResultDialogTitle;

  /// No description provided for @actionsThisYear.
  ///
  /// In en, this message translates to:
  /// **'Actions done this year'**
  String get actionsThisYear;

  /// No description provided for @logAgePrefix.
  ///
  /// In en, this message translates to:
  /// **'[Age {age}]'**
  String logAgePrefix(int age);

  /// No description provided for @lifeLog.
  ///
  /// In en, this message translates to:
  /// **'Life Log'**
  String get lifeLog;

  /// No description provided for @noLogsRecorded.
  ///
  /// In en, this message translates to:
  /// **'No logs recorded yet'**
  String get noLogsRecorded;

  /// No description provided for @viewAllLogs.
  ///
  /// In en, this message translates to:
  /// **'View all logs'**
  String get viewAllLogs;

  /// No description provided for @filterEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get filterEducation;

  /// No description provided for @filterEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get filterEvent;

  /// No description provided for @filterLife.
  ///
  /// In en, this message translates to:
  /// **'Life'**
  String get filterLife;

  /// No description provided for @filterHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get filterHealth;

  /// No description provided for @filterSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get filterSocial;

  /// No description provided for @socialLog.
  ///
  /// In en, this message translates to:
  /// **'Social Log'**
  String get socialLog;

  /// No description provided for @socialActions.
  ///
  /// In en, this message translates to:
  /// **'Social Actions'**
  String get socialActions;

  /// No description provided for @socialGenericActions.
  ///
  /// In en, this message translates to:
  /// **'General Actions'**
  String get socialGenericActions;

  /// No description provided for @npcActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get npcActions;

  /// No description provided for @selectNpc.
  ///
  /// In en, this message translates to:
  /// **'Choose person'**
  String get selectNpc;

  /// No description provided for @noSocialActionsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No actions available'**
  String get noSocialActionsAvailable;

  /// No description provided for @affection.
  ///
  /// In en, this message translates to:
  /// **'Affection'**
  String get affection;

  /// No description provided for @trust.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get trust;

  /// No description provided for @respect.
  ///
  /// In en, this message translates to:
  /// **'Respect'**
  String get respect;

  /// No description provided for @attraction.
  ///
  /// In en, this message translates to:
  /// **'Attraction'**
  String get attraction;

  /// No description provided for @conflict.
  ///
  /// In en, this message translates to:
  /// **'Conflict'**
  String get conflict;

  /// No description provided for @usedActions.
  ///
  /// In en, this message translates to:
  /// **'Performed Actions'**
  String get usedActions;

  /// No description provided for @roleAcquaintance.
  ///
  /// In en, this message translates to:
  /// **'Acquaintance'**
  String get roleAcquaintance;

  /// No description provided for @roleBestFriend.
  ///
  /// In en, this message translates to:
  /// **'Best Friend'**
  String get roleBestFriend;

  /// No description provided for @roleClassmate.
  ///
  /// In en, this message translates to:
  /// **'Classmate'**
  String get roleClassmate;

  /// No description provided for @roleBoss.
  ///
  /// In en, this message translates to:
  /// **'Boss'**
  String get roleBoss;

  /// No description provided for @roleWorkSpouse.
  ///
  /// In en, this message translates to:
  /// **'Work Spouse'**
  String get roleWorkSpouse;

  /// No description provided for @roleFiance.
  ///
  /// In en, this message translates to:
  /// **'Fiancé'**
  String get roleFiance;

  /// No description provided for @roleSpouse.
  ///
  /// In en, this message translates to:
  /// **'Spouse'**
  String get roleSpouse;

  /// No description provided for @roleEx.
  ///
  /// In en, this message translates to:
  /// **'Ex'**
  String get roleEx;

  /// No description provided for @roleGrandparent.
  ///
  /// In en, this message translates to:
  /// **'Grandparent'**
  String get roleGrandparent;

  /// No description provided for @roleUncle.
  ///
  /// In en, this message translates to:
  /// **'Uncle/Aunt'**
  String get roleUncle;

  /// No description provided for @roleCousin.
  ///
  /// In en, this message translates to:
  /// **'Cousin'**
  String get roleCousin;

  /// No description provided for @roleNephew.
  ///
  /// In en, this message translates to:
  /// **'Nephew/Niece'**
  String get roleNephew;

  /// No description provided for @roleGrandchild.
  ///
  /// In en, this message translates to:
  /// **'Grandchild'**
  String get roleGrandchild;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
