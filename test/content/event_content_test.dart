import 'dart:convert';

import 'package:alma/core/models/social/relationship_type.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/asset_files.dart';
import '../helpers/event_content_validator.dart';

Set<String> _idsIn(List<String> paths) => paths
    .expand(readJsonList)
    .map((Map<String, dynamic> e) => e['id'] as String)
    .toSet();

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
      ...readLifeEventsJson(),
      ...readJsonList(kHealthEventsFile),
    ]);
    expect(problems, isEmpty, reason: problems.join('\n'));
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
                for (final (int i, String text) in [
                  '{friend_subject} needs you.',
                  '{friend_subject} was gone.',
                  '{friend_subject} doesn’t answer.',
                  "{friend_subject}'s late.",
                  'And {friend_subject} always calls.',
                ].indexed)
                  event('they_$i', description: text, cast: friend),
                event('they_fine',
                    description: '{friend_subject} always knew. '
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
                event('loop_a',
                    conditions: {'requiredUnlockEventId': 'a'},
                    consequences: {'unlockEventId': 'b'}),
                event('loop_b',
                    conditions: {'requiredUnlockEventId': 'b'},
                    consequences: {'unlockEventId': 'a'}),
              ]),
            )
            as List<dynamic>;
    final String problems = _buildValidator()
        .findProblems(json.cast<Map<String, dynamic>>())
        .join('\n');
    for (final String expected in [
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
      'weightless: choice "Choose." has no outcome with a weight over 0',
      for (final String slot in ['a', 'b', 'c', 'd'])
        'stranger: unknown cast slot "$slot"',
      'killer: unlocks visit, which needs {friend}',
      'visit: slot boss is not in killer',
      for (int i = 0; i < 5; i++) 'they_$i: "',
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
        'young_3',
      ])
        '$id: romance with {friend}',
      'stranger_teen: romance with {date}',
      'unlock cycle: loop_a > loop_b > loop_a',
    ]) {
      expect(problems, contains(expected));
    }
    expect(problems, isNot(contains('they_fine')));
    expect(problems, isNot(contains('quoted_fine')));
    for (final String fine in [
      'love_adults',
      'love_teens',
      'stranger_adult',
      'grown_3',
    ]) {
      expect(problems, isNot(contains(fine)));
    }
    expect(problems, isNot(contains('birth:')));
    expect(problems, isNot(contains('slot baby is not in birth')));
  });
}
