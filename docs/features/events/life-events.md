---
type: feature
project: Alma
tags: [feature, project/alma]
status: in-progress
updated: 2026-12-22
---

# Life events

## Behavior

During a life, events interrupt the player with a concrete scene and two or three choices. What the player chooses changes the life, is written into the log, and can come back years later as another event.

### When an event appears

- **After an action:** there is a fixed chance (`kBaseEventChance`) that the game looks for an event. **At the turn of the year:** the game always looks, among the year-end events only.
- **At most 3 events a year,** and each event happens **once per life**.
- **Which one:** among the events that are true for this life (see below), follow-ups that are due go first; then all the others. Inside each group the order is shuffled with the life's seeded random, and each event is rolled with its own `baseChance` (times the trait and health modifiers). The first that succeeds is the event. Same seed and same choices give the same life.
- **Pacing targets** with the shipped content, measured over 200 seeded lives of 80 years: a life gets 30 to 55 events; every decade from the 0s to the 70s gets at least 2 on average; two lives share at most 70% of their events.

### True for this life

An event is only eligible when everything it says is true:

- age between `minAge` and `maxAge`, the required and forbidden traits, `minHealth`;
- `requiresEmployment`: the player has a job; `requiredJobIds`: one of these jobs;
- `requiresEnrollment`: the player is enrolled in a program; `requiredProgramIds`: one of these programs;
- `requiredSection` with `minSectionPerformance`: that section's performance is at least that value;
- `triggerAfterActionIds`: only right after one of these actions;
- its **cast** can be filled (next section);
- `requiredUnlockEventId`: an earlier choice unlocked it, and at least `minYearsAfterUnlock` years have passed (default 1: never in the same year).

### The cast: real people of this life

- An event can declare a **cast**: named slots, each filled with a living person the player still has a relationship with, chosen by relationship type (`relationshipTypeIds`, any of them) and, optionally, by how close they are (`minValue`, `maxValue` of the relationship) and by the person's own age (`minAge`, `maxAge`; a person whose age is unknown doesn't fill a slot with an age limit). With several candidates, the pick is seeded.
- If a slot can't be filled, the event doesn't appear.
- Texts use the slot's name as a placeholder: `{friend}` is the person's name, `{friend_subject}` he / she / they, `{friend_object}` him / her / them, `{friend_possessive}` his / her / their. A pronoun that starts a sentence is capitalized. The player sees the final text in the event, in the result and in the log.
- An outcome can change the relationship with a cast member: how close they are (`relationshipChanges`), what they are to the player (`relationshipTypeChanges`: a partner becomes an ex, a fiancé a spouse), whether they live together (`cohabitingChanges`), or end the relationship (`relationshipEnds`).
- An outcome can end a cast member's life (`castDeaths`): they are marked as dead like any other death in the life, with a line in the log.
- The log entry of an event is tagged with every cast member, so it shows in that person's history.
- **Follow-ups bring the same people back:** when an outcome unlocks a follow-up, the cast is remembered. A slot with the same name in the follow-up is the same person. If that person has died or left the player's life, the follow-up doesn't appear.

### Choices and outcomes

- Every choice is something the player does. A choice has one or more **outcomes**, each with a `weight`; with several, the life's seeded random picks one. The player never picks their own fate (dying, surviving, winning) from a button.
- Each outcome has the text of the result dialog, the log line, and the consequences: skills, hidden metrics, health, money, trait chances, moral impacts on the soul's subjects, relationship changes, deaths, and the follow-up it unlocks (`unlockEventId`).
- The old format (a choice with `consequences`, `logMessage` and `resultDialogText` directly on it) still loads, as a choice with a single outcome.

### Content files

- Events live in `assets/data/events/`, one JSON file per theme; every `.json` file in that folder is loaded. Health events stay in `assets/data/health/health_events.json` and are logged under Health.
- Two events with the same id, a follow-up nobody unlocks, an unlock that leads nowhere, a placeholder without a cast slot, or an unknown job, program or relationship type make the content test fail.
- Lives saved before this format keep loading.

### Format

```json
{
  "id": "friend_asks_for_alibi",
  "title": "…",
  "description": "{friend} calls at midnight. {friend_subject} needs you to say …",
  "cast": {
    "friend": { "relationshipTypeIds": ["friend", "best_friend"], "minValue": 50 }
  },
  "triggerConditions": {
    "minAge": 20, "maxAge": 45, "baseChance": 0.2,
    "requiresEmployment": false, "requiresEnrollment": false,
    "requiredUnlockEventId": null, "minYearsAfterUnlock": 1
  },
  "choices": [
    {
      "description": "Lie for {friend_object}.",
      "outcomes": [
        {
          "weight": 2,
          "resultDialogText": "…",
          "logMessage": "You told the police {friend} had been with you all evening.",
          "consequences": {
            "hiddenMetricChanges": { "loyalty": 0.2, "integrity": -0.2 },
            "moralImpactTemplates": [{ "axis": "courage", "weight": 1.0, "wasDifficult": true }],
            "relationshipChanges": { "friend": 15 },
            "unlockEventId": "alibi_comes_back"
          }
        }
      ]
    }
  ]
}
```

## Copy

The texts are the event files themselves. Rules for every event:

- **Specific:** who, what and where, in the description. Never "something", "someone", "a project", "a deal", "an opportunity", "your condition". If a scene could be about several things, it is several events.
- **Title:** 2 to 5 words, names the scene, doesn't give away the outcome.
- **Description:** 2 to 4 sentences, second person, present tense. It ends where the player has to decide.
- **Choice:** one action, at most about 12 words, starting with a verb.
- **Result:** 1 to 3 sentences, past tense, says what happened because of the choice.
- **Log line:** one sentence, past tense, that can be read years later without the event and still says what happened ("You gave your coat to a man sleeping in a doorway."). Never "something in you shifted".
- **Tone:** quiet and serious for moral moments, light humour for everyday and childhood moments.
- **People:** family is "your mother", "your grandfather"; friends, partners, colleagues and bosses go by name through the cast. No invented proper names, place names or currencies.
- **Age:** the scene fits every age between `minAge` and `maxAge`.

## How to test

- **Checks:** `flutter analyze` and `flutter test`, including the content test over the real files and the pacing test.
- **By hand, from the debug screens:** trigger an event with a cast and check the names and pronouns in the event, the result and the log, and the entry in that person's history.
- **A chain:** choose the option that unlocks a follow-up, advance a year, and check the follow-up appears with the same person; check it doesn't appear in the same year.
- **Premises:** a life with no job gets no work event; a child gets no adult event; with no friend, no event about a friend.
- **Outcomes:** the same seed and choices give the same outcome; an event with a deadly outcome ends the life with the right log lines.
- **Old saves:** a life saved before the change loads and continues.
- **Reading pass:** no event, result or log line that doesn't say what concretely happened.

---

## Context for agents

- **Why the shuffle:** events used to be rolled in file order, so every life got the same events in the same order and the last ones in the file almost never appeared.
- **Why the gate (`kBaseEventChance`):** with many eligible events, one of them nearly always succeeds, so without the gate the pool was used up at 3 a year between ages 10 and 30. Retune the gate whenever the amount of content changes a lot; the pacing test says when.
- **`baseChance`** stays a probability, not a weight: the year-end health events (heart attack 2% a year) depend on it.
- **Seeded random:** everything here must stay reproducible (`.cursor/rules`). Never use an unseeded random for the pick, the cast or the outcome.
- **Health events** are told apart by the file they come from; they log under Health.
- **Modding:** the old single-outcome format must keep loading.
- **Each moment has its own random numbers.** Every action of a year starts from the same seed, so the event engine derives its numbers from the time left and the events so far, and apart for picking an event and for rolling its outcome. Without that, a year's actions would all pass or fail the gate together, and the roll that let an event in would also decide how it ends.
- **NPC ids are seeded too:** the social engine reads them to decide how a person reacts, so a random id makes the same seed give different lives.
- **A person's age** is stored as it was when they met the player; read it with `Relationship.ageWhenPlayerIs`, never from `Npc.age`.
- **The pacing test** (`test/content/event_pacing_test.dart`) prints the numbers to retune `kBaseEventChance`. Year-end events skip the gate, so their own `baseChance` is all that keeps them from happening in every life.
