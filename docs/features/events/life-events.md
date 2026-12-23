---
type: feature
project: Alma
tags: [feature, project/alma]
status: in-progress
updated: 2026-12-23
---

# Life events

## Behavior

During a life, events interrupt the player with a concrete scene and two or three choices. What the player chooses changes the life, is written into the log, and can come back years later as another event.

### When an event appears

- **After an action** (education, work, social and everyday actions; health actions don't look for events): there is a fixed chance (`kBaseEventChance`) that the game looks for an event. Only the first 18 actions of a year (`kReferenceActionsPerYear`) do. **At the turn of the year:** the game always looks, among the year-end events only.
- **However much the player does, a life gets a similar number of events.** At the turn of the year, after the year-end events, the game makes up for the actions the player didn't do in the year that ends: one look, with a chance of `kBaseEventChance` times the actions missing to reach those 18. It looks among the events that come after an action, except the ones that follow an action in particular. Everything the event says (age, job, school, people) is true in the year that starts, like the year-end events, and it counts toward that year's 3.
- **One at a time:** while an event waits for the player's choice, no other event is looked for and the year can't turn. An event that was waiting when the game closed is shown again when the life is opened.
- **At most 3 events a year,** and each event happens **once per life**.
- **Which one:** among the events that are true for this life (see below), follow-ups that are due go first; then all the others. At the turn of the year the health events are rolled before everything else, so their yearly chance is exactly what their file says (the limit of 3 events a year still applies). Inside each group the order is shuffled with the life's seeded random, and each event is rolled with its own `baseChance` (times the trait and health modifiers). The first that succeeds is the event. Same seed and same choices give the same life.
- **Pacing targets** with the shipped content, measured over 200 seeded lives played with random choices. Three players are measured: ordinary (about 18 actions a year), moderate (about 8) and quiet (about 3). The targets are the ordinary player's unless they say another:
  - at least 9 of 10 lives that reach 80 get 30 to 55 events, for the ordinary and the moderate player; the quiet one gets at least 33 on average (they really get about 39, almost as many as the others; only about a third of their lives reach 80, too few to measure the share, so the average only makes sure that the year makes up for the missing actions);
  - every decade from the 0s to the 70s gets at least 2 on average, for the three players, counting only the lives that lived through it;
  - two lives share at most 70% of their events;
  - follow-ups are between a quarter and a half of a life's events, and between the ages of 30 and 55 at least a third of the events are not follow-ups: the scenes of a marriage and of children must not crowd out work, friends and conscience;
  - a story follow-up that was unlocked happens within 10 years in at least 8 of 10 lives that are still alive and still fit it;
  - of the lives that reach 60, at least 8 of 10 had a partner at some point, at least half married and at least 4 of 10 had a child; of those that reach 75, at least 2 of 10 had a grandchild;
  - no base event (one that no other event unlocks) is in more than about a third of the lives, for the ordinary and the moderate player;
  - at most 3 lives in 100 keep the same casual partner, or the same engagement, for more than 10 years.
- **Events help the soul, they don't pass it alone.** For the ordinary and the moderate player, over the same lives:
  - answering at random, at most 1 life in 50 passes all six subjects, a life passes at most 0.7 subjects more than without events, and events give less than a third of each threshold;
  - always choosing for one subject, events give at least a quarter of its threshold in the lives that reach 80;
  - choosing for all of them, at most 1 life in 4 passes all six.

### True for this life

An event is only eligible when everything it says is true:

- age between `minAge` and `maxAge`, the required and forbidden traits, `minHealth`;
- `requiresEmployment`: the player has a job; `requiredJobIds`: one of these jobs (a casual one, like dog walking, counts in the year it is done);
- `requiresEnrollment`: the player is enrolled in a program; `requiredProgramIds`: one of these programs;
- `requiredSection` with `minSectionPerformance`: that section's performance is at least that value;
- `triggerAfterActionIds`: only right after one of these actions;
- `forbiddenRelationshipTypeIds`: the player has nobody of these types who is alive and still in their life ("you are single", "you have no children yet");
- its **cast** can be filled (next section);
- `requiredUnlockEventId`: an earlier choice unlocked it, and at least `minYearsAfterUnlock` years have passed (default 1: never in the same year). Unlocking the same key again starts it again: the follow-ups that haven't happened yet count their years from the new unlock and remember its people.

### The cast: real people of this life

- An event can declare a **cast**: named slots, each filled with a living person the player still has a relationship with, chosen by relationship type (`relationshipTypeIds`, any of them) and, optionally, by how close they are (`minValue`, `maxValue` of the relationship), by whether they live with the player (`cohabiting`: true or false, for partners only) and by the person's own age (`minAge`, `maxAge`; a person whose age is unknown doesn't fill a slot with an age limit). With several candidates, the pick is seeded.
- **Living together** is only what an event has set (`cohabitingChanges`): when a life starts nobody counts as living with the player, not even the parents. So the `cohabiting` condition is only for partner slots (situationship, boyfriend_girlfriend, fiance, spouse, ex), and the content test rejects it anywhere else.
- **Everyone has an age.** The people a life starts with get one at birth, by what they are to the player; people met later get one when they are met. Ages advance with the years.
- If a slot can't be filled, the event doesn't appear, unless the slot can bring someone new (`createIfMissing`, below).
- Texts use the slot's name as a placeholder: `{friend}` is the person's first name (never the alias "Mother" or "Older Brother"), `{friend_role}` what they are to the player, by relationship type and gender ("sister", "grandfather", "husband", "girlfriend", "best friend", "boss"; the words live in `relationship_types.json`), `{friend_subject}` he / she / they, `{friend_object}` him / her / them, `{friend_possessive}` his / her / their. A pronoun that starts a sentence is capitalized. The player sees the final text in the event, in the result and in the log.
- **A slot can bring a new person into the life** (`"createIfMissing": true`): when nobody fits, a new person of the slot's first relationship type enters the life at the moment the event is chosen (never while the game is only checking which events are possible). Only the types marked for it in `relationship_types.json`: grandparents, uncles and aunts and cousins (family the game had not shown yet; at most four grandparents in a life), acquaintances, classmates (only while the player is enrolled), colleagues and bosses (only while the player has a job). Family appears with no line in the log; everyone else gets the usual "You met…" line before the event's own. Partners, friends, parents, siblings and children never appear this way: they come from what the player lives.
- **The people the player already has come first:** someone new is brought only when the people in the life can't fill every slot, whatever order the slots are written in.
- **A new person fits the slot they were brought for.** Their age is one that suits both what they are to the player and the slot's `minAge` and `maxAge`; when no age suits both, nobody is brought and the event doesn't appear. Colleagues and bosses are at least 16, also the ones an outcome brings with an `age`. A new relationship starts at 50, so a slot whose `minValue` or `maxValue` leaves 50 out can't bring anyone, and the content test rejects that combination.
- **An outcome can bring a new person** (`newPeople`): a child is born, the stranger the player helped becomes an acquaintance. The person gets a slot name that this outcome's result and log, and its follow-ups, can use. For family (a child, a grandchild, a nephew or niece, a sibling) the outcome says the age, `"age": 0` for a birth; the content test rejects one without it.
- **Names:** everyone who comes into a life is named from the life's country.
- **Colleagues, bosses and classmates are only the current ones.** When a job or a school ends (the player quits, is fired, graduates, drops out or goes on to the next school), its people become acquaintances, so no scene says "your boss" of a boss they left. Whoever had become a friend, a partner or anything else stays that, and an acquaintance the player is close to becomes a friend at the turn of the year, as always. With two jobs, only the people of the one that ends change. A slot for someone from school or work in a scene that comes years later also accepts `acquaintance`, or has no types and takes the same person whatever they are.
- An outcome can change the relationship with a cast member: how close they are (`relationshipChanges`), what they are to the player (`relationshipTypeChanges`: a partner becomes an ex, a fiancé a spouse), whether they live together (`cohabitingChanges`), or end the relationship (`relationshipEnds`).
- An outcome can end a cast member's life (`castDeaths`): they are marked as dead like any other death in the life, with a line in the log.
- The log entry of an event is tagged with every cast member, so it shows in that person's history.
- **Follow-ups bring the same people back:** when an outcome unlocks a follow-up, the cast is remembered. A slot with the same name in the follow-up is the same person. If that person has died or left the player's life, the follow-up doesn't appear.
- **Three ways to cast a follow-up.** A slot with the same name and nothing else (`"friend": {}`) is the same person, whatever they are now. A slot with the same name that also says who fills it (`"child": { "relationshipTypeIds": ["child"], "minAge": 6 }`) is the same person, and only while they fit: the follow-up waits or doesn't appear. A slot with a name the unlocking event didn't have is filled like any slot, by whoever fits now (`"spouse"` after an event that called them `"fiance"`). So a slot's name is in every event that unlocks the key, or in none of them: otherwise it would be the same person in some lives and anybody in others. When it is in none, the slot has to say who fills it. The follow-up itself doesn't count when it unlocks its own key again.
- **What a remembered person is now** has to be what the follow-up asks for: if the outcome that unlocks it turned a friend into a boss, a slot for a friend is rejected. Only the changes that happen by themselves count (acquaintance to friend, friend to best friend).
- **One unlock can open several follow-ups:** every event that requires the same `requiredUnlockEventId` becomes possible, each once. That is how a state of the life (dating, married, parent) opens its own scenes.
- **Romance needs two adults, or two teenagers.** An outcome can turn someone into a partner, or bring a new one, only when both the event (the player) and the person's slot have a `minAge` of 18 or more; or, between teenagers, when both have a `minAge` of 14 or more and a `maxAge` of 17 or less. A new partner always has an `age` of 18 or more. A slot that only inherits its person also inherits their lower limit, never the upper one, because years pass between two events. A new ex counts as a new partner: someone who was not a partner before (or may not have been) can become an `ex` only under the same ages. The content test rejects anything else.

### Choices and outcomes

- Every choice is something the player does. A choice has one or more **outcomes**, each with a `weight`; with several, the life's seeded random picks one. The player never picks their own fate (dying, surviving, winning) from a button.
- When an outcome ends the life, the player reads its result first, and the life summary opens after.
- **A life ends once.** Its summary opens and the soul is evaluated a single time, whatever the player does around the summary. A life that has ended gets no more events, actions or years; if the turn of the year ends the life, no event is looked for.
- Each outcome has the text of the result dialog, the log line, and the consequences: skills, hidden metrics, health, money, trait chances, moral impacts on the soul's subjects, relationship changes, deaths, and the follow-up it unlocks (`unlockEventId`).
- The old format (a choice with `consequences`, `logMessage` and `resultDialogText` directly on it) still loads, as a choice with a single outcome.

### Content files

- Events live in `assets/data/events/`, one JSON file per theme; every `.json` file in that folder is loaded. Health events stay in `assets/data/health/health_events.json` and are logged under Health.
- Two events with the same id, a follow-up nobody unlocks, an unlock that leads nowhere, an event that can never appear (a circle of follow-ups that nothing outside it opens, a slot only for people the event itself forbids, a follow-up that needs someone who dies or leaves in the outcome that unlocks it), a placeholder without a cast slot, or an unknown job, program or relationship type make the content test fail. So do, in the files that ship: an event without two or three choices, an outcome that moves no subject, and a slot for a parent, a grandparent, an uncle or an aunt that breaks the age rule of Copy.
- Lives saved before this format keep loading.

### Format

```json
{
  "id": "friend_asks_for_alibi",
  "title": "…",
  "description": "{friend} calls at midnight and needs you to say …",
  "cast": {
    "friend": { "relationshipTypeIds": ["friend", "best_friend"], "minValue": 20, "minAge": 18 },
    "cousin": { "relationshipTypeIds": ["cousin"], "createIfMissing": true },
    "partner": { "relationshipTypeIds": ["boyfriend_girlfriend"], "cohabiting": true }
  },
  "triggerConditions": {
    "minAge": 20, "maxAge": 45, "baseChance": 0.2,
    "requiresEmployment": false, "requiresEnrollment": false,
    "requiredUnlockEventId": null, "minYearsAfterUnlock": 1,
    "forbiddenRelationshipTypeIds": ["spouse"]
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
            "relationshipTypeChanges": { "friend": "best_friend" },
            "newPeople": { "officer": { "relationshipTypeId": "acquaintance" } },
            "unlockEventId": "alibi_comes_back"
          }
        }
      ]
    }
  ]
}
```

A birth is written `"newPeople": { "baby": { "relationshipTypeId": "child", "age": 0 } }`.

### Numbers

Every outcome follows one scale, so that events weigh the same everywhere:

- **Subjects** (`moralImpactTemplates`): a clear step toward a subject weighs 1.0 and a great one 2.0; a step against it, -1.0 and -2.0 (an everyday action is written 0.5 to 1.0). The game multiplies what is written by `MoralImpactTuning.eventImpactScale`, so that a life of events helps a subject but doesn't pass it alone. `wasDifficult` is true only when the choice cost the player something real, and only on a positive impact. Every outcome moves at least one subject. What the player chose earns the subject, never how it turned out: every outcome of a choice gives the same subjects, in the same size (the content test checks it). Only `fun` may differ, sign included, because it is the fun actually had.
- **Hidden metrics** follow the subjects: compassion, discipline, courage and humility move the metric of the same name by 0.1 (0.2 for a great step); wisdom moves curiosity and integrity by half of that, fun moves curiosity by half. Standing by someone (their closeness rises by 20) adds 0.1 of loyalty; turning on them (it falls by 25) takes 0.1.
- **Closeness** (`relationshipChanges`): +10, +20, -10, -25.
- **Health** (`healthChange`): -5 for a bad stretch, -15 for a serious blow; +3, +8.
- **Money** (`moneyChange`): small is 400, about a tenth of a month's ordinary pay; large is 7,500, about two months' pay. The amounts are the same in every country and at every age, like the salaries (a full-time job starts at about 45,000 a year).
- **Chances** (`baseChance`): a base event's is not chosen by hand: `dart run tool/calibrate_events.dart` finds the one that puts it in the share of lives of `tool/event_shares.json` (for the ordinary or the moderate player, whoever gets it more: the usual events a third of all lives, never over half of the ones where they are possible; 15% the ones that can bring someone new who doesn't become a partner; of the lives where they are possible, health events 14%, the hardest scenes 15%, and each of the three scenes of a parent's or grandparent's death 30%). A new one starts at 0.1, then the command is run. Follow-ups are written by hand: a story follow-up 0.7; a milestone of a state (the proposal, the wedding, the first child) 0.7, or 0.35 when a life can do without it; any other scene of a state about 0.1, up to double when a choice earns wisdom (few scenes give it) and half when no choice does and it is mostly fun or tenderness. A year-end event's `baseChance` is its chance per year.

A **story follow-up** is the next scene of one story: its key is its own id. A **state key** (`seeing_someone`, `dating`, `living_together`, `engaged`, `married`, `parent`, `grandparent`, `late_love`) says the life is now in that state and opens a pool of scenes; each life gets some of them.

## Copy

The texts are the event files themselves. Rules for every event:

- **Specific:** who, what and where, in the description. Never "something", "someone", "a project", "a deal", "an opportunity", "your condition". If a scene could be about several things, it is several events.
- **Title:** 2 to 5 words, names the scene, doesn't give away the outcome.
- **Description:** 2 to 4 sentences, second person, present tense. It ends where the player has to decide.
- **Choice:** one action, at most about 12 words, starting with a verb.
- **Result:** 1 to 3 sentences, past tense, says what happened because of the choice.
- **Log line:** one sentence, past tense, that can be read years later without the event and still says what happened ("You gave your coat to a man sleeping in a doorway."). Never "something in you shifted".
- **Tone:** quiet and serious for moral moments, light humor for everyday and childhood moments.
- **People:** your mother and father are "your mother", "your father". Other family goes by the role word and the name: "your {sibling_role} {sibling}", "your {grandparent_role}". Friends, partners, colleagues and bosses go by name. No invented proper names, place names or currencies.
- **"They":** a person's pronoun can be "they", so no present-tense verb after `{slot_subject}`, with or without an adverb in between ("{friend_subject} needs" becomes "They needs", "{friend_subject} really needs" too), and no "is", "was", "has" or "does" right before it ("Is {friend_subject} right?"). Use the name, or the past tense.
- **After a quotation:** no pronoun or role word right after a quotation that ends in ?, ! or … (`"Are you coming?" {friend_subject} asked.` is shown as "She asked."). Use the name: `"Are you coming?" {friend} asked.` And no role word right after an opening quote in the middle of a sentence.
- **Age:** the scene fits every age between `minAge` and `maxAge`, the player's and each cast member's. Nobody dies of old age yet, so a slot for a parent, a grandparent, an uncle or an aunt has a `maxAge` of 90 at most: the scene needs them alive. The exception is an event whose every outcome is that person's death (the year-end events where an old parent or grandparent dies): that slot has no upper age.
- **American English,** spelling and words (neighbor, apartment, store, faucet), like the rest of the app.
- **Nobody's sex is assumed:** the player has no gender, and a partner can be he, she or they. Never say who is pregnant.

## How to test

- **Checks:** `flutter analyze` and `flutter test`, including the content test over the real files and the pacing test.
- **By hand, from the debug screens** (any event can be triggered there): trigger an event with a cast and check the names, role words and pronouns in the event, the result and the log, and the entry in that person's history.
- **New people:** an event whose slot brings a new cousin adds that cousin to Relations with an age that makes sense; an outcome with a birth adds the child.
- **A chain:** choose the option that unlocks a follow-up, advance a year, and check the follow-up appears with the same person; check it doesn't appear in the same year.
- **A year without actions:** press Next Year many times in a row: about every second year brings an event.
- **Leaving:** quit a job: its colleagues and boss are acquaintances in Relations, with actions of an acquaintance.
- **Premises:** a life with no job gets no work event; a child gets no adult event; with no friend, no event about a friend.
- **Outcomes:** the same seed and choices give the same outcome; an event with a deadly outcome ends the life with the right log lines.
- **Old saves:** a life saved before the change loads and continues.
- **Reading pass:** no event, result or log line that doesn't say what concretely happened.

---

## Context for agents

- **Why the shuffle:** events used to be rolled in file order, so every life got the same events in the same order and the last ones in the file almost never appeared.
- **Why the gate (`kBaseEventChance`):** with many eligible events, one of them nearly always succeeds, so without the gate the pool was used up at 3 a year between ages 10 and 30. Retune the gate whenever the amount of content changes a lot; the pacing test says when.
- **Why the missing actions are made up for:** with the gate only after actions, 18 actions a year gave about 40 events in a life, 4 gave 12 and none gave 3. The chances are added up instead of combined (1-(1-p)^n) because one look brings one event at most, while a player who acts can get two or three in a year: adding makes up for those too. For the same reason the actions past the reference don't look for events: without that limit, a very busy life got about four events more than the rest and passed more subjects. The year's actions are read from what the life already stores of its year (study, work and social actions done), so nothing new is saved. Each time an action looks for an event it counts as one: a generic social action, done with several people at once, counts once, and any other social action counts for each person it was done with, also the ones marked `isGroupAction`, because the game does them with one person at a time.
- **Where a colleague is from** is `Npc.jobId`, set when they are met: the latest job, or the latest one among the event's `requiredJobIds` when an event brings them. People saved without it are told apart by age: met before the player started every current job means from an earlier one. Classmates save no school, so age is all there is for them: met more than a year before the current program started (`Enrollment.startAgeAt`) means from an earlier one. The year just before can be the turn of the year in which the player enrolled, so it can't tell, and they stay classmates. `SocialEngine.partWithFormerPeers` applies the rule, at the turn of the year, on quitting or dropping out, and when a life loads.
- **Why scenes that bring someone new are rarer:** everyone who enters a life stays for decades and gives an active player more to do, and those actions pass more subjects than the events themselves do. Since every new school and job starts with nobody known, these scenes bring people often: at a third of the lives each, an ordinary life passed 0.83 subjects more than without events; at 15%, about 0.7.
- **`baseChance`** stays a probability, not a weight: the year-end health events (heart attack 2% a year) depend on it.
- **Seeded random:** everything here must stay reproducible (`.cursor/rules`). Never use an unseeded random for the pick, the cast or the outcome.
- **Health events** are told apart by the file they come from; they log under Health.
- **Modding:** the old single-outcome format must keep loading.
- **Each moment has its own random numbers.** Every action of a year starts from the same seed, so the event engine derives its numbers from the time left and the events so far, and apart for picking an event and for rolling its outcome. Without that, a year's actions would all pass or fail the gate together, and the roll that let an event in would also decide how it ends.
- **NPC ids are seeded too:** the social engine reads them to decide how a person reacts, so a random id makes the same seed give different lives.
- **A person's age** is stored as it was when they met the player; read it with `Relationship.ageWhenPlayerIs`, never from `Npc.age`.
- **Ages of the people a life starts with** depend only on the life's seed, so lives saved before people had ages get, when they load, the same ages they would have been born with. Changing `StartingAgeAssigner` changes them only for lives not loaded yet.
- **The role word is fixed when the text is written:** an event's texts are filled in when it is chosen, so after a proposal the result and the log still say what the person was in the scene; later events say what they are now.
- **A deadly choice** is the one death that doesn't open the summary by itself: the life screen waits until the result is closed. A life left at that moment opens its summary when it is loaded again.
- **The simulated player** (`test/helpers/life_simulator.dart`) is one for the pacing test, the balance test and the commands below. The ordinary, moderate and quiet players (`play_style.dart`) choose alike and only do more or less.
- **The numbers behind the targets:** `dart run tool/life_report.dart` prints them all, with the lives each event is in; the pacing test asserts the targets over 200 lives, with a 10% margin. After adding, removing or changing events, run `dart run tool/calibrate_events.dart --write yes`: it changes only the `baseChance` of base events. `kBaseEventChance` decides how regular lives are: lower, and every life gets a similar number of events; higher, and it depends more on what fits each life and on how much the player does.
- **Why events only help a quarter of a threshold:** an ordinary life ends just under several thresholds with its actions alone, so a small push passes them. With `eventImpactScale` high enough to give half a threshold to who leans to one subject, random answers pass about one subject more per life. Year-end events skip the gate, so their own `baseChance` is all that keeps them from happening in every life.
- **To read a whole life:** `dart run tool/life_log.dart --seed 7 --country Brazil --answers courage`. Both commands, with `--content <folder>`, and the content test, with `ALMA_CONTENT=<folder>`, also take events that are not in the game yet.
