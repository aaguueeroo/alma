/// Balance knobs for how much the player's actions count towards the soul's
/// subjects. Retune here; the per-action weights live in the action JSON files
/// and the pass thresholds in `SubjectDefinitions`.
class MoralImpactTuning {
  MoralImpactTuning._();

  /// Multiplies every action's moral impact weight. Actions and event choices
  /// share one weight scale in JSON (0.5 small, 1 medium, 2 large), but a life
  /// holds far more actions than events, so each action counts for less.
  static const double actionImpactScale = 0.05;

  /// The most that actions can add to (or take from) one subject in one year.
  /// Past it, repeating actions that year changes nothing, so a subject is
  /// earned by practising it over many years, not by grinding one action.
  static const double maxActionImpactPerAxisPerYear = 0.3;
}
