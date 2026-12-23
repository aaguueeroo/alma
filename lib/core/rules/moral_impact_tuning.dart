/// Balance knobs for how much the player's actions and the events of a life
/// count towards the soul's subjects. Retune here; the weights live in the JSON
/// files of actions and events, and the pass thresholds in
/// `SubjectDefinitions`.
class MoralImpactTuning {
  MoralImpactTuning._();

  /// Multiplies every action's moral impact weight. Actions and event choices
  /// share one weight scale in JSON (0.5 small, 1 medium, 2 large), but a life
  /// holds far more actions than events, so each action counts for less.
  static const double actionImpactScale = 0.05;

  /// Multiplies the moral impact weight of every event outcome. Events are not
  /// capped: how many a life gets already limits them.
  static const double eventImpactScale = 0.15;

  /// The most that actions can add to (or take from) one subject in one year.
  /// Past it, repeating actions that year changes nothing, so a subject is
  /// earned by practising it over many years, not by grinding one action.
  static const double maxActionImpactPerAxisPerYear = 0.3;
}
