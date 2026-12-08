# Remove Roofs On Hover

Point your mouse at a building and its roof is removed, so you can see inside it
and at what is inside it. Move the mouse away and the roof comes back.

## Using it

1. In the client options, set **Remove Roofs** to **Selectively**. This is a
   client option, not something this plugin can change for you, and it is what
   makes the client's Remove Roof system do anything at all.
2. Enable the plugin.
3. Put the mouse cursor over a building **that is close to your character**. Its
   roof is hidden while the cursor stays there.

Two things will look like the plugin is broken, and neither is:

- **The cursor is over a distant building.** Only buildings within 25 tiles of
  your character can be opened, so walk closer.
- **The Remove Roofs option is not `Selectively`.** The status line in the
  plugin's settings window says so, and the client console logs it once.

Hovering over open ground, a wall, or anything without a roof above it changes
nothing, so you can move the cursor around freely.

## Settings

The plugin's settings cog opens a small window:

| Control | What it does |
| --- | --- |
| **Remove roofs while hovering** | On by default. Unchecking it clears the current roof removal straight away. |
| **Extra tiles around the cursor** | 0 to 5, default 1. A roof group sometimes needs more than one coordinate before it hides, so the default registers the cursor tile plus a one-tile ring. Raise it if a stubborn roof refuses to budge; 0 registers only the exact tile. |
| Status line | Reports what is happening right now: the tile being used, the cursor being outside the game window, nothing of the world under the cursor, the cursor being too far away, or the client option not being set to Selectively. |

The window has no title of its own, since the client already heads it with the
plugin's name.

Both choices are remembered by the client's own per-plugin persistent store on your
device, so they are shared by every character played from that device and are not
shared between the beta and live clients.

## Why it works this way

The client already has a Remove Roof system built for exactly this: the upper
floors of a building belong to a group, and the whole group is hidden as soon as
the system is told to reveal any coordinate underneath it. The plugin therefore
never has to recognise buildings. It only keeps telling the system about the
tile under the cursor, and the engine works out which roof group lives there.

The API docs for `World.RemoveRoof` say the system already marks some coordinates
by default: the Player Character's own coordinate, and every coordinate between the
camera position and its focal target. So with `Remove Roofs` set to `Selectively`,
a player already has roofs taken away over and behind them, without any plugin. The
docs then say the functions below "allow plugins to add individual coordinates, and
coordinate ranges, to further extend which parts of the game world should be hidden
by this system" — extending an existing client feature is what this API exists for.

What the plugin adds is therefore reach, not a new kind of information: the same
roof groups the client already hides, hidden at a tile the player chose with their
cursor instead of at the player's own tile or the camera path. Nothing about the
building, its contents or its geometry is worked out by the plugin; the engine
decides which group lives above the tile, and the plugin only ever asks about one
tile at a time.

## The mod.io listing

Follows the [submission process](https://developer.runescape.com/rs/submission/process.html).
Everything below is what gets typed into the Mod.io form; the code and this README
are not visible to players or moderators.

### Fields

| Field | What to put |
| --- | --- |
| Plugin name | `Remove Roofs On Hover`. Must match the manifest's `name` exactly; 21 characters, plain ASCII. |
| Summary | `Point at a nearby building and its roof is taken away so you can see inside. Needs the client's own Remove Roofs option on Selectively.` - 135 characters, ASCII only, does not repeat the plugin name and does not start with "This plugin". |
| Homepage | The GitHub repository: `https://github.com/<your-username>/rs3-remove-roofs-on-hover-plugin`. |
| Plugin listing image | A real screenshot, 16:9, at least 512x288, `.png` only. Show the same building with and without its roof, and keep any text readable once it is scaled down to 112x63. Do not use a generated or stock image: the listing is checked for being misleading. |
| Profile URL | Leave as the default, which is the plugin name. |
| Allow comments | Yes, so a player can report a building whose roof will not budge. |
| Allow to be added to collections | Yes. |
| Allow dependents | No. Nothing depends on this plugin, and refusing keeps it deletable. `requiredDependencies` and `optionalDependencies` are empty in the manifest, which matches. |

### Description

Paste this whole block into the Description field. It contains the four required
sections: Email, Feedback and collaboration, EULA and Permissions, plus Data
protection case 1.

```text
## What it does

Point your mouse at a building that is close to your character and its roof is
taken away, so you can see inside the building and at what is inside it. Move the
cursor away and the roof comes back.

The plugin does not hide anything itself. It calls the client's own Remove Roof
system (`World.RemoveRoof.Add`) with the tile under the cursor. That system only
does anything at all while the client's built-in **Remove Roofs** graphics option
is set to **Selectively**, an option every player can turn on. With that option on,
the client already hides the roof groups above your own tile and along the camera's
line of sight by default, and the API documentation for these functions describes
them as the way for plugins to "further extend which parts of the game world should
be hidden by this system". The plugin widens the reach of that existing client
feature to the tile you point at. It does not add a new kind of information, and it
never works out anything about the building itself: the engine decides which roof
group lives above the tile.

Hovering over open ground, a wall, or anything with no roof above it changes
nothing, so you can move the cursor around freely.

## How to use it

1. In the client options, set **Remove Roofs** to **Selectively**. The plugin
   cannot change this for you and does not try to; it tells you when the option is
   not set correctly.
2. Enable the plugin.
3. Put the cursor over a building within 25 tiles of your character. Its roof is
   hidden while the cursor stays there.

Two things look like the plugin is broken, and neither is:

- The cursor is over a distant building. Only buildings within 25 tiles of your
  character can be opened, so walk closer.
- The **Remove Roofs** option is not set to **Selectively**. The plugin's status
  line says so, and the client console logs it once.

## Settings

The settings cog in the Manage Plugin window opens the plugin's window:

- **Remove roofs while hovering** - on by default. Unchecking it clears the current
  roof removal straight away.
- **Extra tiles around the cursor** - 0 to 5, default 1. Some roof groups need more
  than one coordinate before they hide, so the default registers the cursor tile
  plus a one-tile ring. Raise it if a roof refuses to budge; 0 registers only the
  exact tile.
- **Status line** - says what is happening right now: the tile being used, the
  cursor being outside the game window, nothing of the world under the cursor, the
  cursor being too far away, or the client option not being set to Selectively.

Both choices are remembered by the client's own per-plugin persistent store on your
device. They are shared by every character played from that device, and they are not
shared between the beta and live clients.

## What it does not do

- It does not send clicks, inputs or actions to the game, and it does not perform
  any action for the player. The player chooses which building to open with their
  cursor.
- It does not change any client option, including **Remove Roofs**. It only reads
  that option to decide whether to tell you that it needs changing.
- It does not move the camera, resize or detach click zones, or unhide interface
  components.
- It does not read or display any information about another player.
- It does not store anything about the game world between sessions.

## Email

The contact email address for this plugin is cartersheehan@gmail.com.

## Feedback and collaboration

Feedback about this plugin should be posted in its channel in the RuneScape Plugin
Portal discord (https://dsc.gg/rspp), or sent to the email address above. Anyone
wishing to collaborate on this plugin should raise it in the same place first.
Collaboration is welcome in principle, but this plugin is a single Lua file, so I
would rather review a proposal than merge separate forks of it.

## EULA

This Plugin uses software licensed by Jagex to the developer under the terms of the
Jagex End User Licence Agreement (EULA) found at
https://legal.jagex.com/docs/terms/eula (and all terms incorporated into it by
reference). The development and any use of the Plugin is at all times subject to the
Jagex EULA.

## Permissions

This plugin requests no permissions. It uses no HTTP, no chat, no tracking
identifier and no unique player identifier, so the `httpAccess`, `chatAccess` and
`trackingAccess` permissions are all unused and the manifest's `requiredPermissions`
and `optionalPermissions` are both empty.

## Data protection (case 1)

This plugin uses the following information: the position of the mouse cursor on the
screen, converted to the world coordinate under it, and your own character's
coordinate, which is used only to check that the hovered tile is within 25 tiles.
It also stores two settings, whether the plugin is on and a radius from 0 to 5.

This information is not transmitted outside of the plugin under any circumstances.
There is no HTTP, no chat, no analytics and no unique identifier read.

Game information is not stored by the plugin between sessions. Only the two settings
above are, and they are held in the client's own per-plugin persistent store on your
own device.
```

### Files

| Field | What to put |
| --- | --- |
| Platform | Windows, Linux and Mac, all three, excluding Source. |
| Version | `1.0.0`, matching the manifest. |
| Changelog | Paste the block below into the Changelog field. Empty is also accepted for a first version, but this tells players what they get. |
| File | `remove-roofs-on-hover-1-0-0.zip`, containing `main.lua` and `plugin.json` at the **top level** of the zip, not inside a folder. This README and `opencode.json` stay out. |

```text
Version 1.0.0 - first release.

Point the cursor at a building within 25 tiles of your character and its roof is
hidden, so you can see inside it. Move the cursor away and the roof comes back.
The plugin only extends the client's own Remove Roof system to the tile you
point at; it needs the client's Remove Roofs option set to Selectively, and
says so in its status line and once in the console when it is not.

Settings, under the cog in Manage Plugin: Remove roofs while hovering (on by
default), Extra tiles around the cursor, 0 to 5 (default 1, raise it if a roof
refuses to budge), and a status line reporting what is happening right now.
Both choices are remembered on your device.
```

### Tags

No permission tags are needed, since no permission is requested. Pick tags from the
hub's own categories so the plugin is findable by players searching for roof or
graphics tools.

## GitHub repository

The repository is `rs3-remove-roofs-on-hover-plugin`. It is the Homepage URL on the
Mod.io page, so the two descriptions have to agree with each other.

**About field** (171 characters, ASCII only):

```text
RS3 client plugin: hover a nearby building and its roof is hidden by the client's own Remove Roof system. One Lua file, no permissions, no custom resources. Version 1.0.0.
```

**Summary paragraph for the top of the repository README:**

```text
A RuneScape 3 client plugin, written in Lua, that lets you point at a building
near your character and have its roof taken away, so you can see inside it.

The plugin does not hide anything itself. It feeds the tile under your cursor to
the client's own Remove Roof system (`World.RemoveRoof.Add`), which is the
feature behind the client's built-in **Remove Roofs** graphics option. That
option has to be set to **Selectively** for anything to happen, and with it on
the client already hides the roof groups above your own tile and along the
camera's line of sight. The plugin extends that to whichever tile you point at,
within 25 tiles of your character, and nothing else: it never works out
anything about the building, never changes a client option, never sends an
action, and never reads anything about another player.

Settings live in the plugin's own window under the settings cog in Manage
Plugin: an on/off checkbox, a slider for 0 to 5 extra tiles around the cursor,
and a status line that says what is happening right now.

The whole plugin is one commented `main.lua` file plus its `plugin.json`
manifest. It requests no permissions, ships no images or sounds, and has no
dependencies.
```

Keep the repository README's own detail sections (how to test in the beta world,
the code notes) below that summary, and keep `opencode.json` out of the
repository: it is OpenCode's MCP config, not part of the plugin.

## Guidelines check

The plugin sits in the **Subject to review** category rather than the plainly
Allowed one: it extends player visibility, which is the nearest listed feature
("detached camera features that allow world interaction or extended player
visibility"). Approval is judged against the five criteria the guidelines list, so
they are answered here:

| The feature... | How this plugin sits |
| --- | --- |
| Automates or substitutes player decisions | No. The player aims the cursor at a building; the plugin reacts to that choice. It sends no clicks, no inputs and nothing to the server, and it never decides for the player which building to open. |
| Reduces intended gameplay challenge | It changes only what is drawn, through the client's own Remove Roof graphics system, and only while that system's option is set to `Selectively`. No game state is read or written, and no coordinate is registered that the player did not point at. |
| Creates unfair competitive advantages | The honest reading: taking a roof away can reveal someone standing inside a building who would otherwise be out of sight. The same is already true of the client's own `Selectively` option, which hides roofs above the player and along the camera-to-focal path by default, so the plugin widens the reach of an option every player has rather than adding a new kind of information. The 25-tile limit keeps it to the building you are standing next to, and the effect follows the cursor, so it is obvious what a player is doing. |
| Uses inaccessible or future-state information | No. The only inputs are the cursor position on screen and the player's own coordinate, both already visible. |
| Depends on plugins which themselves require review | No. `requiredDependencies` and `optionalDependencies` are empty. |

The review triggers that do not apply are worth stating too, so a moderator need
not check them: no permission is requested (`httpAccess` and `chatAccess` are
unused, and `requiredPermissions` and `optionalPermissions` are empty), no custom
images or sounds are shipped, no information about any other player is read, and
no interface component is unhidden or re-clickable — the settings window only
offers a checkbox, a slider and two lines of text.

## Code notes for moderators

- `main.lua` is the whole plugin; `plugin.json` is the manifest. No dependencies,
  no permissions, no custom images or sounds.
- Every 5th logic tick (about 10 a second) does work: `Mouse.GetPosition()` →
  `ScreenConvert.ScreenToCoordGrid(...)` → `World.RemoveRoof.Add` with one
  registration name, or `World.RemoveRoof.Remove` when there is nothing to do.
  Sitting still does not re-register the same range.
- `isNearPlayer` compares the hovered tile against `Player.GetEntity().coordGrid`
  as the larger of the two tile differences, against `MAX_HOVER_DISTANCE`.
- The plugin never writes to any client option. It reads
  `game.options.RemoveRoof.setting` only to decide whether to report that the
  option needs changing.
- The numeric value for "Selectively" is looked up by scanning
  `option.min..option.max` through `option:GetLabel(...)`, so no setting number
  is hardcoded. `option.hasLabels` is deliberately ignored: for this option it
  reports false on the current client while `GetLabel` still returns the wording,
  and trusting that flag used to leave the lookup empty, which in turn made the
  plugin report a mode such as `None` as though it were already correct.
- The label test is on the stem `selectiv`, not on a full word: the in-game
  option spells the mode `Selectively` while `GetLabel` hands back `Selective`
  for the same value. Matching only `selectively` never matched that label, which
  left the lookup empty and made the plugin refuse to work for a player who had
  already set the option correctly.
- If the value still cannot be pinned down, the wording of the current setting is
  compared instead, so an unknown mode is never reported as ready.
- Registered Remove Roof coordinates belong to the plugin and are dropped by the
  client when it unloads, so `PluginShutdown` only saves the two settings through
  `PersistentDB`.
- The two settings are held by the settings window's own components
  (`settingsCheck.value`, `radiusSlider.value`), which is where the logic tick
  reads them from; until that window has been opened the plugin's own defaults
  are used instead. `PluginShutdown` writes the components' current values back.
- Component creation is nil-checked throughout, and the settings layer is
  rebuilt from scratch on every `Event.SettingsLayerReady` because the client
  empties that layer before firing the event.

## Testing in the plugin beta world

Plugins need moderation before release, so development happens in the beta world.
Open the client console with `ALT` + the key beneath `esc`:

```
prf                                # rescan the plugins path
plist                              # list what was found
pon Remove Roofs On Hover          # enable it
prl Remove Roofs On Hover          # reload, for while editing
poff Remove Roofs On Hover         # disable, which runs PluginShutdown
```

`plist` reports the manifest's `name`, so the plugin is addressed as
`Remove Roofs On Hover`. Use `plugins_setpath <disk path>` if the folder being
scanned is not the right one. Console errors name the file, line and problem, and
the plugin's own `log(...)` lines appear there too.

## Submitting

Only `main.lua` and `plugin.json` go in the zip, named
`remove-roofs-on-hover-1-0-0.zip` after the manifest's `1.0.0` version. This
README, and anything else in the development folder, is excluded: the files you
submit are the files users download.

`plugin.json` carries the contact email taken from the sibling `RoofRemoval`
project in the same workspace. A real contact email is a legal requirement for
submission, so check that one is the right address before the plugin goes
anywhere.
