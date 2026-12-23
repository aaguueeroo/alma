/// Finds the pronoun placeholders that would read wrong for some people.
class EventGrammar {
  EventGrammar._();

  /// Words between a pronoun and its verb that change nothing.
  static const Set<String> _adverbs = {
    'again', 'all', 'almost', 'already', 'also', 'always', 'both', 'each', //
    'even', 'ever', 'first', 'just', 'later', 'longer', 'never', 'no', 'not',
    'now', 'often', 'once', 'perhaps', 'seldom', 'somehow', 'sometimes', 'soon',
    'still', 'then', 'today', 'too', 'twice',
  };

  static bool _isAdverb(String word) =>
      _adverbs.contains(word) || word.endsWith('ly');

  /// Words in -s that are not verbs.
  static const Set<String> _notVerbs = {
    'afterwards', 'as', 'besides', 'less', 'nowadays', 'perhaps', 'this', //
    'towards', 'us', 'yes',
  };

  static final RegExp _afterSubject = RegExp(
    r"\{\w+?_subject\}(['’]s\b|(?:\s+[\w'’]+)*)",
  );

  /// "Is they right?", "What's they doing?"
  static final RegExp _beforeSubject = RegExp(
    r"(?:\b(?:is|was|has|does)(?:n['’]t)?|\w['’]s)\s+\{\w+?_subject\}",
    caseSensitive: false,
  );

  static final RegExp _afterQuestion = RegExp(
    r'''(?:[!?…]|\.\.)["”'’]\s+\{\w+?_(?:role|subject|object|possessive)\}''',
  );

  static List<String> findProblems(String text) => [
    ..._changesWithThey(text),
    ..._capitalUnknown(text),
    ..._quotedRoles(text),
  ];

  /// "They needs": the pronoun can be "they", which takes another verb form.
  static Iterable<String> _changesWithThey(String text) sync* {
    for (final RegExpMatch match in _beforeSubject.allMatches(text)) {
      yield '"${match.group(0)}" breaks when it is "they"';
    }
    for (final RegExpMatch match in _afterSubject.allMatches(text)) {
      final String rest = match.group(1)!.trim().replaceAll('’', "'");
      final String verb = rest.startsWith("'")
          ? rest
          : rest
                    .split(RegExp(r'\s+'))
                    .where((String word) => !_isAdverb(word))
                    .firstOrNull ??
                '';
      final bool isSingular =
          const {"'s", 'is', 'was', 'has', 'does'}.contains(verb) ||
          const {"isn't", "wasn't", "hasn't", "doesn't"}.contains(verb) ||
          (RegExp(r'^[a-z]{2,}s$').hasMatch(verb) &&
              !verb.endsWith('ss') &&
              !_notVerbs.contains(verb));
      if (isSingular) yield '"${match.group(0)}" breaks when it is "they"';
    }
  }

  /// After a quote that ends in ?, ! or … the game writes a capital, which is
  /// wrong when what comes is who says it.
  static Iterable<String> _capitalUnknown(String text) => _afterQuestion
      .allMatches(text)
      .map((RegExpMatch m) => 'use the name after the quote in "${m.group(0)}"');

  static final RegExp _quotedRole = RegExp(
    r'''(?:^|(\S)(\s+))["“'‘]\{\w+?_role\}''',
  );

  /// The game may write a capital after an opening quote, which is wrong in the
  /// middle of a sentence.
  static Iterable<String> _quotedRoles(String text) sync* {
    for (final RegExpMatch match in _quotedRole.allMatches(text)) {
      final String? before = match.group(1);
      final bool startsSentence =
          before == null ||
          ',:.!?…'.contains(before) ||
          match.group(2)!.contains('\n');
      if (!startsSentence) yield 'role word quoted in "${match.group(0)}"';
    }
  }
}
