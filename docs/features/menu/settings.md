---
type: feature
project: Alma
tags: [feature, project/alma]
status: needs-review
updated: 2026-12-22
---

# Settings

## Behavior

One small screen where the player changes how the game reads and feels, and clears their data. Settings belong to the device, not to a soul: they stay the same across souls and lives, and survive closing the game.

**Where it opens**

- From the main menu's **Settings** button.
- From inside a life: a cog in the life screen's top bar, between the store and the exit. Back returns to the life exactly as it was.

**What it holds**, in this order:

1. **Text size**: Small, Default or Large. Default is selected on first launch. The change applies at once to every screen of the game, including the life the player came from, and is kept.
2. **Haptics**: a placeholder. The row is visible but can't be changed and says it is coming soon. The game has no haptics yet.
3. **Debug button**: a switch, off on first launch. Off: the bug icon is hidden from every top bar in the game. On: it shows everywhere it shows today. The Settings screen itself never shows the bug icon.
4. **Delete all data**: only when Settings was opened from the main menu; inside a life the row is not shown. It asks for confirmation. Confirming deletes every soul and every life and locks every achievement in the Archive again. The settings themselves are kept. A short message confirms it, and the main menu no longer shows **Continue Soul**. Cancelling changes nothing.
5. **Version**: the game's version and build number, at the bottom, read only.

**Rules and edge cases**

- If a saved setting can't be read, the game starts with the defaults and never blocks.
- The app opens directly with the saved text size: no flash of the default size once settings have loaded.
- Saving and loading games is automatic and is not part of this screen (see Context).

## Copy

English, the only language of the game.

| Where | Text |
| :---- | :--- |
| Screen title | Settings |
| Group | Reading |
| Row | Text size |
| Options | Small · Default · Large |
| Group | Feel |
| Row | Haptics |
| Row detail | Coming soon |
| Group | Testing |
| Row | Debug button |
| Row detail | Shows the bug icon at the top of every screen. |
| Group | Data |
| Row | Delete all data |
| Row detail | Every soul, every life and the Archive. |
| Dialog title | Delete all data? |
| Dialog body | Every soul and every life will be gone, and the Archive will be locked again. This can't be undone. |
| Dialog buttons | Cancel · Delete |
| Message after deleting | All data deleted. |
| Message if deleting fails | The data could not be deleted. Try again. |
| Footer | Version {version} ({build}) |
| Life screen cog, tooltip and screen reader label | Settings |

## Design

Follows the screens the game already has (Obsidian and Ivory theme, the theme's colours, text styles, radius and spacing constants; no new colours or sizes).

- **Layout:** app bar with the back arrow and the title, then one scrolling column with the screen padding. Content is capped at `kMaxContentWidth` and centred on wide screens.
- **Groups:** a small muted group label (label style, `onSurfaceVariant`), then one card per group (`surfaceContainerHighest`, default radius) holding its rows. `kSpacing24` between groups.
- **Text size:** the row label on top, and below it a full-width segmented control with the three options. The selected one is filled.
- **Haptics:** label left, "Coming soon" in muted text right; the whole row at reduced emphasis, not tappable.
- **Debug button:** label and detail left, switch right. The whole row toggles it.
- **Delete all data:** label in the theme's error colour, detail in muted text; tapping the row opens the dialog. In the dialog, **Delete** uses the error colour, as the existing delete-soul dialog does.
- **Version:** centred muted small text under the last card.
- **Touch targets** at least 48 high. Every control has a label a screen reader can read; the disabled Haptics row is announced as disabled.
- **Large text:** rows wrap instead of clipping at the Large size.
- **Life screen cog:** `Icons.settings_outlined`, same size and colour as the store and exit icons, placed between them.

## How to test

1. Main menu → Settings: the five items show in order, Default text size selected, Debug button off, no bug icon anywhere in the game.
2. Choose Large: the text grows on this screen at once; go back, the main menu and other screens are larger too. Choose Small, then Default.
3. Choose Large, close and reopen the game: it opens with Large text and the control shows Large.
4. Turn Debug button on: the bug icon appears on the main menu, save slots, soul and life screens. Turn it off: gone again. The state survives a restart.
5. Haptics can't be changed and says Coming soon.
6. Start or continue a life, tap the cog: Settings opens without Delete all data. Change text size, go back: the life is unchanged (same year, money, time left) and the text has the new size.
7. With at least one soul and one unlocked achievement: main menu → Settings → Delete all data → Cancel: nothing changes. Again → Delete: the message shows, the main menu has no Continue Soul, the Archive shows everything locked, and text size and Debug button keep their values.
8. The version at the bottom matches `pubspec.yaml`.
9. Large text on a small phone: nothing clips or overflows on Settings.

---

## Context for agents

- **Storage:** settings are saved with `shared_preferences`, not in the Drift database, on purpose: no schema change, and they must survive "Delete all data".
- **Save and load are automatic:** the game saves after every action and year; "Continue Soul" is the load screen. The founder confirmed (2026-12-22) that no manual save, save points or export are wanted.
- **Not included on purpose:** reduce motion, sound, themes and languages (the game has one theme, one language and no sound). Haptics is a placeholder row until the game has haptics; when it does, the row becomes a real switch.
- **Debug button:** hidden by default so players never see a testing tool. The debug routes still exist; only the entry icon is hidden.
- **Delete all data is not offered inside a life:** deleting the life being played would leave the life screen without its data.
- **Text size** is applied once, at the app's root, so every screen follows it. Screens must not set their own text scale. The one exception is the life screen's bottom bar, capped at the normal scale because its five labels would break mid-word. It multiplies the device's own font size, never replaces it.
