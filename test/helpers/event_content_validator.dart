import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:alma/app/constants/game_constants.dart';
import 'package:alma/core/engine/event_text_resolver.dart';
import 'package:alma/core/engine/npc_factory.dart';
import 'package:alma/core/engine/social_engine.dart';
import 'package:alma/core/models/enums/soul_subject_type.dart';
import 'package:alma/core/models/event.dart';
import 'package:alma/core/models/event_cast_slot.dart';
import 'package:alma/core/models/event_consequences.dart';
import 'package:alma/core/models/event_new_person.dart';
import 'package:alma/core/models/event_option.dart';
import 'package:alma/core/models/event_outcome.dart';
import 'package:alma/core/models/moral_impact.dart';
import 'package:alma/core/models/social/relationship_type.dart';

import 'event_grammar.dart';

/// An outcome that unlocks a follow-up, and the event it belongs to.
typedef _Unlock = ({GameEvent event, EventConsequences consequences});

/// The outcomes that unlock each key.
typedef _Unlockers = Map<String, List<_Unlock>>;

/// Finds what is wrong in the event files: everything that would make an event
/// break, never appear, or show a placeholder to the player.
class EventContentValidator {
  EventContentValidator({
    required this.jobIds,
    required this.programIds,
    required this.actionIds,
    required this.relationshipCategories,
  });

  final Set<String> jobIds;
  final Set<String> programIds;
  final Set<String> actionIds;
  final List<RelationshipCategory> relationshipCategories;

  /// Nobody can tell from the type whether they are a baby or grown up.
  static const Set<String> _typesThatCanBeBorn = {
    'child',
    'grandchild',
    'nephew_niece',
    'sibling',
  };

  static const Set<String> _partnerTypes = {
    'situationship',
    'boyfriend_girlfriend',
    'fiance',
    'spouse',
  };

  static const String _exType = 'ex';

  late final Set<String> _romanticTypes = _typesIn('romantic');

  static const Set<String> _elderTypes = {
    'mother',
    'father',
    'grandparent',
    'uncle_aunt',
  };
  static const int _oldestElder = 90;

  static const int _adultAge = 18;
  static const int _teenLoveAge = 14;
  static const String _loveAges =
      'two adults (minAge $_adultAge in the event and in the slot, or age) or '
      'two teenagers (minAge $_teenLoveAge and maxAge ${_adultAge - 1} in both)';

  late final Map<String, RelationshipSubtype> _relationshipTypes = {
    for (final RelationshipCategory category in relationshipCategories)
      for (final RelationshipSubtype type in category.subtypes) type.id: type,
  };

  Set<String> _typesIn(String category) => relationshipCategories
      .where((RelationshipCategory c) => c.category == category)
      .expand((RelationshipCategory c) => c.subtypes)
      .map((RelationshipSubtype type) => type.id)
      .toSet();

  List<String> findProblems(List<Map<String, dynamic>> json) {
    final List<String> problems = [];
    final List<GameEvent> events = [];
    for (final Map<String, dynamic> raw in json) {
      try {
        final GameEvent event = GameEvent.fromJson(raw);
        events.add(event);
        problems.addAll(
          _unknownKeys(
            _inCurrentFormat(raw),
            jsonDecode(jsonEncode(event)),
          ).map((String key) => '${event.id}: unknown key "$key"'),
        );
      } catch (e) {
        problems.add('${raw['id']}: does not load: $e');
      }
    }
    final Set<String> ids = {};
    for (final GameEvent event in events) {
      if (!ids.add(event.id)) problems.add('${event.id}: duplicated id');
      problems.addAll(
        [
          ..._conditionProblems(event),
          ..._choiceProblems(event),
          ..._textProblems(event),
          ..._castProblems(event),
        ].map((String problem) => '${event.id}: $problem'),
      );
    }
    return [...problems, ..._followUpProblems(events)];
  }

  /// What the events that ship with the game must also have. A mod can do
  /// without: the old format, with a choice's only outcome on the choice itself,
  /// still loads.
  List<String> findShippedProblems(List<Map<String, dynamic>> json) {
    final List<GameEvent> events = json.map(GameEvent.fromJson).toList();
    final _Unlockers unlockers = _unlockersIn(events);
    return [
      for (final Map<String, dynamic> raw in json)
        for (final dynamic choice in raw['choices'] as List<dynamic>)
          if (!(choice as Map<String, dynamic>).containsKey('outcomes'))
            '${raw['id']}: choice "${choice['description']}" has no outcomes',
      for (final GameEvent event in events)
        for (final String problem in [
          if (event.choices.length < 2 || event.choices.length > 3)
            'has ${event.choices.length} choices, not two or three',
          if (_consequencesOf(
            event,
          ).any((EventConsequences c) => c.moralImpactTemplates.isEmpty))
            'has an outcome that moves no subject',
          for (final EventOption choice in event.choices)
            if (choice.outcomes.map(_earned).toSet().length > 1)
              'choice "${choice.description}": luck changes the subjects it earns',
          for (final String slot in event.cast.keys)
            if (_outlivesThePerson(event, slot, unlockers))
              'slot $slot: nobody dies of old age, so it needs a maxAge of '
                  '$_oldestElder or less',
        ])
          '${event.id}: $problem',
    ];
  }

  /// What an outcome gives to the subjects that the choice alone decides. Fun is
  /// the fun actually had, so luck may change it.
  String _earned(EventOutcome outcome) =>
      ([
            for (final MoralImpactTemplate t
                in outcome.consequences.moralImpactTemplates)
              if (t.axis != SoulSubjectType.fun)
                '${t.axis.name} ${t.weight * t.contextMultiplier}',
          ]..sort())
          .join(', ');

  /// Whether the event can come when the person, one of the player's elders, is
  /// too old to be alive. An event about their death can.
  bool _outlivesThePerson(GameEvent event, String slot, _Unlockers unlockers) {
    return (event.cast[slot]!.maxAge ?? _oldestElder + 1) > _oldestElder &&
        _typesOf(event, slot, unlockers).any(_elderTypes.contains) &&
        !_consequencesOf(
          event,
        ).every((EventConsequences c) => c.castDeaths.contains(slot));
  }

  Iterable<String> _conditionProblems(GameEvent event) sync* {
    final EventTriggerConditions c = event.triggerConditions;
    if (c.minAge > c.maxAge) yield 'minAge is over maxAge';
    if (c.baseChance <= 0 || c.baseChance > 1) {
      yield 'baseChance ${c.baseChance} is not a probability';
    }
    if (c.minYearsAfterUnlock < 0) yield 'minYearsAfterUnlock is negative';
    yield* _unknown('job', c.requiredJobIds, jobIds);
    yield* _unknown('program', c.requiredProgramIds, programIds);
    yield* _unknown('action', c.triggerAfterActionIds, actionIds);
    yield* _unknown(
      'relationship type',
      c.forbiddenRelationshipTypeIds,
      _relationshipTypes.keys.toSet(),
    );
    final bool neverAfterAnAction =
        c.triggerPhase == EventTriggerPhase.yearEnd &&
        (c.triggerAfterActionIds?.isNotEmpty ?? false);
    if (neverAfterAnAction) yield 'waits for an action at the year end';
  }

  Iterable<String> _choiceProblems(GameEvent event) sync* {
    if (event.choices.isEmpty) yield 'has no choices';
    for (final EventOption choice in event.choices) {
      final String name = 'choice "${choice.description}"';
      if (!choice.outcomes.any((EventOutcome o) => o.weight > 0)) {
        yield '$name has no outcome with a weight over 0';
      }
      if (choice.outcomes.any((EventOutcome o) => o.weight < 0)) {
        yield '$name has a negative weight';
      }
      for (final EventOutcome outcome in choice.outcomes) {
        if (outcome.logMessage?.isNotEmpty != true) {
          yield '$name has an outcome without logMessage';
        }
        if (outcome.resultDialogText?.isNotEmpty != true) {
          yield '$name has an outcome without resultDialogText';
        }
      }
    }
  }

  Iterable<String> _textProblems(GameEvent event) sync* {
    final Set<String> cast = event.cast.keys.toSet();
    yield* _placeholderProblems([
      event.title,
      event.description,
      for (final EventOption choice in event.choices) choice.description,
    ], cast);
    for (final EventOption choice in event.choices) {
      for (final EventOutcome outcome in choice.outcomes) {
        yield* _placeholderProblems([
          outcome.resultDialogText ?? '',
          outcome.logMessage ?? '',
        ], {...cast, ...outcome.consequences.newPeople.keys});
      }
    }
  }

  Iterable<String> _placeholderProblems(
    List<String> texts,
    Set<String> slots,
  ) sync* {
    for (final String text in texts) {
      for (final String slot in EventTextResolver.slotsIn(text)) {
        if (!slots.contains(slot)) yield 'placeholder {$slot} has no cast slot';
      }
      if (RegExp('[{}]').hasMatch(EventTextResolver.withoutPlaceholders(text))) {
        yield 'malformed placeholder in "$text"';
      }
      yield* EventGrammar.findProblems(text);
    }
  }

  Iterable<String> _castProblems(GameEvent event) sync* {
    if (event.castNpcIds.isNotEmpty) yield 'castNpcIds is set by the game';
    for (final MapEntry(key: name, value: slot) in event.cast.entries) {
      yield* _unknown(
        'relationship type',
        slot.relationshipTypeIds,
        _relationshipTypes.keys.toSet(),
      );
      final String? newType = slot.relationshipTypeIds.firstOrNull;
      if (slot.createIfMissing &&
          _relationshipTypes[newType]?.eventAppearance == null) {
        yield 'slot $name: createIfMissing is not allowed for "$newType"';
      }
      if (slot.createIfMissing &&
          !slot.acceptsValue(kDefaultRelationshipValue)) {
        yield 'slot $name: createIfMissing brings someone at '
            '$kDefaultRelationshipValue, outside its limits';
      }
      if (slot.createIfMissing && !slot.acceptsCohabiting(false)) {
        yield 'slot $name: createIfMissing brings someone who does not live '
            'with the player';
      }
      final List<String> forbidden =
          event.triggerConditions.forbiddenRelationshipTypeIds;
      if (slot.relationshipTypeIds.isNotEmpty &&
          slot.relationshipTypeIds.every(forbidden.contains) &&
          !slot.createIfMissing) {
        yield 'slot $name: the event forbids everyone who could fill it';
      }
      if (_isEmptyRange(slot.minValue, slot.maxValue)) {
        yield 'slot $name: minValue is over maxValue';
      }
      if (_isEmptyRange(slot.minAge, slot.maxAge)) {
        yield 'slot $name: minAge is over maxAge';
      }
      final bool canBeInherited =
          event.triggerConditions.requiredUnlockEventId != null;
      if (slot.relationshipTypeIds.isEmpty && !canBeInherited) {
        yield 'slot $name has no relationshipTypeIds';
      }
    }
    for (final EventConsequences c in _consequencesOf(event)) {
      final Set<String> named = _slotsNamedBy(c);
      yield* _unknown('cast slot', named, {
        ...event.cast.keys,
        ...c.newPeople.keys,
      });
      yield* _unknown('relationship type', [
        ...c.relationshipTypeChanges.values,
        for (final EventNewPerson person in c.newPeople.values)
          person.relationshipTypeId,
      ], _relationshipTypes.keys.toSet());
      for (final String slot in c.newPeople.keys) {
        if (event.cast.containsKey(slot)) {
          yield 'new person {$slot} is already in the cast';
        }
        final EventNewPerson person = c.newPeople[slot]!;
        if ((person.age ?? 0) < 0) {
          yield 'new person {$slot} has a negative age';
        }
        if (person.age != null &&
            person.age! < kMinWorkingAge &&
            NpcFactory.workTypeIds.contains(person.relationshipTypeId)) {
          yield 'new person {$slot} is too young to work';
        }
        if (person.age == null &&
            _typesThatCanBeBorn.contains(person.relationshipTypeId)) {
          yield 'new person {$slot} needs an age, 0 for a birth';
        }
      }
    }
  }

  Iterable<String> _followUpProblems(List<GameEvent> events) sync* {
    final Map<String, List<GameEvent>> followUps = {};
    for (final GameEvent event in events) {
      final String? unlockId = event.triggerConditions.requiredUnlockEventId;
      if (unlockId != null) followUps.putIfAbsent(unlockId, () => []).add(event);
    }
    final _Unlockers unlockers = _unlockersIn(events);
    for (final GameEvent event in events) {
      for (final EventConsequences c in _consequencesOf(event)) {
        final String? unlockId = c.unlockEventId;
        if (unlockId == null) continue;
        final List<GameEvent> unlocked = followUps[unlockId] ?? const [];
        if (unlocked.isEmpty) {
          yield '${event.id}: unlocks "$unlockId", which no event requires';
        }
        final Set<String> gone = {...c.castDeaths, ...c.relationshipEnds};
        for (final GameEvent followUp in unlocked) {
          // It has just happened, and nothing happens twice.
          if (followUp.id == event.id) continue;
          for (final String slot in gone.where(followUp.cast.containsKey)) {
            yield '${event.id}: unlocks ${followUp.id}, which needs {$slot}, '
                'but {$slot} dies or leaves in the same outcome';
          }
          yield* _changedTypeProblems(event, c, followUp);
        }
      }
    }
    for (final MapEntry(key: unlockId, value: unlocked) in followUps.entries) {
      final List<_Unlock> from = unlockers[unlockId] ?? const [];
      for (final GameEvent followUp in unlocked) {
        if (from.isEmpty) {
          yield '${followUp.id}: nobody unlocks "$unlockId"';
        }
        yield* _inheritanceProblems(followUp, from);
      }
    }
    yield* _familyRomanceProblems(events, unlockers);
    yield* _romanceAgeProblems(events, unlockers);
    yield* _cohabitingProblems(events, unlockers);
    yield* _entranceProblems(events, unlockers);
  }

  /// A slot is inherited when the event before has it too. It must be the same
  /// story whichever event unlocked it, and a slot that says nothing about who
  /// fills it can only be inherited.
  Iterable<String> _inheritanceProblems(
    GameEvent followUp,
    List<_Unlock> unlockers,
  ) sync* {
    // A scene can unlock its own key again: it opens the others, never itself.
    final Iterable<_Unlock> before = unlockers.where(
      (_Unlock u) => u.event.id != followUp.id,
    );
    for (final MapEntry(key: name, value: EventCastSlot slot)
        in followUp.cast.entries) {
      bool hasSlot(_Unlock u) =>
          u.event.cast.containsKey(name) ||
          u.consequences.newPeople.containsKey(name);
      Set<String> idsOf(Iterable<_Unlock> unlocks) =>
          unlocks.map((_Unlock u) => u.event.id).toSet();
      final Set<String> having = idsOf(before.where(hasSlot));
      final Set<String> missing = idsOf(before.whereNot(hasSlot));
      if (slot.relationshipTypeIds.isNotEmpty && having.isEmpty) continue;
      for (final String id in missing) {
        final Set<String> others = {...having}..remove(id);
        yield [
          '${followUp.id}: slot $name is not in ',
          if (having.contains(id)) 'every outcome of ',
          '$id, which unlocks it',
          if (others.isNotEmpty) ', but it is in ${others.join(', ')}',
        ].join();
      }
    }
  }

  /// Nobody's family becomes their partner, also when the person was chosen by
  /// an earlier event of the story.
  Iterable<String> _familyRomanceProblems(
    List<GameEvent> events,
    _Unlockers unlockers,
  ) sync* {
    final Set<String> family = _typesIn(kFamilyCategory);
    Set<String> typesOf(GameEvent event, String slot, Set<String> seen) {
      if (!seen.add(event.id)) return const {};
      return {
        ...?event.cast[slot]?.relationshipTypeIds,
        for (final _Unlock unlock
            in unlockers[event.triggerConditions.requiredUnlockEventId] ??
                const <_Unlock>[]) ...[
          ?unlock.consequences.newPeople[slot]?.relationshipTypeId,
          ...typesOf(unlock.event, slot, seen),
        ],
      };
    }

    for (final GameEvent event in events) {
      for (final EventConsequences c in _consequencesOf(event)) {
        for (final MapEntry(key: slot, value: newType)
            in c.relationshipTypeChanges.entries) {
          final Set<String> types = {
            ?c.newPeople[slot]?.relationshipTypeId,
            ...typesOf(event, slot, {}),
          };
          if (_romanticTypes.contains(newType) &&
              types.intersection(family).isNotEmpty) {
            yield '${event.id}: turns family {$slot} into "$newType"';
          }
        }
      }
    }
  }

  /// Partners are two adults or two teenagers, whoever fills the slot and
  /// however long the story waited: the player's age comes from the event, the
  /// other person's from the slot, or from the events before when the slot only
  /// inherits. A lower limit still holds years later, an upper one doesn't.
  /// Someone who becomes an ex without having been a partner is a new one too:
  /// the love story starts and ends inside the outcome.
  Iterable<String> _romanceAgeProblems(
    List<GameEvent> events,
    _Unlockers unlockers,
  ) sync* {
    bool isAtLeast(int age, GameEvent event, String slot, Set<String> seen) {
      final EventCastSlot? own = event.cast[slot];
      if (own == null) return false;
      // Back where it began: what counts is how the story was entered.
      if (!seen.add(event.id)) return true;
      if ((own.minAge ?? 0) >= age) return true;
      if (own.relationshipTypeIds.isNotEmpty) return false;
      final List<_Unlock> from =
          unlockers[event.triggerConditions.requiredUnlockEventId] ?? const [];
      return from.isNotEmpty &&
          from.every(
            (_Unlock unlock) =>
                (unlock.consequences.newPeople[slot]?.age ?? 0) >= age ||
                isAtLeast(age, unlock.event, slot, seen),
          );
    }

    for (final GameEvent event in events) {
      final EventTriggerConditions player = event.triggerConditions;
      final bool isAdult = player.minAge >= _adultAge;
      final bool isTeen =
          player.minAge >= _teenLoveAge && player.maxAge < _adultAge;
      bool isAllowed(String slot, EventNewPerson? newPerson) {
        if (newPerson != null) {
          return isAdult && (newPerson.age ?? 0) >= _adultAge;
        }
        final int? oldest = event.cast[slot]?.maxAge;
        return isAdult && isAtLeast(_adultAge, event, slot, {}) ||
            isTeen &&
                oldest != null &&
                oldest < _adultAge &&
                isAtLeast(_teenLoveAge, event, slot, {});
      }

      for (final EventConsequences c in _consequencesOf(event)) {
        final Set<String> partners = {
          for (final MapEntry(key: slot, value: type)
              in c.relationshipTypeChanges.entries)
            if (_partnerTypes.contains(type) ||
                type == _exType && c.newPeople.containsKey(slot))
              slot,
          for (final MapEntry(key: slot, value: person) in c.newPeople.entries)
            if (_romanticTypes.contains(person.relationshipTypeId)) slot,
        };
        for (final MapEntry(key: slot, value: type)
            in c.relationshipTypeChanges.entries) {
          if (type != _exType || c.newPeople.containsKey(slot)) continue;
          final Set<String> before = _typesOf(event, slot, unlockers);
          final bool wasPartner =
              before.isNotEmpty && before.every(_romanticTypes.contains);
          if (wasPartner || isAllowed(slot, null)) continue;
          yield '${event.id}: {$slot} becomes an ex but may have been no '
              'partner, and a new love needs $_loveAges';
        }
        for (final String slot in partners) {
          if (isAllowed(slot, c.newPeople[slot])) continue;
          yield '${event.id}: romance with {$slot} needs $_loveAges';
        }
      }
    }
  }

  /// A follow-up whose slot asks for what the person was before the outcome
  /// that unlocks it. Fine when they can still become it by growing closer.
  Iterable<String> _changedTypeProblems(
    GameEvent event,
    EventConsequences c,
    GameEvent followUp,
  ) sync* {
    for (final MapEntry(key: slot, value: asked) in followUp.cast.entries) {
      final String? newType =
          c.relationshipTypeChanges[slot] ??
          c.newPeople[slot]?.relationshipTypeId;
      final List<String> askedTypes = asked.relationshipTypeIds;
      if (newType == null || askedTypes.isEmpty) continue;
      final Set<String> reachable = {};
      for (String? type = newType; type != null && reachable.add(type);) {
        final RelationshipSubtype? subtype = _relationshipTypes[type];
        final bool changesAlone = subtype?.canChangeAutomatically ?? false;
        type = changesAlone ? subtype?.transitionsTo : null;
      }
      if (!askedTypes.any(reachable.contains)) {
        yield '${event.id}: unlocks ${followUp.id}, whose slot $slot asks for '
            '$askedTypes, but {$slot} is now "$newType"';
      }
    }
  }

  /// Only an event makes someone live with the player, and only partners do.
  Iterable<String> _cohabitingProblems(
    List<GameEvent> events,
    _Unlockers unlockers,
  ) sync* {
    for (final GameEvent event in events) {
      for (final MapEntry(key: name, value: slot) in event.cast.entries) {
        if (slot.cohabiting == null) continue;
        final Set<String> types = _typesOf(event, name, unlockers);
        final bool canBePartner = slot.relationshipTypeIds.isEmpty
            ? types.any(_romanticTypes.contains)
            : types.every(_romanticTypes.contains);
        if (!canBePartner) {
          yield '${event.id}: slot $name: cohabiting is only for partners';
        }
      }
    }
  }

  /// A key can be unlocked in a circle (dating, married, an affair, dating
  /// again), but something outside the circle has to open it.
  Iterable<String> _entranceProblems(
    List<GameEvent> events,
    _Unlockers unlockers,
  ) sync* {
    final Set<String> reached = {};
    bool isReached(GameEvent event) {
      final String? unlockId = event.triggerConditions.requiredUnlockEventId;
      return unlockId == null ||
          (unlockers[unlockId] ?? const <_Unlock>[]).any(
            (_Unlock unlock) => reached.contains(unlock.event.id),
          );
    }

    int before;
    do {
      before = reached.length;
      reached.addAll(events.where(isReached).map((GameEvent e) => e.id));
    } while (reached.length > before);
    for (final GameEvent event in events) {
      final bool isUnlocked = unlockers.containsKey(
        event.triggerConditions.requiredUnlockEventId,
      );
      if (isUnlocked && !reached.contains(event.id)) {
        yield '${event.id}: no event that can happen by itself leads to it';
      }
    }
  }

  _Unlockers _unlockersIn(List<GameEvent> events) {
    final _Unlockers unlockers = {};
    for (final GameEvent event in events) {
      for (final EventConsequences c in _consequencesOf(event)) {
        final String? unlockId = c.unlockEventId;
        if (unlockId == null) continue;
        unlockers.putIfAbsent(unlockId, () => []).add((
          event: event,
          consequences: c,
        ));
      }
    }
    return unlockers;
  }

  /// What the person in [slot] can be: what the slot says or, when it only
  /// inherits them, what the events before made of them.
  Set<String> _typesOf(
    GameEvent event,
    String slot,
    _Unlockers unlockers, [
    Set<String>? seen,
  ]) {
    final List<String> own = event.cast[slot]?.relationshipTypeIds ?? const [];
    if (own.isNotEmpty) return own.toSet();
    final Set<String> visited = seen ?? {};
    if (!visited.add(event.id)) return const {};
    final Set<String> types = {};
    for (final _Unlock unlock
        in unlockers[event.triggerConditions.requiredUnlockEventId] ??
            const <_Unlock>[]) {
      final EventConsequences c = unlock.consequences;
      final String? given =
          c.relationshipTypeChanges[slot] ??
          c.newPeople[slot]?.relationshipTypeId;
      types.addAll(
        given == null
            ? _typesOf(unlock.event, slot, unlockers, visited)
            : {given},
      );
    }
    return types;
  }

  Iterable<EventConsequences> _consequencesOf(GameEvent event) => event.choices
      .expand((EventOption c) => c.outcomes)
      .map((EventOutcome o) => o.consequences);

  Set<String> _slotsNamedBy(EventConsequences c) => {
    ...c.relationshipChanges.keys,
    ...c.relationshipTypeChanges.keys,
    ...c.relationshipEnds,
    ...c.cohabitingChanges.keys,
    ...c.castDeaths,
  };

  bool _isEmptyRange(int? min, int? max) =>
      min != null && max != null && min > max;

  Iterable<String> _unknown(
    String what,
    Iterable<String>? used,
    Set<String> known,
  ) => (used ?? const [])
      .where((String id) => !known.contains(id))
      .map((String id) => 'unknown $what "$id"');

  /// Keys the game would silently ignore: the model writes back every key it
  /// knows, so whatever is missing there was misspelled.
  Iterable<String> _unknownKeys(Object? raw, Object? known) sync* {
    if (raw is Map<String, dynamic> && known is Map) {
      for (final MapEntry(:key, :value) in raw.entries) {
        if (known.containsKey(key)) {
          yield* _unknownKeys(value, known[key]);
        } else {
          yield key;
        }
      }
    } else if (raw is List && known is List) {
      for (int i = 0; i < raw.length; i++) {
        yield* _unknownKeys(raw[i], known[i]);
      }
    }
  }

  /// Moves the fields of an old-format choice into its only outcome.
  Map<String, dynamic> _inCurrentFormat(Map<String, dynamic> event) => {
    ...event,
    'choices': [
      for (final dynamic choice in event['choices'] as List<dynamic>)
        if ((choice as Map<String, dynamic>).containsKey('outcomes'))
          choice
        else
          {
            'description': choice['description'],
            'outcomes': [
              {...choice}..remove('description'),
            ],
          },
    ],
  };
}
