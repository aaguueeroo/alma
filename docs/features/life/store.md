---
type: feature
project: Alma
tags: [feature, project/alma]
status: needs-review
updated: 2026-12-23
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
- **Health declines N% slower:** of whatever physical and mental health the year end takes away (age, conditions, habits, stress), N% is given back. Gains are untouched. Total cap 40%.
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

In this order:

1. **Yearly costs**, before education, work and health are worked out: the home first, then the rest in the order bought. Each one you can pay is paid. One you can't pay is lost: a rented home is left (its home objects are sold), an owned home is sold at its current value (its home objects are sold), a membership is cancelled, an object with a yearly cost (the car) is sold. Money from something sold this way counts for the costs that come after it the same year. The log says what was paid in total and each thing that was lost.
2. **Effects** are applied as above. One log line sums up what your things did. In a year when nothing you own had an effect, there is no line.
3. **Wear**, last, once the new year has started: an object that has given its effect for all its years breaks, is removed, and the log says so. An object that lasts 5 years counts at 5 year ends.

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

## Design

**Who and when:** someone between two years of a life, phone in one hand, who has some money and wants to know: what can I get, what does it do for me, can I afford it. Phone, portrait, one theme. The store looks like the life tabs: dark cards, ivory text, no pictures, no colour per shelf.

### Flow

```
Life ──store icon──▶ Store ──tap an item──▶ Item ──Buy / Rent / Sign Up──▶ Confirm (dialog)
                       │                                                      │ done
                       │◀───── back on the same shelf, message at the bottom ─┘
                       └──My Things──▶ My Things ──Sell / Move Out / Cancel──▶ Confirm (dialog) ──▶ My Things
```

Store, item and My Things are full screens, so there is room for large text and the money is never covered by another screen. Only confirmations are dialogs, as elsewhere in the game. Routes: `/life/store`, `/life/store/item/:itemId`, `/life/store/my-things`.

**The same on the three screens:**

- App bar with the standard back arrow that Flutter adds (it already has its screen reader label) and the title. Keep `DebugAppBarButton` as today on the store screen.
- **Money bar** fixed under the app bar, never scrolls away: wallet icon (`account_balance_wallet_outlined`, as on the life screen) and `storeMoney` in `titleMedium`, on `surface`, with an `outlineVariant` line below. It changes as soon as something is bought or sold.
- Content scrolls with `kPaddingScreen`; 8 between cards, 24 between groups.
- **Bottom bar** in the Scaffold's `bottomNavigationBar` slot: `kPaddingAll16` and `SafeArea`. A message at the bottom has its own place above it, between the content and the button.

### Store screen

**Purpose:** see what there is and what is within reach.

```
[←  Store]
[wallet  You have $3,200]                       fixed
[Home] [Work] [Study] [Health]                  fixed, chips, scroll sideways
[Laptop                               $1,500]   card
[Work performance +3 • Study performance +2 ]
[Professional tools                   $3,000]   card, locked
[Work performance +4                        ]
[lock  Unlocks as an adult                  ]
...
[My Things]                                     fixed at the bottom, OutlinedButton, full width
```

- **Shelves:** one at a time, chosen with chips that look like `RelationFilterChipsWidget` (`FilterChip` with its check mark, in a sideways scrolling row, no fixed height). One is always selected; tapping it again does nothing. The store opens on the first shelf with an item the life stage has unlocked, so a child starts on Study and not on a shelf where everything is locked. The chosen shelf and its scroll position are kept while the store is open. Changing shelf starts at the top.
- **Order in a shelf:** the catalogue's order, always. Items don't move when they are bought or unlocked.
- **Item card** (`StoreItemTileWidget`, a theme `Card` with `InkWell`, padding 16, whole card tappable, at least 48 high):
  1. Name (`titleMedium`) on the left; cost (`labelLarge`) on the right: the price or, without one, `storeAmountPerYear`. If both don't fit on one line, the cost goes under the name (`Wrap`, `spaceBetween`).
  2. Effects (`bodySmall`), joined with " • " as on the job card.
  3. The status line, only when there is one: 16 px icon and text (`bodySmall`).

The description and the rest are on the item's screen.

| State | Card | Name | Cost | Status line |
|:--|:--|:--|:--|:--|
| Can be bought | filled, as every card | `onSurface` | `onSurface` | none |
| Not enough money | filled | `onSurface` | `onSurfaceVariant` | wallet icon and the money reason, `onSurfaceVariant` |
| Needs a home, or more spaces | filled | `onSurface` | `onSurfaceVariant` | `home_outlined` and the reason, `onSurfaceVariant` |
| Locked by life stage | not filled: `surface` with a 1 px `outlineVariant` border | `onSurfaceVariant` | `onSurfaceVariant` | `lock_outline` and the stage reason, `onSurfaceVariant` |
| Owned, living here, member | filled | `onSurface` | `onSurfaceVariant` | `check_circle_outline` and the status, both in `secondary` (gold) |

Every state opens the item's screen: what is locked is worth reading about. Never use the 38% opacity of disabled tiles here, because the texts have to be read.

### Item screen

**Purpose:** decide whether it's worth it. The app bar's title stays `store`; the item's name is in the content, where it can wrap.

```
[←  Store]
[wallet  You have $19,500]                fixed
Car                                       headlineSmall, header
Object                                    labelMedium
No more waiting for the bus, so more…     narrativeBodyLarge

[Price                          $18,000]  card with facts
[Yearly cost              $1,200 a year]
[Lasts                         10 years]

[Each year                             ]  card with effects
[8 more free days                      ]
[You get the extra days from next year.]

[Buy]                                     fixed at the bottom
```

- **Facts card:** one `StoreFactRowWidget` per fact that applies, in this order: price, rent / upkeep / yearly cost, lasts, spaces. Label `bodyMedium` in `onSurfaceVariant` on the left, value `bodyMedium` in `onSurface` on the right; the value goes under the label when they don't fit. A home has `storeSpacesHint` under its spaces (`bodySmall`). A home object that requires a kind of home always shows `storeNeedsHomeKind` under its spaces, also when you can buy it.
- **Effects card:** `storeEffectsLabel` (`titleSmall`), one effect per line (`bodyMedium`), then `storeEffectNotAdded` when it applies and the hint (`bodySmall`). An expired effect shows `storeEffectExpired`. No green or red: the number and its sign say it. No card when the item has no effects.
- **Bottom bar,** one of these:
  - *Can be bought:* `ElevatedButton`, full width: `storeBuy`, `storeRent` or `storeSignUp`. Opens the confirmation.
  - *Can't be bought:* no button. In its place, a panel with the same icon and reason as the card (`StoreItemStatusWidget`: `surfaceContainerHighest`, radius 12, padding 16, `bodyMedium` in `onSurface`). A greyed-out button would say no without saying why.
  - *Already yours:* the same panel with the status in gold and, under it, an `OutlinedButton` `storeMyThings`, where it can be sold or cancelled. Coming from here, back returns to the item.

### Confirmations

All use one dialog, `StoreConfirmDialogWidget`, built on `AlertDialog`:

```
┌──────────────────────────────────┐
│ Move into a rented flat?         │ ┐
│ The rent is $9,000, paid at…     │ │ scrolls as one,
│ Your house will be sold for…     │ │ with a scrollbar
│ These don't fit in the new home… │ │ when it doesn't fit
│  • Home gym: $6,000              │ │
│  • Garden: $4,500                │ │
│ These move with you: study room. │ │
│                                  │ │
│ You'll have $301,500 left.       │ ┘
│              [Stay]  [Move Home] │   always visible
└──────────────────────────────────┘
```

- **Always-visible buttons:** the title goes inside the scrolling content, as its first line (`titleLarge`, marked as a header), and is also passed as `semanticLabel`. Then a long title at a large text size never squeezes the rest. The content is a `Scrollbar` with `thumbVisibility: true` around a `SingleChildScrollView`, sharing a controller: the bar only shows when something is hidden, and tells the player there is more to read before confirming. The buttons are the dialog's `actions`, outside the scroll.
- **Content:** the lines of the Copy section in their order, `bodyMedium`, 12 between them. Sold objects are bullet rows like the log's (4 px dot, 8 between rows), and wrap. The last line (`storeMoneyAfter`, `storeLeaveTotal`) stands apart: 16 above it, `titleMedium`.
- **Buttons:** `TextButton`, dismiss first and confirm last, as in the game's other dialogs. The confirm text is in `secondary` with weight 600. If they don't fit side by side they stack with the confirm button on top (`actionsOverflowDirection: VerticalDirection.up`), 8 apart. Don't use the theme's `error` for Sell: as text it is too dark to read (3:1).
- **Behaviour:** tapping outside or going back means no. The confirm button closes the dialog before anything else, so two quick taps can't buy twice.

Moving out of or selling a home uses the same dialog with its own lines.

### My Things

**Purpose:** see what you have, what it does and what it costs to keep, and let go of it.

```
[←  My Things]
[wallet  You have $3,200]                 fixed
Total yearly cost: $9,600                 titleMedium

Home                                      section title, header
[Rented flat                           ]  card
[▪▫  1 of 2 spaces used, 1 free        ]
[Stress −2                             ]
[Rent                    $9,000 a year ]
[                           [Move Out] ]

Objects
[Laptop                                ]  card
[Work performance +3 • Study perfor…   ]
[3 years left                          ]
[Sells for $450                 [Sell] ]

Memberships
[Gym membership                        ]  card
[Physical health +1 • Health declines… ]
[Yearly cost               $600 a year ]
[                  [Cancel Membership] ]
```

- **Total** first: `storeTotalYearlyCost` or `storeNoYearlyCosts`.
- **Section titles** like `LogPreviewSection`'s (`titleMedium`, weight 600). A section with nothing in it isn't shown, except Home.
- **Owned card** (`OwnedItemCardWidget`, one for the three sections): name (`titleMedium`), effects (`bodySmall`, wrapping, never cut), then only the lines that apply: spaces, spaces taken (`storeTakesSpaces`), rent / upkeep / yearly cost (`StoreFactRowWidget`), years left. The last row has `storeSellsFor` on the left and the button on the right, so the amount is next to the action; the button goes under it when they don't fit. The card itself isn't tappable.
- **Button:** `OutlinedButton` as wide as its text, with `minimumSize` 88 × 48 (the theme's fills the width).
- **Spaces** (`HomeSpacesWidget`): one 12 px square per space, 4 apart, radius 2, wrapping onto more lines if a mod has many. Used ones are filled with `secondary`; free ones only have a 1 px `onSurfaceVariant` border. The text (`storeSpacesUsed`) always goes under them and the squares are hidden from the screen reader.
- **Family home:** the Home card shows `storeFamilyHome`, `storeFamilyHomeDescription` and no button.
- **Order:** objects and memberships in the order bought.
- **Empty** (no objects or memberships): the Home card, whatever the home is, then a message panel with `storeMyThingsEmpty`, and `storeGoToStore` as an `OutlinedButton` under it, which goes back to the shelves (closing the item's screen if you came from it).

### After buying, selling or cancelling

- After buying, renting or signing up, the player is back on the shelf they were on: the item now says it's theirs, the money bar has the new amount, and a message at the bottom (`StoreMessageWidget`) shows the log line. After selling, leaving or cancelling, they stay in My Things and the card is gone.
- When an action writes several log lines, the message shows only its main one: the new home when moving, "sold" or "moved out" when leaving a home. The dialog has just explained the rest, and the log keeps every line.
- The message has no button and lasts 6 seconds. A new one replaces the one showing. It has its own place under the content, which gets shorter meanwhile, so it covers neither the content nor the bottom bar. It goes when the player leaves the screen or a dialog opens.
- No sounds, confetti or number animations.

### Empty, loading, error, closed

- **Loading:** load the catalogue with the life, so the store opens already filled. If it isn't ready, `LoadingWidget` under the money bar, with no chips or bottom bar until the items are there.
- **Error:** `storeLoadError` centred, with an `OutlinedButton` `retry` under it. The money bar stays.
- **Closed** (event waiting, or after death): the same layout with `storeClosedEvent` or `storeClosedDeath` and no button. No shelves or My Things. The item and My Things screens return to it if the store closes while they are open.
- **Empty shelf** (mods): the message panel with `storeShelfEmpty`; the chips stay.
- **Message panel:** the log's empty message box (`_EmptyLogMessage` in `log_preview_section.dart`), taken out into `lib/ui/shared/empty_message_widget.dart` and used in both places.

### Log type

- New value `store` in `LogCategory`. Its filter, `storeLogFilter`, goes after Social and before Event: All, Life, Education, Work, Health, Social, **Store**, Event. The areas of life stay together and events close the row.
- It needs no colour or icon: no log type has one, and lines are told apart by the filter.
- Store lines show in the life log and not in the logs of the Work, Education and Health tabs.

### Accessibility

- **Text size:** nothing has a fixed height, a maximum number of lines or an ellipsis. Everything grows and wraps up to 200%, also at 320 px wide. Only the content scrolls; the money bar, chips and bottom bar are kept to a line or a button each so there is room left for it.
- **Touch:** every button and chip is at least 48 × 48, including what surrounds the chip. Buttons are 8 or more apart.
- **Contrast:** use only the pairs named here, all 4.5:1 or more: `onSurface` 11:1, `secondary` 6:1 and `onSurfaceVariant` 4.9:1 on a card. `outline`, `outlineVariant` and `error` are never used for text.
- **Never only colour:** each state has its icon and its text; a selected chip has its check mark.
- **Screen reader:**
  - An item card is one button read with `storeItemSemantics`; everything inside it is hidden from the reader, including icons. The locked panel on the item's screen reads `storeItemLocked` before the reason.
  - Buttons in My Things read `storeSellSemantics`, `storeCancelSemantics` or `storeMoveOutSemantics`. Each fact row is read as one, label and value.
  - Section titles, the item's name and the dialog's title are headers. The wallet and status icons are hidden from the reader.
  - The message announces the result by itself; don't announce the money bar too.
- **Motion:** only the platform's own transitions.

### Changes to existing screens

- **Life screen:** the store icon stays where it is. Only the currency symbol changes.
- **Life summary** (`life_summary_screen.dart`) **and past life** (`past_life_detail_screen.dart`): the Store filter in the log.
- **Log dialog** (`log_preview_section.dart`): its chips sit in a row 40 px high, which cuts large text and is under the 48 px of a comfortable touch. Use a sideways scrolling `Row` without a fixed height, as in `RelationFilterChipsWidget`.

### Widgets

Screens in `lib/ui/life/store/`: `store_screen.dart` (replaces `store_placeholder_screen.dart`, which is deleted), `store_item_screen.dart`, `my_things_screen.dart`.

New, one per file, in `lib/ui/life/store/widgets/`:

| Widget | What it is |
|:--|:--|
| `StoreMoneyBarWidget` | fixed money line |
| `StoreShelfChipsWidget` | the four shelves |
| `StoreItemTileWidget` | item card on a shelf, with its states |
| `StoreStatusLineWidget` | icon and reason or status, used by the card and the panel |
| `StoreItemStatusWidget` | panel in place of the button on the item's screen |
| `StoreFactRowWidget` | label and value |
| `StoreEffectsCardWidget` | "Each year" card |
| `StoreConfirmDialogWidget` | every confirmation |
| `StoreMessageWidget` | what was just bought or let go |
| `StoreMessageHostWidget` | keeps that message for one screen |
| `OwnedItemCardWidget` | card in My Things |
| `HomeSpacesWidget` | squares and text for the spaces |

Shared: `EmptyMessageWidget` (moved, above). Reused: `LoadingWidget`, `DebugAppBarButton`, the theme's `Card`, buttons and dialog, `spacing.dart` and `sizing.dart`. `ActionTileWidget`, `LifeActionTileWidget` and `SectionCardWidget` are the model for the look but aren't reused: the first two are built around a cost in days and grey out what is disabled, and the third around a percentage. No new colours, text styles or other tokens.

## Screens

![The store's Home shelf](store-screens/01-store-shelf.png)
![An item's screen](store-screens/02-item.png)
![The confirmation before buying](store-screens/03-buy-confirmation.png)
![The confirmation before moving home, with what gets sold](store-screens/04-move-home-confirmation.png)
![My Things](store-screens/05-my-things.png)
![The life log with the Store filter](store-screens/06-log-store-filter.png)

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

Design checks:

1. As a child the store opens on Study; as an adult, on Home. Items keep their place after buying one.
2. See every state of an item: can be bought, not enough money, needs a home, locked, owned. Each has its text and icon, opens its screen, and shows the reason there instead of a button.
3. On the smallest phone (320 px wide) with text at 200%: nothing is cut on the store, an item, My Things and the log filters; prices and buttons move under their text when they don't fit.
4. In the same conditions, move from a house with several home objects to a rented flat: the text scrolls with a visible scrollbar, both buttons are visible all the time, and the title can be scrolled away.
5. The money is visible on the store, the item and My Things while scrolling, and changes at once after buying and selling. The message at the bottom doesn't cover a button.
6. Tap a confirm button twice quickly: it is bought once.
7. With the screen reader: an item is read as one (name, cost, status), every Sell button says what it sells, and the result of buying is read aloud.

---

## Context for agents

- **Decisions by the founder (2026-12-22):** unlock by life stage now, by job and milestone later; yearly costs; electronics and cars break; homes resell by years owned and country; no loans or mortgages; purchases don't touch the soul's subjects; one catalogue, same prices, country currency symbols.
- **Decided by the team lead:** furniture lasts for life; objects sell at half price; no general cost of living; every number in the catalogue is a first guess to tune.
- **Saved state** lives in the life's free data map (`LifeState.lifeData`, key `store`), not in a new field of `life.dart`: the founder has uncommitted arcade mode changes to that file. Move it to a typed field once those land.
- **Events about store objects** are a later part: wait for the event stories work (branch `feature/event-stories`). Until then nothing here touches `assets/data/events*`, the event engine or the relationships code.
- **Design, what must not change:** confirmations keep their title inside the scroll and their buttons outside it, or large text hides the buttons. Items that can't be bought stay readable and tappable. The store's messages take their own place in the page: a `SnackBar` covers the last card and follows the player to other screens. The theme's elevated and outlined buttons ask for the full width, so a button beside a text needs its own `minimumSize`.
- **Country:** the life's country comes from its template (`templateId` → `LifeTemplate.country`). The rest of the game still loads the `default` country config.
- **Money so far:** before the store nothing cost money. Salaries are 16,000–55,000 a year at entry level, up to ×2.5 with promotions.
- **Effects are never stored:** the work, education and time engines ask the store's engine for the totals each year, from what is owned at that moment. That is why the store's year end starts before theirs, and why things wear out only once the new year has started (the free days are used last). The health given back, and the log line that sums up the year, come right after the health engine: only then is it known what was lost.
