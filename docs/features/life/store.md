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
- The catalogue is the same in every country and so are the prices (salaries are the same in every country). Only the currency symbol changes: Japan ¥, Brazil R$, UK £, anything else $. The money shown on the life screen uses the same symbol.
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

"A house" means House or Large house. The gym membership and the home gym don't add up: only the stronger "declines slower" of the two counts (same `exclusiveGroup`), though both can be owned.

### Effects

Every effect is shown in numbers on the item before buying. Effects of everything owned add up, within caps set in JSON.

- **Work performance +N:** added to the performance each job's year-end review uses (promotion, being let go). The stored performance doesn't change. Cap +12.
- **Study performance +N:** the same for the year-end grade of the programme you are enrolled in. Cap +12. An item can have an age limit for its effect (picture books).
- **More free days:** added to the days you can spend at the start of each year, the year after buying. Cap 15.
- **Physical / mental +N, stress −N:** applied once at the end of each year, before the year's health is worked out.
- **Health declines N% slower:** reduces the yearly natural decline of health by age. Total cap 40%.
- Effects start counting at the first year end after the purchase.

### Buying

- You can buy when: the item's stage is reached, you don't own it already, you have the price (a rented home or membership needs its first year's cost in hand, which is charged at the end of the year, not at signing), and for a home object, your home is of the right kind and has enough free spaces.
- When you can't buy, the item says why: the stage, the money missing, "needs a home with N free spaces", "needs a house", or "owned".
- Buying asks for confirmation, takes the price at once, takes no time from the year, and writes a line in the log.
- **Moving home:** taking a new home replaces the old one. An owned old home is sold at its current value (below) and the money counts towards the new one. Home objects move with you if the new home is of the right kind and has the spaces; the ones that don't fit are sold. The confirmation says exactly what will be sold and for how much.
- You can leave a home without taking another (back to no spaces): same rules, every home object is sold.

### Selling and cancelling

- **Objects** sell for half the price paid. Objects that wear out sell for half the price times the share of their life that is left. A broken object is worth nothing.
- **Owned homes** sell for the price paid, changed by the country's yearly rate for each full year owned, minus a 5% selling cost: Japan −2% a year (never under 40% of the price), Brazil +3%, UK +4%, elsewhere +2%. So a home sold at once loses 5%, and over the years it gains in the UK and Brazil and loses in Japan.
- **Rented homes and memberships** are cancelled for nothing.
- Selling asks for confirmation, shows the amount, and writes a line in the log.

### Each year end

In this order, before education, work and health are worked out:

1. **Wear:** an object that has reached its years breaks, is removed, and the log says so.
2. **Yearly costs:** the home first, then the rest in the order bought. Each one you can pay is paid. One you can't pay is lost: a rented home is left (its home objects are sold), an owned home is sold at its current value (its home objects are sold), a membership is cancelled, a car is sold. The log says what was paid in total and each thing that was lost.
3. **Effects** are applied as above. One log line a year sums up what your things did, only if something was owned.

### My things

A view of what you own: the home with its used and free spaces, each object with its effects, its yearly cost and the years it has left, and the total yearly cost. Selling and cancelling happen here.

### Log

A new log type, **Store**, with its own filter like the other types. Lines: bought, sold, moved in, left a home, cancelled, broke, yearly costs paid, lost for not paying, yearly effects.

### Edges

- The store can't be used while an event is waiting for an answer, or after death.
- Old saves open with nothing owned.
- Nothing in the store is random.
- Money never goes below zero through the store.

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
