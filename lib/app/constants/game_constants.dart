const int kMaxSaveSlots = 5;
const int kDefaultMaxLives = 7;
const int kSubjectPassThreshold = 70;
const int kMaxSubjectScore = 100;
const int kStartingAge = 0;
const int kMaxAge = 100;

/// Nobody works before this age.
const int kMinWorkingAge = 16;

/// Key of [LifeState.lifeData] with the country the life happens in.
const String kLifeDataCountry = 'country';

const int kMinSkillValue = 0;
const int kMaxSkillValue = 100;
const int kDefaultSkillValue = 20;

const int kMinRelationshipValue = -100;
const int kMaxRelationshipValue = 100;
const int kDefaultRelationshipValue = 50;
const int kRelationshipDecayPerYear = 5;

const int kHabitFormationThreshold = 5;
const int kHabitMaxStrength = 10;

/// Chance that the game looks for an event after an action. It decides how many
/// events a life gets: retune it with the pacing test when the amount of event
/// content changes a lot.
const double kBaseEventChance = 0.035;

/// The actions of a busy year, the ones that can bring an event. When the player
/// does fewer, the turn of the year makes up for the chances of the missing ones,
/// so a life gets a similar number of events however much the player does.
const int kReferenceActionsPerYear = 18;
const int kMaxEventsPerYear = 3;

const int kMinHealthValue = 0;
const int kMaxHealthValue = 100;
const int kDefaultHealthValue = 80;

const int kMinSectionPerformance = 0;
const int kMaxSectionPerformance = 100;

const int kSocialActionsPerYear = 4;
const int kHealthGeneralActionsPerYear = 4;
const int kDefaultReputation = 0;
const int kMinReputation = -100;
const int kMaxReputation = 100;
const int kForgottenThreshold = -80;
const int kAutoImprovePerYear = 3;
const double kMeetNewNpcBaseChance = 0.4;
const int kMinRelationshipMetric = -100;
const int kMaxRelationshipMetric = 100;
const int kMaxConflict = 100;
