import 'dart:convert';

import 'package:alma/core/models/social/relationship_type.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/asset_files.dart';
import '../helpers/event_content_validator.dart';

Set<String> _idsIn(List<String> paths) => paths
    .expand(readJsonList)
    .map((Map<String, dynamic> e) => e['id'] as String)
    .toSet();

/// Sentences that read wrong for someone who is "they".
const List<String> _wrongWithThey = [
  '{friend_subject} needs you.',
  '{friend_subject} was gone.',
  '{friend_subject} doesn’t answer.',
  "{friend_subject}'s late.",
  'And {friend_subject} always calls.',
  '{friend_subject} really needs you.',
  '{friend_subject} suddenly stops.',
  '{friend_subject} quietly says no.',
  '{friend_subject} almost cries.',
  '{friend_subject} soon finds out.',
  '{friend_subject} suddenly is here.',
  'Is {friend_subject} right?',
  'What does {friend_subject} want?',
  'Why isn’t {friend_subject} here?',
  'Has {friend_subject} gone?',
  "What's {friend_subject} doing?",
  'Where’s {friend_subject} going?',
  '{friend_subject} no longer sleeps.',
  '{friend_subject} later says no.',
  '{friend_subject} seldom calls.',
  '{friend_subject} somehow knows.',
  '{friend_subject} first looks at you.',
  '{friend_subject} twice asks.',
];

EventContentValidator _buildValidator() {
  return EventContentValidator(
    jobIds: _idsIn(['assets/data/work/jobs.json']),
    programIds: _idsIn(['assets/data/education/programs.json']),
    actionIds: _idsIn([
      'assets/data/education/education_actions.json',
      'assets/data/work/work_actions.json',
      'assets/data/social/social_actions.json',
    ]),
    relationshipCategories: readModels(
      'assets/data/social/relationship_types.json',
      RelationshipCategory.fromJson,
    ),
  );
}

void main() {
  test('the event files have no problems', () {
    final List<String> problems = _buildValidator().findProblems([
      ...lifeEventFiles(contentUnderTest).expand(readJsonList),
      ...readJsonList(healthEventsFile(contentUnderTest)),
    ]);
    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('the events that ship follow the rules of the game', () {
    final List<String> problems = _buildValidator().findShippedProblems([
      ...lifeEventFiles(contentUnderTest).expand(readJsonList),
      ...readJsonList(healthEventsFile(contentUnderTest)),
    ]);
    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('every broken rule of the game is found', () {
    const Map<String, dynamic> moving = {
      'moralImpactTemplates': [
        {'axis': 'fun', 'weight': 1.0},
      ],
    };
    Map<String, dynamic> event(
      String id, {
      int choices = 2,
      Map<String, dynamic> cast = const {},
      Map<String, dynamic> consequences = moving,
      String? follows,
    }) => {
      'id': id,
      'title': 'Title',
      'description': 'Scene.',
      'cast': cast,
      'triggerConditions': {'requiredUnlockEventId': follows},
      'choices': [
        for (int i = 0; i < choices; i++)
          {
            'description': 'Choice $i.',
            'outcomes': [
              {'consequences': i == 0 ? moving : consequences},
            ],
          },
      ],
    };
    Map<String, dynamic> elder(String type, [int? maxAge]) => {
      'x': {
        'relationshipTypeIds': [type],
        'maxAge': maxAge,
      },
    };
    const Map<String, dynamic> dying = {
      ...moving,
      'castDeaths': ['x'],
    };
    final Map<String, dynamic> deathbed = event('deathbed',
        cast: elder('mother'), consequences: dying);
    ((deathbed['choices'] as List).first as Map)['outcomes'] = [
      {'consequences': dying},
    ];
    Map<String, dynamic> withLuck(String id, List<Map<String, double>> luck) {
      final Map<String, dynamic> result = event(id);
      ((result['choices'] as List).last as Map)['outcomes'] = [
        for (final Map<String, double> impacts in luck)
          {
            'consequences': {
              'moralImpactTemplates': [
                for (final MapEntry(key: axis, value: weight)
                    in impacts.entries)
                  {'axis': axis, 'weight': weight},
              ],
            },
          },
      ];
      return result;
    }

    final List<String> problems = _buildValidator().findShippedProblems([
      withLuck('fun_by_luck', [
        {'courage': 1, 'wisdom': 1, 'fun': 2},
        {'wisdom': 1, 'courage': 1, 'fun': -1},
        {'courage': 1, 'wisdom': 1},
      ]),
      withLuck('subject_by_luck', [
        {'courage': 1, 'wisdom': 1},
        {'courage': 1, 'humility': 1},
      ]),
      withLuck('size_by_luck', [
        {'courage': 1},
        {'courage': 2},
      ]),
      event('fine', choices: 3, cast: elder('mother', 90)),
      event('friend', cast: elder('friend')),
      deathbed,
      event('one_choice', choices: 1),
      event('four_choices', choices: 4),
      event('no_subject', consequences: const {}),
      for (final String type in ['mother', 'father', 'grandparent', 'uncle_aunt'])
        event('old_$type', cast: elder(type, 91)),
      event('may_die', cast: elder('mother'), consequences: dying),
      event('visit', cast: elder('father', 80), consequences: {
        ...moving,
        'unlockEventId': 'second_visit',
      }),
      event('second_visit', cast: {'x': <String, dynamic>{}}, follows: 'second_visit'),
      {
        ...event('old_format'),
        'choices': [
          for (final String choice in ['A.', 'B.'])
            {'description': choice, 'consequences': moving},
        ],
      },
    ]);
    expect(problems.map((String p) => p.split(':').first).toSet(), {
      'one_choice',
      'four_choices',
      'no_subject',
      'subject_by_luck',
      'size_by_luck',
      'old_mother',
      'old_father',
      'old_grandparent',
      'old_uncle_aunt',
      'may_die',
      'second_visit',
      'old_format',
    });
  });

  test('every kind of mistake is found', () {
    Map<String, dynamic> event(
      String id, {
      String description = 'Scene.',
      Map<String, dynamic> cast = const {},
      Map<String, dynamic> conditions = const {},
      Map<String, dynamic> consequences = const {},
      Map<String, dynamic> outcome = const {},
    }) => {
      'id': id,
      'title': 'Title',
      'description': description,
      'cast': cast,
      'triggerConditions': conditions,
      'choices': [
        {
          'description': 'Choose.',
          'outcomes': [
            {
              'weight': 1,
              'resultDialogText': 'Result.',
              'logMessage': 'Log.',
              'consequences': consequences,
              ...outcome,
            },
          ],
        },
      ],
    };
    const Map<String, dynamic> friend = {
      'friend': {
        'relationshipTypeIds': ['friend'],
      },
    };
    final List<dynamic> json =
        jsonDecode(
              jsonEncode([
                event('twin'),
                event('twin'),
                event('orphan', conditions: {'requiredUnlockEventId': 'orphan'}),
                event('dead_end', consequences: {'unlockEventId': 'nowhere'}),
                event('no_slot', description: '{friend} calls.'),
                event('bad_braces', description: "{friend's} dog.", cast: friend),
                event(
                  'bad_ids',
                  cast: {
                    'pal': {
                      'relationshipTypeIds': ['pal'],
                      'minAge': 30,
                      'maxAge': 20,
                    },
                  },
                  conditions: {
                    'requiredJobIds': ['job_wizard'],
                    'requiredProgramIds': ['uni_magic'],
                  },
                  consequences: {
                    'relationshipTypeChanges': {'pal': 'soulmate'},
                  },
                ),
                event('bad_enum', consequences: {
                  'skillChanges': {'luck': 1},
                }),
                event('typo', consequences: {'helthChange': 1}),
                event('leftover', outcome: {
                  '_design': <String, dynamic>{},
                }),
                event('weightless', outcome: {'weight': 0}),
                event('stranger', consequences: {
                  'relationshipChanges': {'a': 1},
                  'relationshipEnds': ['b'],
                  'cohabitingChanges': {'c': true},
                  'castDeaths': ['d'],
                }),
                event('killer', cast: friend, consequences: {
                  'castDeaths': ['friend'],
                  'unlockEventId': 'visit',
                }),
                event('visit',
                    cast: {...friend, 'boss': <String, dynamic>{}},
                    conditions: {'requiredUnlockEventId': 'visit'}),
                for (final (int i, String text) in _wrongWithThey.indexed)
                  event('they_$i', description: text, cast: friend),
                event('they_fine',
                    description: '{friend_subject} always knew. '
                        '{friend_subject} quietly said no. '
                        'What did {friend_subject} want? '
                        '{friend_subject} perhaps left. "Why?" {friend} '
                        'asked. "No," {friend_subject} said.',
                    cast: friend),
                event('after_quote',
                    description: '"Why?" {friend_subject} asked.',
                    cast: friend),
                event('never_offered', conditions: {
                  'triggerAfterActionIds': ['study'],
                }),
                event('no_role_slot', description: 'Your {friend_role}.'),
                event('late_name',
                    description: '{baby} cries.',
                    cast: friend,
                    consequences: {
                      'newPeople': {
                        'baby': {'relationshipTypeId': 'heir'},
                        'friend': {'relationshipTypeId': 'friend'},
                      },
                    }),
                event('conjured_friend', cast: {
                  'pal': {
                    'relationshipTypeIds': ['friend'],
                    'createIfMissing': true,
                  },
                }),
                event('far_cousin', cast: {
                  'cousin': {
                    'relationshipTypeIds': ['cousin'],
                    'createIfMissing': true,
                    'minValue': 70,
                  },
                }),
                for (final String type in [
                  'child',
                  'grandchild',
                  'nephew_niece',
                  'sibling',
                ])
                  event('ageless_$type', consequences: {
                    'newPeople': {
                      'baby': {'relationshipTypeId': type},
                    },
                  }),
                event('quoted_role',
                    description: 'You are the "{friend_role}" here.',
                    cast: friend),
                event('quoted_fine',
                    description: 'He says: "{friend_role} of mine." He smiles. '
                        '"{friend_role}, come."',
                    cast: friend),
                event('birth', consequences: {
                  'newPeople': {
                    'baby': {'relationshipTypeId': 'child', 'age': 0},
                  },
                  'unlockEventId': 'grown_up',
                }, outcome: {
                  'logMessage': '{baby} was born.',
                }),
                event('grown_up',
                    description: '{baby} calls.',
                    cast: {'baby': <String, dynamic>{}},
                    conditions: {'requiredUnlockEventId': 'grown_up'},
                    consequences: {
                      'relationshipTypeChanges': {'baby': 'spouse'},
                    }),
                event('forbidden_pal', conditions: {
                  'forbiddenRelationshipTypeIds': ['pal'],
                }),
                event('new_flatmate', cast: {
                  'cousin': {
                    'relationshipTypeIds': ['cousin'],
                    'createIfMissing': true,
                    'cohabiting': true,
                  },
                }),
                for (final (String id, List<int> player, List<int> person) in [
                  ('love_adults', [18, 100], [18, 100]),
                  ('love_teens', [14, 17], [14, 17]),
                  ('love_older_player', [14, 18], [14, 17]),
                  ('love_child', [18, 100], [17, 100]),
                  ('love_as_child', [0, 100], [18, 100]),
                  ('love_teen_adult', [14, 17], [14, 18]),
                  ('love_teen_child', [14, 17], [13, 17]),
                  ('love_as_little', [13, 17], [14, 17]),
                ])
                  event(id, cast: {
                    'friend': {
                      'relationshipTypeIds': ['friend'],
                      'minAge': person.first,
                      'maxAge': person.last,
                    },
                  }, conditions: {
                    'minAge': player.first,
                    'maxAge': player.last,
                  }, consequences: {
                    'relationshipTypeChanges': {'friend': 'situationship'},
                  }),
                for (final (String id, int age) in [
                  ('stranger_adult', 18),
                  ('stranger_teen', 17),
                ])
                  event(id, conditions: {
                    'minAge': 18,
                  }, consequences: {
                    'newPeople': {
                      'date': {
                        'relationshipTypeId': 'boyfriend_girlfriend',
                        'age': age,
                      },
                    },
                  }),
                // Who a slot inherits decides, through the whole story.
                for (final (String story, int age) in [
                  ('grown', 18),
                  ('young', 17),
                ]) ...[
                  event('${story}_1', cast: {
                    'friend': {
                      'relationshipTypeIds': ['friend'],
                      'minAge': age,
                    },
                  }, consequences: {'unlockEventId': '${story}_2'}),
                  event('${story}_2',
                      cast: {'friend': <String, dynamic>{}},
                      conditions: {'requiredUnlockEventId': '${story}_2'},
                      consequences: {'unlockEventId': '${story}_3'}),
                  event('${story}_3',
                      cast: {'friend': <String, dynamic>{}},
                      conditions: {
                        'minAge': 18,
                        'requiredUnlockEventId': '${story}_3',
                      },
                      consequences: {
                        'relationshipTypeChanges': {'friend': 'spouse'},
                      }),
                ],
                // Who can be an adult's partner, or someone's ex.
                event('young_player', consequences: {
                  'newPeople': {
                    'date': {'relationshipTypeId': 'spouse', 'age': 18},
                  },
                }),
                for (final int age in [17, 18]) ...[
                  event('met_$age', conditions: {
                    'minAge': 18,
                  }, consequences: {
                    'newPeople': {
                      'date': {'relationshipTypeId': 'acquaintance', 'age': age},
                    },
                    'unlockEventId': 'met_love_$age',
                  }),
                  event('met_love_$age', cast: {
                    'date': <String, dynamic>{},
                  }, conditions: {
                    'minAge': 18,
                    'requiredUnlockEventId': 'met_love_$age',
                  }, consequences: {
                    'relationshipTypeChanges': {'date': 'spouse'},
                  }),
                ],
                for (final int age in [18, 10])
                  event('either_$age', cast: {
                    'friend': {
                      'relationshipTypeIds': ['friend'],
                      'minAge': age,
                    },
                  }, consequences: {'unlockEventId': 'either_wedding'}),
                event('either_wedding', cast: {
                  'friend': <String, dynamic>{},
                }, conditions: {
                  'minAge': 18,
                  'requiredUnlockEventId': 'either_wedding',
                }, consequences: {
                  'relationshipTypeChanges': {'friend': 'spouse'},
                }),
                event('typed_1', cast: {
                  'friend': {
                    'relationshipTypeIds': ['friend'],
                    'minAge': 18,
                  },
                }, consequences: {'unlockEventId': 'typed_2'}),
                event('typed_2', cast: friend, conditions: {
                  'minAge': 18,
                  'requiredUnlockEventId': 'typed_2',
                }, consequences: {
                  'relationshipTypeChanges': {'friend': 'spouse'},
                }),
                event('engaged_child', cast: friend, conditions: {
                  'minAge': 18,
                }, consequences: {
                  'relationshipTypeChanges': {'friend': 'fiance'},
                }),
                event('teen_open', cast: {
                  'friend': {
                    'relationshipTypeIds': ['friend'],
                    'minAge': 14,
                  },
                }, conditions: {
                  'minAge': 14,
                  'maxAge': 17,
                }, consequences: {
                  'relationshipTypeChanges': {'friend': 'situationship'},
                  'unlockEventId': 'teen_later',
                }),
                event('teen_later', cast: {
                  'friend': <String, dynamic>{},
                }, conditions: {
                  'minAge': 14,
                  'maxAge': 17,
                  'requiredUnlockEventId': 'teen_later',
                }, consequences: {
                  'relationshipTypeChanges': {'friend': 'boyfriend_girlfriend'},
                }),
                for (final (String id, Map<String, dynamic> person) in [
                  ('ex_ageless', {'relationshipTypeId': 'ex'}),
                  ('ex_teen', {'relationshipTypeId': 'ex', 'age': 17}),
                  ('ex_adult', {'relationshipTypeId': 'ex', 'age': 18}),
                ])
                  event(id, conditions: {
                    'minAge': 18,
                  }, consequences: {
                    'newPeople': {'x': person},
                  }),
                event('ex_friend', cast: friend, consequences: {
                  'relationshipTypeChanges': {'friend': 'ex'},
                }),
                event('breakup', cast: {
                  'date': {
                    'relationshipTypeIds': ['fiance', 'spouse'],
                  },
                }, consequences: {
                  'relationshipTypeChanges': {'date': 'ex'},
                  'unlockEventId': 'breakup_again',
                }),
                event('breakup_again', cast: {
                  'date': <String, dynamic>{},
                }, conditions: {
                  'requiredUnlockEventId': 'breakup_again',
                }, consequences: {
                  'relationshipTypeChanges': {'date': 'ex'},
                }),
                // Living together.
                for (final (String id, List<String> types) in [
                  ('home_mother', ['mother']),
                  ('home_mixed', ['spouse', 'friend']),
                  ('home_spouse', ['spouse', 'ex']),
                ])
                  event(id, cast: {
                    'x': {'relationshipTypeIds': types, 'cohabiting': false},
                  }, consequences: {'unlockEventId': '${id}_next'}),
                for (final String id in ['home_mother', 'home_spouse'])
                  event('${id}_next', cast: {
                    'x': {'cohabiting': true},
                  }, conditions: {'requiredUnlockEventId': '${id}_next'}),
                event('home_mixed_next',
                    conditions: {'requiredUnlockEventId': 'home_mixed_next'}),
                event('moved_in', cast: {
                  'x': {
                    'relationshipTypeIds': ['friend'],
                    'minAge': 18,
                  },
                }, conditions: {
                  'minAge': 18,
                }, consequences: {
                  'relationshipTypeChanges': {'x': 'spouse'},
                  'unlockEventId': 'moved_in_next',
                }),
                event('met_apart', conditions: {
                  'minAge': 18,
                }, consequences: {
                  'newPeople': {
                    'x': {
                      'relationshipTypeId': 'boyfriend_girlfriend',
                      'age': 18,
                    },
                  },
                  'unlockEventId': 'met_apart_next',
                }),
                for (final (String id, bool cohabiting) in [
                  ('moved_in_next', true),
                  ('met_apart_next', false),
                ])
                  event(id, cast: {
                    'x': {'cohabiting': cohabiting},
                  }, conditions: {'requiredUnlockEventId': id}),
                // An event that forbids its own cast.
                for (final (String id, Map<String, dynamic> slot) in [
                  ('no_spouse', {
                    'relationshipTypeIds': ['spouse'],
                  }),
                  ('unmarried', {
                    'relationshipTypeIds': ['boyfriend_girlfriend', 'spouse'],
                  }),
                  ('first_cousin', {
                    'relationshipTypeIds': ['cousin'],
                    'createIfMissing': true,
                  }),
                ])
                  event(id, cast: {
                    'x': slot,
                  }, conditions: {
                    'forbiddenRelationshipTypeIds': ['spouse', 'cousin'],
                  }),
                // A follow-up that asks for what the person no longer is.
                for (final (String id, String becomes, List<String> asked) in [
                  ('turned', 'boss', ['classmate']),
                  ('closer', 'acquaintance', ['best_friend']),
                  ('given', 'boss', ['colleague', 'work_spouse']),
                ]) ...[
                  event(id, cast: friend, consequences: {
                    'relationshipTypeChanges': {'friend': becomes},
                    'unlockEventId': '${id}_next',
                  }),
                  event('${id}_next', cast: {
                    'friend': {'relationshipTypeIds': asked},
                  }, conditions: {'requiredUnlockEventId': '${id}_next'}),
                ],
                event('child_boss', consequences: {
                  'newPeople': {
                    'boss': {'relationshipTypeId': 'boss', 'age': 15},
                  },
                }),
                event('young_colleague', consequences: {
                  'newPeople': {
                    'x': {'relationshipTypeId': 'colleague', 'age': 16},
                  },
                }),
                event('growing', consequences: {
                  'newPeople': {
                    'baby': {'relationshipTypeId': 'child', 'age': 0},
                  },
                  'unlockEventId': 'growing_next',
                }),
                event('growing_next', cast: {
                  'baby': {
                    'relationshipTypeIds': ['grandchild'],
                  },
                }, conditions: {'requiredUnlockEventId': 'growing_next'}),
                // Family stays family, whoever chose the person.
                event('kin', cast: {
                  'cousin': {
                    'relationshipTypeIds': ['cousin'],
                    'minAge': 18,
                  },
                }, consequences: {'unlockEventId': 'kin_love'}),
                event('kin_love', cast: {
                  'cousin': <String, dynamic>{},
                }, conditions: {
                  'minAge': 18,
                  'requiredUnlockEventId': 'kin_love',
                }, consequences: {
                  'relationshipTypeChanges': {'cousin': 'spouse'},
                }),
                // Who becomes an ex, and from what.
                for (final (
                      String id,
                      int playerAge,
                      List<String> types,
                      int? personAge,
                    )
                    in [
                  ('ex_in_one_evening', 18, ['colleague'], 18),
                  ('ex_of_a_teen', 18, ['colleague'], 17),
                  ('ex_for_a_teen', 17, ['colleague'], 18),
                  ('ex_maybe_friend', 0, ['friend', 'spouse'], null),
                  ('ex_maybe_adult_friend', 18, ['friend', 'spouse'], 18),
                  ('ex_again', 0, ['spouse', 'ex'], null),
                ])
                  event(id, cast: {
                    'x': {'relationshipTypeIds': types, 'minAge': personAge},
                  }, conditions: {
                    'minAge': playerAge,
                  }, consequences: {
                    'relationshipTypeChanges': {'x': 'ex'},
                  }),
                for (final (String id, int age, Map<String, dynamic> change) in [
                  ('ex_child', 10, <String, dynamic>{}),
                  ('ex_couple', 18, {
                    'relationshipTypeChanges': {'friend': 'spouse'},
                  }),
                ]) ...[
                  event(id, cast: {
                    'friend': {
                      'relationshipTypeIds': ['friend'],
                      'minAge': age,
                    },
                  }, conditions: {
                    'minAge': age,
                  }, consequences: {...change, 'unlockEventId': '${id}_next'}),
                  event('${id}_next', cast: {
                    'friend': <String, dynamic>{},
                  }, conditions: {
                    'requiredUnlockEventId': '${id}_next',
                  }, consequences: {
                    'relationshipTypeChanges': {'friend': 'ex'},
                  }),
                ],
                // A slot name is in every event that unlocks the key or in none.
                for (final (String id, Map<String, dynamic> cast) in [
                  ('shared_with', friend),
                  ('shared_without', <String, dynamic>{}),
                ])
                  Map<String, dynamic>.of(
                    event(id, cast: cast, consequences: {
                      'unlockEventId': 'shared',
                    }),
                  )..update(
                      'choices',
                      (dynamic choices) => [...choices as List, ...choices],
                    ),
                event('shared',
                    cast: friend,
                    conditions: {'requiredUnlockEventId': 'shared'}),
                // It can unlock its own key again, for the other scenes.
                event('state_start', consequences: {'unlockEventId': 'state'}),
                event('state_scene',
                    cast: friend,
                    conditions: {'requiredUnlockEventId': 'state'},
                    consequences: {
                      'relationshipTypeChanges': {'friend': 'boss'},
                      'unlockEventId': 'state',
                    }),
                // Looking at every way through these would never end.
                event('knot', cast: {
                  'friend': {
                    'relationshipTypeIds': ['friend'],
                    'minAge': 18,
                  },
                }, consequences: {'unlockEventId': 'knot'}),
                for (int i = 0; i < 12; i++)
                  event('knot_$i', cast: {
                    'friend': <String, dynamic>{},
                  }, conditions: {
                    'minAge': 18,
                    'requiredUnlockEventId': 'knot',
                  }, consequences: {
                    'relationshipTypeChanges': {'friend': 'spouse'},
                    'unlockEventId': 'knot',
                  }),
                // A circle needs an entrance.
                event('loop_a',
                    conditions: {'requiredUnlockEventId': 'a'},
                    consequences: {'unlockEventId': 'b'}),
                event('loop_b',
                    conditions: {'requiredUnlockEventId': 'b'},
                    consequences: {'unlockEventId': 'a'}),
                event('circle_start', cast: {
                  'friend': {
                    'relationshipTypeIds': ['friend'],
                    'minAge': 18,
                  },
                }, consequences: {'unlockEventId': 'circle_a'}),
                for (final (String from, String to) in [
                  ('circle_a', 'circle_b'),
                  ('circle_b', 'circle_a'),
                ])
                  event(from, cast: {
                    'friend': <String, dynamic>{},
                  }, conditions: {
                    'minAge': 18,
                    'requiredUnlockEventId': from,
                  }, consequences: {
                    'relationshipTypeChanges': {'friend': 'spouse'},
                    'unlockEventId': to,
                  }),
              ]),
            )
            as List<dynamic>;
    final String problems = _buildValidator()
        .findProblems(json.cast<Map<String, dynamic>>())
        .join('\n');
    final List<String> expected = [
      'twin: duplicated id',
      'orphan: nobody unlocks "orphan"',
      'dead_end: unlocks "nowhere", which no event requires',
      'no_slot: placeholder {friend} has no cast slot',
      'bad_braces: malformed placeholder',
      'bad_ids: unknown job "job_wizard"',
      'bad_ids: unknown program "uni_magic"',
      'bad_ids: unknown relationship type "pal"',
      'bad_ids: unknown relationship type "soulmate"',
      'bad_ids: slot pal: minAge is over maxAge',
      'bad_enum: does not load',
      'typo: unknown key "helthChange"',
      'leftover: unknown key "_design"',
      'weightless: choice "Choose." has no outcome with a weight over 0',
      for (final String slot in ['a', 'b', 'c', 'd'])
        'stranger: unknown cast slot "$slot"',
      'killer: unlocks visit, which needs {friend}',
      'visit: slot boss is not in killer',
      for (int i = 0; i < _wrongWithThey.length; i++) 'they_$i: "',
      'after_quote: use the name after the quote',
      'never_offered: unknown action "study"',
      'no_role_slot: placeholder {friend} has no cast slot',
      'late_name: placeholder {baby} has no cast slot',
      'late_name: unknown relationship type "heir"',
      'late_name: new person {friend} is already in the cast',
      'conjured_friend: slot pal: createIfMissing is not allowed for "friend"',
      'far_cousin: slot cousin: createIfMissing brings someone at 50',
      for (final type in ['child', 'grandchild', 'nephew_niece', 'sibling'])
        'ageless_$type: new person {baby} needs an age',
      'quoted_role: role word quoted',
      'grown_up: turns family {baby} into "spouse"',
      'forbidden_pal: unknown relationship type "pal"',
      'new_flatmate: slot cousin: createIfMissing brings someone who does not '
          'live with the player',
      for (final String id in [
        'love_child',
        'love_as_child',
        'love_teen_adult',
        'love_teen_child',
        'love_as_little',
        'love_older_player',
        'young_3',
        'either_wedding',
        'typed_2',
        'engaged_child',
        'teen_open',
        'teen_later',
      ])
        '$id: romance with {friend}',
      'stranger_teen: romance with {date}',
      for (final String id in ['young_player', 'met_love_17'])
        '$id: romance with {date}',
      for (final String id in ['ex_ageless', 'ex_teen'])
        '$id: romance with {x}',
      'ex_friend: {friend} becomes an ex but may have been no partner',
      for (final String id in ['home_mother', 'home_mixed', 'home_mother_next'])
        '$id: slot x: cohabiting is only for partners',
      'no_spouse: slot x: the event forbids everyone who could fill it',
      'turned: unlocks turned_next, whose slot friend asks for [classmate]',
      'given: unlocks given_next, whose slot friend asks for [colleague, '
          'work_spouse], but {friend} is now "boss"',
      'growing: unlocks growing_next, whose slot baby asks for [grandchild]',
      'kin_love: turns family {cousin} into "spouse"',
      for (final (String id, String slot) in [
        ('ex_of_a_teen', 'x'),
        ('ex_for_a_teen', 'x'),
        ('ex_maybe_friend', 'x'),
        ('ex_child_next', 'friend'),
      ])
        '$id: {$slot} becomes an ex but may have been no partner',
      'shared: slot friend is not in shared_without, which unlocks it, but it '
          'is in shared_with',
      'child_boss: new person {boss} is too young to work',
      for (final String id in ['loop_a', 'loop_b'])
        '$id: no event that can happen by itself leads to it',
    ];
    final List<String> fine = [
      'they_fine',
      'quoted_fine',
      'birth',
      'love_adults',
      'love_teens',
      'stranger_adult',
      'grown_1',
      'grown_2',
      'grown_3',
      'met_18',
      'met_love_18',
      'ex_adult',
      'breakup',
      'breakup_again',
      'home_spouse',
      'home_spouse_next',
      'first_cousin',
      'closer',
      'young_colleague',
      'ex_in_one_evening',
      'ex_maybe_adult_friend',
      'ex_again',
      'ex_couple',
      'ex_couple_next',
      'moved_in',
      'moved_in_next',
      'met_apart',
      'met_apart_next',
      'unmarried',
      'state_start',
      'state_scene',
      'knot',
      for (int i = 0; i < 12; i++) 'knot_$i',
      'circle_start',
      'circle_a',
      'circle_b',
    ];
    expect(
      RegExp('shared: ').allMatches(problems),
      hasLength(1),
      reason: 'once per event, not per outcome',
    );
    expect(
      {
        'missed': expected.where((String e) => !problems.contains(e)),
        'wrong': fine.where((String id) => problems.contains('$id: ')),
      },
      {'missed': isEmpty, 'wrong': isEmpty},
      reason: problems,
    );
  });
}
