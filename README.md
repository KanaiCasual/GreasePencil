# GreasePencil for DCS World

Draw on your canopy with a grease pencil, like Heatblur's F-14 and F-4E pencil, in jets that don't have one: the F-16C, the F-15E and the F/A-18C.

- The ink sits on the glass itself: the canopy frame and anything in front of the glass hides it
- It stays put as you move your head, zoom or lean, on a flat screen and in VR
- It rides with the canopy when you open it, shows from outside views, and dims at night
- Multiplayer: your jet's crew share it. Pilot and WSO see each other's ink, with nothing to set up and no ports to open
- **IC-safe:** everything lives in `Saved Games\DCS`; no DCS file is changed

**Latest release:** see [Releases](../../releases). What changed: the [changelog](CHANGELOG.md).

## Install

Download the zip from [Releases](../../releases) and extract it into `C:\Users\<you>\Saved Games\DCS\`. It holds:

- `Mods\tech\GreasePencil\`: the mod
- `Scripts\Hooks\GreasePencil.lua`: the hook that runs it

After that, the mod keeps itself up to date (see Updates).

## Use

Sit in the cockpit of a supported jet and press **RCtrl+G**. To bind it to something else: **Options > Controls > (your aircraft) > Grease Pencil > Grease Pencil - Open / Close**. Any key, mouse button, or HOTAS button or hat works, with modifiers. Binding another key doesn't take RCtrl+G off it: clear RCtrl+G in that row too if you don't want it.

The pencil's panel appears in front of you, fixed in the cockpit like a kneeboard. Drag it by its grip (the six dots beside ×) or its title to put it somewhere else. Rest on a button to see its name. Flying a two-seat jet alone, the panel follows you when you switch seats.

![The panel](images/panel.png) ![The panel with the colour picker open](images/panel_picker.png)

| On the panel | What it does |
|---|---|
| Colour swatches | Pick the colour (and switch back to the pencil) |
| Colour wheel | Open or close the colour picker, with your own colour in hand |
| Colour picker | Hold and drag on the field (saturation, brightness) and the rainbow bar (hue) to mix any colour |
| Pencil, Eraser | Pick what the left button does |
| Size slider | Drag for the size of the tool in hand. The mouse wheel changes it too |
| Undo | Take the last stroke off |
| Bin | Take all your strokes off (in multiplayer, your crewmate's stay) |
| Grip (six dots) | Hold and drag to move the panel |
| × | Close the pencil |

| While the pencil is open | What it does |
|---|---|
| Left button | Draw, or erase with the eraser. Clicks the panel's buttons, and drags the panel |
| Right button | Erase, whichever tool you have |
| Wheel | Make the tool in hand bigger or smaller; while you hold the right button, the eraser |
| `Esc` | Close the pencil (DCS's menu stays shut) |

On a flat screen the mouse cursor is the pencil. In VR the mouse moves the pencil, starting where you're looking.

Your colour, tool and sizes are remembered between flights. Your ink lasts for the flight, in that jet: a new mission, another module or another jet starts with a clean canopy.

## Settings

**Options > Special > GreasePencil > GreasePencil on.** Untick it and the mod does nothing: no ink or panel, its binding ignored, no crew sharing. It takes effect straight away, in flight too, and your ink is kept for when you tick it again.

`Saved Games\DCS\Config\GreasePencil.ini` (written the first time the mod runs) sets the panel's colours, the ink's brightness at night, the pencil's speed in VR, and crew sharing.

## Updates

As DCS starts, the mod checks this page for a newer release. If there is one, a window in the main menu says so (never over a mission):

- **Update now** downloads and installs it. Restart DCS to use it.
- **Release page** opens its page here, to install it yourself.
- **Skip** doesn't ask about that version again.
- **Remind later** asks next time DCS starts.

Nothing about you is sent.

## Supported aircraft

- F-16C
- F-15E (either seat)
- F/A-18C (the canopy behind the windscreen frame; not the windscreen itself)

## Crew sharing

In multiplayer, everyone aboard one jet shares its canopy's ink: what the pilot draws, the WSO sees on the same glass, and the other way round. Erasing is shared too. Undo and the bin take off only your own strokes; your crewmate's stay.

- **On a server with the mod installed**, the ink goes through the server itself (TCP port 33312, opened by the server's admin, as for SRS).
- **On any other server**, it goes through a relay on Cloudflare, over a secure WebSocket (port 443, like a web page).

Only your jet's unit number and seat, its type and the strokes are sent, and nothing at all in single player. `crew_sharing=0` in `GreasePencil.ini` turns it off.

## Problems

Search `Saved Games\DCS\Logs\dcs.log` for `GREASEPENCIL`. `loaded <version>: GreasePencil on; ...` means the mod is in; the lines after it say what it's doing.
