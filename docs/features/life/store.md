---
type: feature
project: Alma
tags: [feature, project/alma]
status: in-progress
updated: 2026-12-22
---

# Store

## Behavior

The store is where a life spends its money. It opens from the store icon on the life screen. The player buys a home and objects; what they own changes the life each year (work, education, health, free time) and costs money to keep. Everything belongs to one life and ends with it. Purchases never count for the soul's subjects.

### Catalogue

- The whole catalogue and all its numbers live in `assets/data/store/` as JSON, so it can be modded: the items, the life stages, the caps, and the per-country settings (currency symbol, yearly change of home prices).
- The catalogue is the same in every country and so are the prices (salaries are the same in every country). Only the currency symbol changes: Japan ¥, Brazil R$, UK £, anything else $. Every amount of money in the life uses the same symbol: the life screen, salaries on jobs, and the work lines of the log (they had a fixed "$").
- Four shelves: **Home**, **Work**, **Study**, **Health**.
- Each item has: a name, a one-line description, a shelf, a price, the life stage that unlocks it, and optionally a yearly cost, a number of years it lasts, a number of home spaces it needs, the kinds of home it needs, and its effects.
- Three kinds of item:
  - **Home:** where you live. One at a time. Either rented (no price, a yearly rent) or owned (a price, a yearly upkeep). Each home has a number of spaces for home objects. Before any home you live in the family home: free, no spaces.
  - **Object:** bought once. Some need a home with free spaces ("home objects", e.g. the home gym needs a house). Some wear out.
  - **Membership:** no price, a yearly cost, kept until cancelled or unpaid (e.g. the gym membership).

### Life stages

Items unlock with the life stage, set per item in JSON: child (0–11), teenager (12–17), adult (18–64), senior (65+). An item is available from its stage onward. Locked items are shown, with the stage that unlocks them, and can't be bought. (Unlocks by job or milestone come later; the data format leaves room for other unlock rules.)

### Starting catalogue

| Shelf | Item | Kind | Unlocks | Price | Yearly | Lasts | Needs | Effect each year |
| :-- | :-- | :-- | :-- | --: | --: | :-- | :-- | :-- |
| Home | Rented room | home, rented | adult | – | 4,000 | – | – | 0 spaces · stress −1 |
| Home | Rented flat | home, rented | adult | – | 9,000 | – | – | 2 spaces · stress −2 |
| Home | Small flat | home, owned | adult | 120,000 | 1,500 | – | – | 3 spaces · stress −3 |
| Home | House | home, owned | adult | 280,000 | 3,000 | – | – | 5 spaces · stress −4 · mental +1 |
| Home | Large house | home, owned | adult | 650,000 | 7,000 | – | – | 8 spaces · stress −5 · mental +2 |
| Work | Work clothes | object | teenager | 400 | – | 4 years | – | work performance +2 |
| Work | Laptop | object | teenager | 1,500 | – | 5 years | – | work performance +3 · study performance +2 |
| Work | Professional tools | object | adult | 3,000 | – | 8 years | – | work performance +4 |
| Work | Car | object | adult | 18,000 | 1,200 | 10 years | – | 8 more free days |
| Work | Home office | home object | adult | 6,000 | – | – | 1 space | work performance +4 · stress −1 |
| Study | Picture books | object | child | 30 | – | – | – | study performance +2 (until 11) |
| Study | Desk and lamp | object | child | 200 | – | – | – | study performance +2 |
| Study | Reference books | object | teenager | 350 | – | – | – | study performance +3 |
| Study | Study room | home object | adult | 5,000 | – | – | 1 space | study performance +5 |
| Health | Bicycle | object | child | 150 | – | 8 years | – | physical +0.5 |
| Health | Good mattress | object | adult | 1,200 | – | 10 years | – | mental +0.5 · stress −1 |
| Health | Gym membership | membership | teenager | – | 600 | – | – | physical +1 · health declines 15% slower |
| Health | Proper kitchen | home object | adult | 8,000 | – | – | 1 space | physical +0.5 · health declines 10% slower |
| Health | Home gym | home object | adult | 12,000 | – | – | 2 spaces, a house | physical +1.5 · health declines 20% slower |
| Health | Garden | home object | adult | 9,000 | – | – | 2 spaces, a house | mental +1 · stress −2 |

"A house" is a home kind: homes carry kinds in JSON (House and Large house carry `house`), a home object can require one, and each kind has its label with article in JSON ("a house"), so mods can add kinds. The gym membership and the home gym don't add up: only the stronger "declines slower" of the two counts (same `exclusiveGroup`), though both can be owned.

### Effects

Every effect is shown in numbers on the item before buying. Effects of everything owned add up, within caps set in JSON.

- **Work performance +N:** added to the performance each job's year-end review uses (promotion, being let go). The stored performance doesn't change. Cap +12.
- **Study performance +N:** the same for the year-end grade of the programme you are enrolled in. Cap +12. An item can have an age limit for its effect (picture books).
- **More free days:** added to the days you can spend at the start of each year, from the year after buying. Cap 15.
- **Physical / mental +N, stress −N:** applied once at the end of each year, before the year's health is worked out.
- **Health declines N% slower:** reduces the yearly natural decline of health by age. Total cap 40%.
- Effects start counting at the first year end after the purchase.

### Buying

- You can buy when: the item's stage is reached, you don't own it already, you have the price (a rented home or membership needs its first year's cost in hand, which is charged at the end of the year, not at signing), and for a home object, your home is of the right kind and has enough free spaces.
- When you can't buy, the item says why: the stage, the money missing, "needs a home with N free spaces", "needs a house", or "owned".
- Buying asks for confirmation, takes the price at once, takes no time from the year, and writes a line in the log.
- **Moving home:** taking a new home replaces the old one. An owned old home is sold at its current value (below) and the money counts towards the new one. Home objects move with you if the new home is of the right kind and has the spaces; the ones that don't fit are sold. The confirmation says exactly what will be sold and for how much.
- The money check for a new home counts the sale of the old home and of the home objects that won't fit. For a rented home, the first year's rent must be in hand after those sales.
- When not every home object fits the new home, they move in the order they were bought until one doesn't fit; that one and the rest that don't fit are sold.
- You can leave a home without taking another (back to no spaces): same rules, every home object is sold.

### Selling and cancelling

- **Objects** sell for half the price paid. Objects that wear out sell for half the price times the share of their life that is left. A broken object is worth nothing.
- **Owned homes** sell for the price paid, changed by the country's yearly rate for each full year owned, minus a 5% selling cost: Japan −2% a year (never under 40% of the price), Brazil +3%, UK +4%, elsewhere +2%. So a home sold at once loses 5%, and over the years it gains in the UK and Brazil and loses in Japan.
- **Rented homes and memberships** are cancelled for nothing.
- Selling asks for confirmation, shows the amount, and writes a line in the log.

### Each year end

In this order, before education, work and health are worked out:

1. **Wear:** an object that has reached its years breaks, is removed, and the log says so.
2. **Yearly costs:** the home first, then the rest in the order bought. Each one you can pay is paid. One you can't pay is lost: a rented home is left (its home objects are sold), an owned home is sold at its current value (its home objects are sold), a membership is cancelled, an object with a yearly cost (the car) is sold. Money from something sold this way counts for the costs that come after it the same year. The log says what was paid in total and each thing that was lost.
3. **Effects** are applied as above. One log line a year sums up what your things did, only if something was owned.

### My things

A view of what you own: the home with its used and free spaces, each object with its effects, its yearly cost and the years it has left, and the total yearly cost. Selling and cancelling happen here.

### Log

A new log type, **Store**, with its own filter like the other types. Lines: bought, sold, moved in, left a home, cancelled, broke, yearly costs paid, lost for not paying, yearly effects.

### Edges

- A rented home or membership left before the year ends costs nothing, and gives nothing: costs and effects both happen at the year end.
- An item whose effect has an age limit can still be bought after it; it says it has no effect.
- When a cap is reached, further items still show their own numbers; the yearly log line shows what was really applied.

- The store can't be used while an event is waiting for an answer, or after death.
- Old saves open with nothing owned.
- Nothing in the store is random.
- Money never goes below zero through the store.

## Copy

English only. UI texts go in `lib/l10n/app_en.arb`, catalogue texts in the store's JSON, log lines in `log_narratives.dart`.

**Placeholders, the same everywhere:**

| Placeholder | Type | What it holds | Example |
|:--|:--|:--|:--|
| `{amount}`, `{price}` | String | money, already formatted with the country's symbol | |
| `{item}`, `{oldHome}` | String | the item's name in lower case, to follow "your" | laptop |
| `{itemWithArticle}` | String | the item's `nameWithArticle` from the JSON | a laptop |
| `{items}` | String | names in lower case, joined with `storeListPair` and `storeListMore` | home gym and garden |
| `{value}` | String | a signed number, no trailing zeros; minus is "−", not a hyphen | +0.5, −2 |
| `{count}`, `{years}`, `{age}`, `{percent}`, `{used}`, `{total}`, `{free}`, `{needed}` | int | a plain number | 2 |

Reused keys: `store` (screen title and the store icon's screen reader label), `cancel`, `retry`, `noLogsRecorded`.

### Store screen

| Key | Element | When it shows | English | Limit |
|:--|:--|:--|:--|:--|
| `storeMoney` | Money line | always | You have {amount} | |
| `storeMyThings` | Button to My things, and that view's title | always | My Things | 20 |
| `storeShelfHome` | Shelf | always | Home | 12 |
| `storeShelfWork` | Shelf | always | Work | 12 |
| `storeShelfStudy` | Shelf | always | Study | 12 |
| `storeShelfHealth` | Shelf | always | Health | 12 |
| `storeShelfEmpty` | Empty shelf | a shelf has no items (possible in mods) | Nothing on this shelf yet. | |
| `storeLoadError` | Error, with `retry` | the catalogue can't be read | Could not load the store. Please try again. | |
| `storeClosedEvent` | Store unavailable | an event is waiting for an answer | Answer this year's event first. Then the store will open. | |
| `storeClosedDeath` | Store unavailable | after death | This life has ended, so the store is closed. | |

### Item: kind and facts

| Key | Element | When it shows | English | Limit |
|:--|:--|:--|:--|:--|
| `storeKindRentedHome` | Kind | rented home | Rented home | 16 |
| `storeKindOwnedHome` | Kind | owned home | Home to buy | 16 |
| `storeKindObject` | Kind | object | Object | 16 |
| `storeKindHomeObject` | Kind | home object | Home object | 16 |
| `storeKindMembership` | Kind | membership | Membership | 16 |
| `storePriceLabel` | Label | has a price | Price | |
| `storeRentLabel` | Label | rented home | Rent | |
| `storeUpkeepLabel` | Label | owned home | Upkeep | |
| `storeYearlyCostLabel` | Label | any other yearly cost | Yearly cost | |
| `storeAmountPerYear` | Value of rent, upkeep or yearly cost | | {amount} a year | |
| `storeLastsLabel` | Label | the item wears out | Lasts | |
| `storeLastsYears` | Value | the item wears out | {count, plural, =1{1 year} other{{count} years}} | |
| `storeSpacesLabel` | Label | homes and home objects | Spaces | |
| `storeHomeSpaces` | Value | homes, 0 / 1 / many | {count, plural, =0{No spaces} =1{1 space} other{{count} spaces}} | |
| `storeTakesSpaces` | Value | home objects | {count, plural, =1{Takes 1 space} other{Takes {count} spaces}} | |
| `storeSpacesHint` | Hint | next to the spaces of a home | Home objects, like a home office, each take up spaces. | |
| `storeEffectsLabel` | Label | the item has effects | Each year | |
| `storeEffectsHint` | Hint | under the effects | Effects start at the end of this year. Work and study effects only count while you work or study. | |
| `storeDaysHint` | Hint, instead of `storeEffectsHint` | the item gives free days | You get the extra days from next year. | |

### Item: effects

Shown on the item, in My things and, starting in lower case, in the yearly log line. `{value}` carries its own sign, so a mod can also make an effect worse.

| Key | Effect | English | Example |
|:--|:--|:--|:--|
| `storeEffectWork` | Work performance | Work performance {value} | Work performance +3 |
| `storeEffectStudy` | Study performance | Study performance {value} | Study performance +2 |
| `storeEffectFreeDays` | More free days | {count, plural, =1{1 more free day} other{{count} more free days}} | 8 more free days |
| `storeEffectPhysical` | Physical | Physical health {value} | Physical health +0.5 |
| `storeEffectMental` | Mental | Mental health {value} | Mental health +1 |
| `storeEffectStress` | Stress | Stress {value} | Stress −2 |
| `storeEffectSlowerDecline` | Health declines slower | Health declines {percent}% slower | Health declines 15% slower |
| `storeEffectUntilAge` | Effect with an age limit; `{effect}` is any line above | {effect} until age {age} | Study performance +2 until age 11 |
| `storeEffectExpired` | Same, once past that age | No effect after age {age} | No effect after age 11 |
| `storeEffectNotAdded` | Note, when another item of the same exclusive group is owned | Slower health decline doesn't add up with your {item}. Only the stronger one counts. | …with your gym membership. … |

### Life stages and why an item can't be bought

One reason at a time, the first that applies in this order: already yours, stage, kind of home, spaces, money.

| Key | Element | When it shows | English | Limit |
|:--|:--|:--|:--|:--|
| `storeStageChild` | Stage name | 0–11 | Child | 12 |
| `storeStageTeenager` | Stage name | 12–17 | Teenager | 12 |
| `storeStageAdult` | Stage name | 18–64 | Adult | 12 |
| `storeStageSenior` | Stage name | 65+ | Senior | 12 |
| `storeOwned` | Reason and status | an object you own | Owned | 16 |
| `storeYourHome` | Reason and status | the home you live in | You live here | 16 |
| `storeMembershipActive` | Reason and status | a membership you have | You're a member | 16 |
| `storeUnlocksTeenager` | Reason | locked until 12 | Unlocks as a teenager | |
| `storeUnlocksAdult` | Reason | locked until 18 | Unlocks as an adult | |
| `storeUnlocksSenior` | Reason | locked until 65 | Unlocks as a senior | |
| `storeNeedsHomeKind` | Reason, and requirement on the item | home object for a kind of home, and you don't live in one. `{homeKind}` comes from the catalogue's home kinds ("a house") | Needs {homeKind} | |
| `storeNeedsHomeSpaces` | Reason | your home has no spaces at all (family home, rented room) | {needed, plural, =1{Needs a home with 1 free space} other{Needs a home with {needed} free spaces}} | |
| `storeNeedsMoreSpaces` | Reason | your home has spaces, but not enough free | {needed, plural, =1{Needs 1 free space} other{Needs {needed} free spaces}}. Your home has {free}. | |
| `storeNeedsMoney` | Reason | price is more than you have | You need {amount} more | |
| `storeNeedsMoneyAfterSale` | Reason | same, when an owned home would be sold to move | You need {amount} more, even after selling your {oldHome} | |
| `storeNeedsMoneyFirstYear` | Reason | rented home or membership, first year not in hand | You need {amount} more to cover the first year | |

### Buttons

| Key | Element | When it shows | English | Limit |
|:--|:--|:--|:--|:--|
| `storeBuy` | Button | objects and owned homes; confirms buying an object | Buy | 20 |
| `storeRent` | Button | rented homes | Rent | 20 |
| `storeSignUp` | Button | memberships; confirms signing up | Sign Up | 20 |
| `storeMoveIn` | Confirm button | taking a first home | Move In | 20 |
| `storeMoveHome` | Confirm button | replacing a home | Move Home | 20 |
| `storeSell` | Button | objects and owned homes in My things; confirms selling | Sell | 20 |
| `storeMoveOut` | Button | rented home in My things; confirms leaving | Move Out | 20 |
| `storeCancelMembership` | Button | membership in My things; confirms cancelling | Cancel Membership | 20 |
| `storeKeep` | Dismiss button | selling an object or home, cancelling a membership | Keep | 20 |
| `storeStay` | Dismiss button | moving home, moving out | Stay | 20 |

Buying, signing up and taking a first home are dismissed with the existing `cancel`. "Cancel" never dismisses the membership question, where it could mean either thing.

### Confirm: buy an object or sign up

| Key | Element | When it shows | English | Limit |
|:--|:--|:--|:--|:--|
| `storeBuyTitle` | Title | object | Buy {itemWithArticle}? | |
| `storeBuyMessage` | Message | object | You'll pay {amount} now. | |
| `storeSignUpTitle` | Title | membership | Sign up for {itemWithArticle}? | |
| `storeYearlyCostNotice` | Message | anything with a yearly cost that isn't rent | It costs {amount} at the end of each year. | |
| `storeUnpaidSoldNotice` | Message, after the cost | owned home or object with a yearly cost | If you can't pay, it will be sold. | |
| `storeUnpaidCancelledNotice` | Message, after the cost | membership | If you can't pay, it will be cancelled. | |

### Confirm: take a home or move home

The lines appear in this order; each only when it applies.

| Key | Element | When it shows | English | Limit |
|:--|:--|:--|:--|:--|
| `storeMoveTitle` | Title | always | Move into {itemWithArticle}? | |
| `storeBuyMessage` | Message | new home is bought | (see above) | |
| `storeRentNotice` | Message | new home is rented | The rent is {amount}, paid at the end of each year. If you can't pay, you'll have to leave. | |
| `storeYearlyCostNotice`, `storeUnpaidSoldNotice` | Message | new home is bought | (see above) | |
| `storeMoveOldHomeSold` | Message | old home is owned | Your {oldHome} will be sold for {amount}. | |
| `storeMoveOldHomeLeft` | Message | old home is rented | You'll leave your {oldHome}. | |
| `storeMoveSoldHeader` | List heading | some home objects don't fit | These don't fit in the new home and will be sold: | |
| `storeSoldRow` | List row | one per object sold | {itemName}: {amount} | |
| `storeMoveKept` | Message | at least one home object moves | These move with you: {items}. | |
| `storeMoneyAfter` | Last line | the move changes your money | You'll have {amount} left. | |

`{itemName}` is the item's name as written in the JSON ("Home gym").

### Confirm: sell, cancel, leave home

| Key | Element | When it shows | English | Limit |
|:--|:--|:--|:--|:--|
| `storeSellTitle` | Title | object or owned home | Sell your {item}? | |
| `storeSellMessage` | Message | object | You'll get {amount}. You paid {price}. | |
| `storeSellHomeMessage` | Message | owned home | You'll get {amount}, after a {percent}% selling cost. You paid {price}. | |
| `storeMoveOutTitle` | Title | rented home | Move out of your {item}? | |
| `storeMoveOutMessage` | Message | rented home | Moving out costs nothing. | |
| `storeBackToFamilyHome` | Message | leaving any home | You'll go back to the family home. | |
| `storeLeaveSoldHeader` | List heading, rows with `storeSoldRow` | you have home objects | The family home has no space for these, so they will be sold: | |
| `storeLeaveTotal` | Last line | home objects are sold | You'll get {amount} in total. | |
| `storeCancelMembershipTitle` | Title | membership | Cancel your {item}? | |
| `storeCancelMembershipMessage` | Message | membership | Cancelling costs nothing. You'll stop getting its effects. | |

### After the action

The message shown, and announced by the screen reader, is the matching log line below ("You bought a laptop for …"). No extra texts.

### My things

| Key | Element | When it shows | English | Limit |
|:--|:--|:--|:--|:--|
| `storeMyHome` | Section title | always | Home | 20 |
| `storeFamilyHome` | Home name | no home taken | Family home | |
| `storeFamilyHomeDescription` | Home description | no home taken | Free to live in, with no spaces for home objects. | |
| `storeSpacesUsed` | Spaces line | the home has spaces | {used} of {total} spaces used, {free} free | |
| `storeNoSpaces` | Spaces line | rented room | No spaces for home objects | |
| `storeMyObjects` | Section title | you own an object | Objects | 20 |
| `storeMyMemberships` | Section title | you have a membership | Memberships | 20 |
| `storeYearsLeft` | Line on an object | it wears out | {count, plural, =1{1 year left} other{{count} years left}} | |
| `storeSellsFor` | Line on an object or owned home | always | Sells for {amount} | |
| `storeTotalYearlyCost` | Total | you have yearly costs | Total yearly cost: {amount} | |
| `storeNoYearlyCosts` | Total | nothing has a yearly cost | No yearly costs | |
| `storeMyThingsEmpty` | Empty state | no objects or memberships | You don't own any objects yet. What you buy in the store will appear here. | |
| `storeGoToStore` | Button in the empty state | same | Go to Store | 20 |

### Screen reader labels

| Key | Element | English |
|:--|:--|:--|
| `storeItemLocked` | Lock icon on an item | Locked |
| `storeItemSemantics` | Whole item; `{cost}` is the price or yearly cost, `{status}` the reason or status, left out with its comma when there is none | {itemName}, {cost}, {status} |
| `storeSellSemantics` | Sell button in My things | Sell your {item} |
| `storeCancelSemantics` | Cancel Membership button in My things | Cancel your {item} |
| `storeMoveOutSemantics` | Move Out button in My things | Move out of your {item} |

### Log

| Key | Element | English |
|:--|:--|:--|
| `storeLogFilter` | Filter name | Store |
| `storeListPair` | Joins two names, or the list so far and the last name | {first} and {last} |
| `storeListMore` | Joins the names before the last | {first}, {next} |

Log lines, as functions in `LogNarratives`:

| Name | When | Line |
|:--|:--|:--|
| `storeBought` | an object is bought | You bought {itemWithArticle} for {amount}. |
| `storeSignedUp` | a membership starts | You signed up for {itemWithArticle}. |
| `storeBoughtHome` | a home is bought | You bought {itemWithArticle} for {amount} and moved in. |
| `storeRentedHome` | a home is rented | You moved into {itemWithArticle}. The rent is {amount} a year. |
| `storeSold` | an object or an owned home is sold | You sold your {item} for {amount}. |
| `storeLeftHome` | a rented home is left | You moved out of your {item}. |
| `storeBackToFamilyHome` | after either of the two above, when no new home is taken | You went back to the family home. |
| `storeObjectsDidNotFit` | home objects sold when moving | You sold what didn't fit in the new home for {amount}: {items}. |
| `storeObjectsSoldWithHome` | home objects sold because a home was left, sold or lost | With no space left for them, you sold your home objects for {amount}: {items}. |
| `storeCancelled` | a membership is cancelled | You cancelled your {item}. |
| `storeWoreOut` | an object reaches its years; 1 / many | Your {item} wore out after {years} year. / Your {item} wore out after {years} years. |
| `storeYearlyCostsPaid` | year end, something was paid | You paid {amount} in yearly costs. |
| `storeLostRentedHome` | rent not paid | You couldn't pay the rent and had to leave your {item}. |
| `storeLostOwnedHome` | upkeep not paid | You couldn't pay the upkeep and had to sell your {item} for {amount}. |
| `storeLostMembership` | membership not paid | You couldn't pay for your {item}, so it was cancelled. |
| `storeLostObject` | an object's yearly cost not paid (the car) | You sold your {item} for {amount} because you couldn't pay its yearly cost. |
| `storeYearlyEffects` | year end, at least one effect counted | What you own made a difference this year: {effects}. |
| `storeNoYearlyEffects` | year end, something owned but no effect counted | What you own made no difference this year. |

- `{effects}` is the year's totals after the caps, as effect lines in lower case joined by commas: "work performance +7, 8 more free days, stress −3". Only effects that counted: no work performance in a year without a job.
- When moving home, the order is: old home sold or left, objects that didn't fit, new home.
- When a home is lost, `storeObjectsSoldWithHome` follows it, then `storeBackToFamilyHome`.

### Catalogue (JSON)

`nameWithArticle` is a new JSON field: "a", "some" or "a set of" can't be worked out from the name.

| `name` | `nameWithArticle` | `description` |
|:--|:--|:--|
| Rented room | a rented room | One room, a shared bathroom and your own shelf in the fridge. |
| Rented flat | a rented flat | A front door of your own, though the landlord has a key too. |
| Small flat | a small flat | Small, but yours. You can finally drill into the walls. |
| House | a house | Enough room for a gym, a garden and the boxes you never unpack. |
| Large house | a large house | So many rooms that looking for your keys counts as a walk. |
| Work clothes | some work clothes | Clean, ironed and with all their buttons. For now. |
| Laptop | a laptop | For work, for homework and for the forty tabs you never close. |
| Professional tools | a set of professional tools | Good ones, so you can stop borrowing everyone else's. |
| Car | a car | No more waiting for the bus, so more of the year is yours. |
| Home office | a home office | A desk, a good chair and a door you can close. |
| Picture books | some picture books | A bear, a train and a duck who can't sleep. Your first words are in here. |
| Desk and lamp | a desk and lamp | A place for homework that isn't the kitchen table. |
| Reference books | some reference books | Full of answers, and heavy enough to hold a door open. |
| Study room | a study room | Shelves, a big desk and nobody asking what's for dinner. |
| Bicycle | a bicycle | Two wheels, a bell and strong legs by the end of summer. |
| Good mattress | a good mattress | You spend a third of your life in bed. Your back will thank you. |
| Gym membership | a gym membership | Weights, a pool and a locker that sticks. |
| Proper kitchen | a proper kitchen | Room to cook real meals, and a lid for every pot. |
| Home gym | a home gym | Weights and a bench at home. Rain is no longer an excuse. |
| Garden | a garden | Tomatoes in summer, weeds all year and a quiet place to sit. |

## How to test

Automated: `flutter analyze`, `flutter test` (the store's engine has unit tests for every rule above).

By hand, in a new life (the debug screen can set money and age):

1. As a child with no money: the store shows four shelves; adult items are locked with "adult"; picture books say how much money is missing.
2. Set money, buy picture books: money goes down, a Store log line appears, the item shows as owned in the store and in My things.
3. At 18 with 20,000: rent the flat; buy the home office; try the home gym: it says it needs a house.
4. Advance a year: rent is charged, one log line for costs and one for effects; the life screen's money uses the country's symbol.
5. Buy a laptop, advance 5 years: it breaks with a log line and leaves My things.
6. Set money to 0 and advance a year: the flat is lost, the home office is sold, the log says so.
7. With 300,000 buy the house, then the home gym and garden; sell the house after some years: the amount follows the country's rate; the confirmation lists the gym and garden as sold.
8. Start a life in each country: same prices, different symbol; a home sold after 10 years is worth less in Japan and more in the UK.
9. Close and reopen the app mid-life: everything owned is still there.
10. Open a life saved before the store existed: it loads, nothing owned.

---

## Context for agents

- **Decisions by the founder (2026-12-22):** unlock by life stage now, by job and milestone later; yearly costs; electronics and cars break; homes resell by years owned and country; no loans or mortgages; purchases don't touch the soul's subjects; one catalogue, same prices, country currency symbols.
- **Decided by the team lead:** furniture lasts for life; objects sell at half price; no general cost of living; every number in the catalogue is a first guess to tune.
- **Saved state** lives in the life's free data map (`LifeState.lifeData`, key `store`), not in a new field of `life.dart`: the founder has uncommitted arcade mode changes to that file. Move it to a typed field once those land.
- **Events about store objects** are a later part: wait for the event stories work (branch `feature/event-stories`). Until then nothing here touches `assets/data/events*`, the event engine or the relationships code.
- **Country:** the life's country comes from its template (`templateId` → `LifeTemplate.country`). The rest of the game still loads the `default` country config.
- **Money so far:** before the store nothing cost money. Salaries are 16,000–55,000 a year at entry level, up to ×2.5 with promotions.
