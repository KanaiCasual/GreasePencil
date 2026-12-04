# GreasePencil for DCS World

Draw on your canopy with a grease pencil, like Heatblur's F-14 and F-4E pencil, in jets that don't have one: the F-16C, the F-15E and the F/A-18C.

The ink sits on the glass itself. It's drawn into DCS's own picture with the camera and depth buffer DCS rendered that frame with, so:

- the canopy frame, the HUD frame and anything else in front of the glass hides it
- it stays put on the glass as you move your head, zoom or lean, on a flat screen and in VR (into each eye)
- it rides with the canopy when you open it
- you can see it on your own jet from outside views too
- it dims at night
- in multiplayer, your jet's crew share it: pilot and WSO see each other's ink (see Crew sharing)

**IC-safe:** everything lives in `Saved Games\DCS`, and no DCS file is changed.

## Install

Copy into `C:\Users\<you>\Saved Games\DCS\`:

- `Mods\tech\GreasePencil\`: the DLL that draws (`bin`), the canopies it knows (`canopy`), its controls entry (`controls.lua`), its settings page (`Options`) and its update check (`update.lua`, `Sounds`)
- `Scripts\Hooks\GreasePencil.lua`: the hook that loads the DLL and feeds it your jet and camera

## Use

Sit in the cockpit of a supported jet.

### The binding

The pencil has one command in DCS's controls: **Options > Controls > F-16C (or F-15E, F-15E_WSO, F/A-18C) > Grease Pencil > Grease Pencil - Open / Close**. It's on **RCtrl+G** by default. Bind it to a key, mouse button, or HOTAS button or hat, with modifiers, the same way you bind anything else. The F-15E's two seats have a controls profile each, and the pencil takes the binding from either. Binding another key doesn't take RCtrl+G off it: clear RCtrl+G in the command's row too if you don't want it.

The command is added in memory when DCS reads the aircraft's controls. No DCS file is changed, and DCS itself does nothing with it. The DLL reads your binding in the background, as DCS does: keys and mouse buttons from Windows' key state, joysticks with DirectInput. (Not the keyboard and mouse through DirectInput: that goes through Raw Input, which Windows lets a program register only once, and DCS reads its mouse that way. Taking it stopped DCS's free camera.) Which keys and buttons that is comes from the files DCS saves your controls in when you press OK (`Config\Input\<aircraft>\`, in Saved Games), read as DCS's own controls code reads them. The hook checks them every second, so a change you make in Controls, in a mission too, takes effect without a restart.

DCS's controls live in the main menu's Lua state, not in the hooks' state. The DLL watches Lua's `lua_pcall`. When DCS calls into a state that has its controls module loaded, and no Lua is running in that state, the DLL runs `Mods\tech\GreasePencil\controls.lua` there to add the command. Your bindings used to be read from that state too, but a change saved in a mission never reached the pencil that way, so they're read from the saved files instead.

### The panel

When you open the pencil, its panel appears in front of you, a little below where you were looking. It stays fixed in the cockpit, like a kneeboard, so you can look around and draw anywhere on the glass. To move it, hold the left button on its grip (the six dots beside ×), its title or anywhere between its buttons, and drag. It stays where you put it, closed and opened again, until the flight ends. Flying a two-seat jet alone and switching seats, the panel goes with you: in front of you in the other seat, or where you last put it in that seat.

Rest the pencil on a button for half a second and its name shows above it; moving on to the next one shows that one's at once. Buttons give a little as you press them.

![The panel](docs/panel.png) ![The panel with the colour picker open](docs/panel_picker.png)

| On the panel | What it does |
|---|---|
| Colour swatches | Pick the colour (and switch back to the pencil) |
| Colour wheel (the last swatch) | Open or close the colour picker, with your own colour in hand. The middle of the wheel shows your own colour |
| Colour picker: the field | Hold and drag: saturation left to right, brightness bottom to top. It keeps following while held, off the field too |
| Colour picker: the rainbow bar | Hold and drag: the hue |
| Pencil, Eraser | Pick what the left button does (one segmented control: the one in use is blue). While you hold the right button to erase, it shows the eraser |
| Size slider | Hold and drag: the size of the tool in hand, thinnest at the left. The thumb grows with it and shows the colour. The mouse wheel changes it too |
| Undo | Take the last stroke off |
| Bin | Take all your strokes off (in multiplayer, your crewmate's stay) |
| Grip (six dots) | Hold and drag to move the panel |
| × | Close the pencil |

### The mouse

| While the pencil is open | What it does |
|---|---|
| Left button | Draw, or erase with the eraser. Clicks the panel's buttons, and drags the panel |
| Right button | Erase, whichever tool you have |
| Wheel | Make the tool in hand bigger or smaller; while you hold the right button, the eraser. The pencil's line and the eraser each keep their own size |
| `Esc` | Close the pencil. DCS doesn't see it, so its menu stays shut. Press it again for the menu |

While the pencil is open, the left and right buttons, the wheel and `Esc` go to the pencil, not to DCS. When you close it, they work in DCS as normal again. Windows' low-level hooks keep them from DCS. They're set only while the pencil is open, and taken off as it closes, so they can't hold up your mouse anywhere else (outside views included). A button's release is kept from DCS only if its press was: the click that brings DCS back to the front after Alt+Tab lands while another window is in front, so it goes through, and so must its release, or Windows would hold the button down and the pencil would draw on its own. Windows drops such a hook without a word when it's slow to answer, which can happen in a busy game. So the hooks run at top priority, and they're set again when Windows' key state shows input they missed.

- **Flat screen:** the mouse cursor is the pencil.
- **VR:** the mouse moves the pencil. It starts where you're looking. The pencil listens to the mouse and your binding whichever window has the focus, as DCS does in VR.

Where the pencil points, a cursor shows on the glass: a ring the size of the tool in hand, four ticks round it and a dot, outlined so it shows against sky and cockpit alike. It's drawn over everything, so it's never lost behind the canopy frame. Off the glass, the ticks still show where the pencil points, greyed. On the panel, it's a ring and a dot.

The pencil keeps off the glass's edges and the frames between its panes (the F-15E's bow between the seats): within 8 mm of one, past half the line's width, it doesn't draw, and its cursor shows greyed as off the glass. However fast you move the mouse, a line never crosses off the glass: where the way from its last point to the pencil leaves the glass, or runs that close to an edge, the line ends and a new one starts where the pencil is. The eraser works right up to the edges.

The ink looks like grease pencil: see-through wax with a fine grain, and a faint soft shadow round each line.

The colour picker opens below the buttons; the rest of the panel stays where it is. Your own colour is any colour you set there, kept as hue, saturation and brightness; the line, the cursor and the size dot take it straight away, and `colour picked: #RRGGBB (...)` goes into `dcs.log` when you let go. A swatch puts its colour in hand; opening the picker with the wheel puts yours back.

Your colour (a swatch's, or your own), tool, both sizes and whether the colour picker is open are kept in `Saved Games\DCS\Config\GreasePencil\pencil.ini`. Your ink lasts for the flight, in that jet: a new mission, another module, or another jet of the same type (another slot, or RAlt+J) starts with a clean canopy.

## Settings

**Options > Special > GreasePencil** has **GreasePencil on**. Untick it and the mod does nothing: no ink or panel drawn, its binding ignored, no crew sharing, none of DCS's draws looked at (its detours in Direct3D just pass through). It takes effect straight away, in flight too, and your ink is kept: tick it again and it's back. The page shows the version installed at the top right.

`Saved Games\DCS\Config\GreasePencil.ini` is written with the defaults the first time the mod runs. In it you can set:

- the colours on the panel (up to 8)
- how bright the ink is at night
- how far the pencil keeps off the glass's edges (`edge_mm` under `[ink]`, 8 by default; add it to a settings file from an older version)
- in VR, how fast the mouse moves the pencil
- under `[multiplayer]`: crew sharing on or off (`crew_sharing`), and on a server, its relay's port (`relay_port`, 33312 by default)

Restart the mission after you change it.

## Updates

As DCS starts, the mod asks GitHub for the latest release of [KanaiCasual/GreasePencil](https://github.com/KanaiCasual/GreasePencil). If it's newer than the one installed, DCS's own message window says so in the main menu (never over a mission), with a chime:

- **Update now**: the mod downloads it and puts it in place of this one, for DCS's next start. Only the mod's own files are written; your settings are left alone.
- **Release page**: its page on GitHub, in your browser.
- **Skip \<version\>**: not asked about that version again (`Saved Games\DCS\Config\GreasePencil update.lua`; delete it to be asked).
- **Remind later**: asked again next time DCS starts.

While the release repository is private, GitHub answers the check with 404 and nothing is shown (`dcs.log` says so). It works once the repository is public.

## Supported aircraft

| Aircraft | Canopy file |
|---|---|
| F-16C | `canopy\F-16C_50.gpc` |
| F-15E | `canopy\F-15ESE.gpc` |
| F/A-18C | `canopy\FA-18C_hornet.gpc` |

The F-15E's canopy is one shell over both seats; it slides aft and up a few centimetres before it swings up on its hinge at the back, and the ink goes with it. Swung fully open, the glass ahead of you rises over a metre: ink you drew straight ahead ends up nearly overhead from the front seat (about 70° up from the back), out of the forward view; look up to see it. The pencil works from either seat: it measures your head from the nearer seat's eye point, and `head from the eye point` in the status line says which (`the front seat` or `the back seat`).

The F/A-18C's canopy is the glass behind the windscreen's frame: overhead and to the sides. The windscreen ahead of it is a separate, fixed piece, and the pencil doesn't draw on it. The canopy slides about 2 cm aft and up, then swings up 33° on its hinge at the back.

## Crew sharing

In multiplayer, everyone aboard one jet shares its canopy's ink: what the pilot draws, the WSO sees on the same glass, and the other way round. Erasing is shared too. Undo and the bin (Clear) take off only your own strokes, even where the other seat's eraser has cut them; your crewmate's stay. Nobody needs to set anything up or open a port.

The ink goes through a relay:

- **The server's own**, if the server has the mod installed (the same files, in its Saved Games). It runs inside DCS on the server and listens on TCP port 33312 (`relay_port` in its `GreasePencil.ini`). The server's admin opens that port in its firewall, as for SRS. Players find it at the server's own address, as SRS's auto-connect does. A server on another port says so in chat to each player who joins (`GreasePencil Running on <port>`), and the mod picks that up.

  33312 is clear of what else a server machine usually runs: DCS (10308 on), LotATC (10310, 11310), SRS (5002 on), Olympus (3000, 3001, 4000, 4512), DCS-gRPC (50051), Tacview (42673, 42674) and the WebGUI (8088). On a machine with several DCS servers, give each its own `relay_port` (33312, 33313, ...) in its own Saved Games folder's `GreasePencil.ini`, and open each. A player only ever joins the relay of the server they're on: they send a hash of the mission's name, and a relay running another mission turns them away (HTTP 409), so they fall back to the Cloudflare relay rather than share ink with a jet on another server. A settings file written by an earlier version still says `relay_port=10312`; change it to move to the new port.
- **The Cloudflare relay**, for servers without the mod. The mod connects out to it over a secure WebSocket (port 443, like a web page), into a room for that server and mission.

The relay gets your jet's unit number and seat, its type, and the strokes. It keeps a jet's ink while someone's aboard and forgets it when the last of the crew leaves. Nothing else is sent, and nothing at all in single player. `crew_sharing=0` in `GreasePencil.ini` turns it off.

Others with the mod don't see your ink from outside your jet (see Not yet).

## Checking it works

Search `Saved Games\DCS\Logs\dcs.log` for `GREASEPENCIL`:

- `loaded 0.3: GreasePencil on; ...` means the DLL is in (0.3 is the version, from `entry.lua`). `off (Options > Special): ...` and `on (Options > Special)` when you untick or tick it; the status line starts `GreasePencil OFF in Options > Special` while it's off.
- `update check: asking GitHub (this is 0.3)`, then `update check: 0.3 is the latest`, `... is out (this is 0.3), shown in the main menu`, or why it couldn't ask (`no release found (the server answered 404: ...)` while the release repository is private).
- `Controls entries: waiting for DCS's controls` appears at startup. When the mission starts, `Controls entries added under Grease Pencil` should follow. If the entry couldn't be added, the line says why, and only RCtrl+G works.
- `canopy for F-16C_50 loaded` appears when you get into a supported jet, followed by `N binding(s) for F-16C_50 from Options > Controls: toggle RCtrl+G; toggle JOY_BTN5 (stick name)...`, listing what opens and closes the pencil (`none` if nothing does), and again whenever you save new ones. If it says `the default key` instead, your saved controls haven't been read yet.
- `pencil opened: its panel 0.33 m in front of you` (or `where you left it`) and `pencil closed` each time. `seat 1 to seat 2: the panel goes with you` when you switch seats (`, where you left it in that seat` if you'd moved it there).
- `Open / Close pressed, but ...` says why a press was ignored: DCS's window not in front (flat screen), or your head too far from the seat's eye point (more than 0.8 m: an outside view, say), with the distance.
- `the picture is drawn N simulation frame(s) behind Lua`: DCS's simulation runs ahead of the camera Lua reads, so at speed the jet Lua reads is metres ahead. The DLL finds your head's place in the jet from the camera and the jet some frames back. One frame back is the default. Above 60 m/s in the cockpit, it measures which lag puts your head on the seat, as SonicBoom3D does, and this line says when that changes. When Lua's steps come unevenly, the lag that keeps your head where it was is taken instead.
- `pencil opened, but the hook hasn't sent your jet and head lately` means the DLL heard you but has nothing to place the panel by.
- About 10 seconds into a mission, then every 2 minutes (every 10 seconds with **Advanced logging** on), a status line shows (among others):
  - `pencil open, panel shown` or `pencil closed`.
  - `views drawn N`: pictures the ink went into. This should climb while you're in the cockpit.
  - `not yours N`: views from a camera that isn't your head, such as a targeting pod. Nothing is drawn into those.
  - `missed N`: views whose camera wasn't found. This should stay at 0.
  - `DCS's passes N (N with depth, N views)`: DCS's render passes the DLL saw end, those with a picture and a depth buffer bound, and the views among them (each picture the pencil can draw into, once a frame). With no views while you're in the cockpit, the pencil has nowhere to draw: turn on Advanced logging, fly, and the `a picture ...` lines say why.
  - `the hook's last N ms ago`: how fresh your jet and head are. Above 1000 ms, the pencil can't open.
  - `Open / Close bindings N (M not usable), joysticks N of M found`: what the DLL acts on. A joystick that isn't found is unplugged, or DirectInput can't open it.
  - `keys read N presses, mouse N clicks`: what the DLL reads your binding and the pencil's buttons from. N should climb as you type and click.
  - `Windows hooks N events, set again N times`: the hooks that keep the pencil's input from DCS, and how often Windows dropped them.
  - `Controls entries in N of M Lua states with DCS's controls`.
  - `head from the eye point x y z (the jet N simulation frame(s) back)`: your head's offset from where the canopy file puts the pilot's eye, in metres (forward, up, right). In the default cockpit view this should be within a few centimetres, parked or flying.
  - `its cost per frame (N frames): render thread X ms (Present, views; worst, over 5 ms N), Lua hook X ms, GPU X ms (worst)`: the time the pencil itself took, averaged per frame since the last status line. The render thread's is its code at Present and in each view; the GPU's is timed with Direct3D's timestamps around what it draws, only with Advanced logging on (`GPU not timed (Advanced logging off)` otherwise). A frame where it took over 5 ms of the render thread is also logged on its own, as `slow frame: ...`.
  - `VR eyes N mm apart`: in VR, how far apart DCS draws your eyes. Each eye's picture gets the ink as that eye sees it.
  - `locked to the airframe (DCS drew the glass N times and the jet N times by N anchors, its placement copied N, sbPositions stride N; held through N brief slips; last X cm, Y deg from the hook's reckoning)`: the ink, cursor and panel are placed where DCS itself draws the canopy glass, or the jet it's on (see How it works, step 6). The brief slips are frames where DCS drew the airframe a simulation step off its camera, which the lock rides out. `NOT locked to the airframe (...)` means they're placed from the hook's reckoning instead, and the counts say why: neither the glass nor an anchor seen drawn, no placements buffer or uniforms found at its draw, the shader failing to compile, or DCS's placement too far from the reckoning (the last distance and angle).
- `locked to the airframe: ...` and `unlocked from the airframe: ... 3 frames running ...` are logged when that changes.
- The status line's `views of yours from outside N`: views whose camera isn't your head's (an outside camera, the map) your ink was drawn into, placed where DCS drew your jet that frame.
- `crew sharing: connected to this server's relay at <address>:<port>` (or `to the Cloudflare relay`), `aboard unit N (seat S)`: in multiplayer, where your jet's ink is shared. `crew sharing: no relay (this server's: why; the fallback: why); trying again in N s` and `crew sharing: lost ...; connecting again` say when it isn't. On a server, `crew sharing: this server's relay is listening on TCP port N` (or why it can't). The status line has `crew sharing on ..., unit N, K aboard when joined` (or `not connected (...)`, or `off (single player)`), and on a server `serving crews on port N`.
- `lock check parted, frame N: X m (forward F, up U, right R), Y deg; the jet moved M m that frame; DCS's matrix from a draw of N indices (the glass / an anchor) recorded in frame P`: the first 40 read-backs that disagreed with the reckoning while locked. The gap is in the jet's axes. Straight ahead by about a whole number of frames' travel means DCS drew the airframe a step or so off its camera; sideways or far off, another draw with the same index count (another jet of the same type, say). A frame recorded other than the one checked means the copy came from another frame's draws.
- `anchor of N indices dropped: it turned off the jet (X cm, Y deg off DCS's glass, twice running), a part that moves on it; K anchors left`: one of the census's anchors turned out to be a part that moves (the gear, a door), seen as it moved. It isn't used again in that jet; with none left, `looking for more`, and the next census line says which it took.
- `canopy moved A to B (as far as C) in T s (N frames): placed by DCS's glass N, by the anchors N, by the reckoning N; DCS's glass off the reckoning by at most X cm, Y deg, the anchors' X cm, Y deg`: once the canopy's been still for 30 frames after moving. What placed the ink each frame while it moved, and how far each copy of DCS's placement was from the pencil's reckoning (the glass's own copy follows DCS's animation; the anchors' use the canopy argument the hook read). A census follows, of what's drawn with the canopy where it stopped.
- `Direct3D's method table changed: slot N (Method) now module+offset, was module+offset (followed)`: Direct3D swaps the functions in its context's method table back and forth at runtime. Each new function in a slot the DLL follows gets a detour of its own, so DCS's calls through it aren't missed. Each function is logged the first time it shows up in its slot (up to 40), not each time Direct3D swaps back to it; `Direct3D slots changed N` in the status line counts every change.
- Wherever the log names a place in code (`module+offset`), Windows' own modules are named alone (`d3d11.dll+0x...`, `dxgi.dll+0x...`). Any other, another mod, an overlay or a proxy DLL next to `DCS.exe`, is named by its full path, then what its file says it is when it says: `D:\DCS World\bin\DINPUT8.dll+0x5200 [Product 1.2.3.4, Company]`. That names the program behind a hook in the lines below.
- `the pencil's detour of OMSetRenderTargets at d3d11.dll+0x... (slot 33) undone by another program: its code starts 40 53 55 ... (detoured again)`: another program on the PC wrote back the first bytes of a Direct3D function the DLL had detoured (an unhook), or put a jump of its own there that doesn't lead on to it. DCS's calls would pass the pencil by from then on: no pass seen, nothing drawn. Each detoured function, Present's own among them (`the pencil's detour of Present at dxgi.dll+0x...`), is checked at every Present and detoured again (`, jumping to module+offset`: where the other program's jump goes, detoured there). `detours undone and redone N` in the status line counts them.
- `N of the hook's frames with no Present seen (since frame F): the detours checked from the hook, R redone; Present at dxgi.dll+0x... led to ...`: the hook's frames kept coming while the DLL saw no Present (everything it does at Present stops then: the pencil doesn't open, nothing's drawn, and the checks above aren't done there). Every 10 such frames the detours are checked from the hook instead, Present's among them. Logged the first 5 times; R is how many were redone, and where Present's code led shows whose it was.
- `DCS drew N times a frame, 3 frames running, with no render targets set through the pencil (...). Probed through OMSetRenderTargets (slot 33, module+offset, leading to ...): ...`: DCS drawing without the DLL seeing it set a target, which it does every frame. A call is sent through the method table as DCS makes them: `not reached: the call passed the pencil by` (something took the detour out of the way), `reached: DCS sets its targets some other way`, or `reached, but taken for a call inside another`. Logged at most 5 times.
- `deferred contexts' draws: DrawIndexed d3d11.dll+0x... (followed); ...`: DCS records its draws on deferred contexts, on its own threads, and plays them back on the main one. Those are other Direct3D functions than the main context's, and are detoured too. `(the immediate's)` means they're the same functions on this machine.
- With **Advanced logging** on: `a picture to draw into: W x H format F xS samples, its depth W x H format F xS samples` for each kind of DCS's 8-bit pictures with a depth buffer the pencil draws into, and `a picture turned away, why: ...` for each kind it won't, the first time each is seen since the last canopy loaded (`no camera of DCS's found for it`, `its depth multisampled otherwise`, `its depth not 32-bit`, `its depth another size`, `its camera another shape (a mirror)`). `a picture to draw into, placed by the camera it began with` or `..., placed by its HDR pass's camera` means DCS uploaded another camera (a mirror's) before the picture's pass ended, as it does with MSAA on, and the pencil used the view's own instead. The formats are DXGI's numbers (28 is 8-bit RGBA, 19 a 32-bit depth with stencil, 44 a 24-bit one). A UI pass with a 24-bit depth and the menus' passes before a mission's camera are turned away on every PC.
- With **Advanced logging** on, a **pass trace**: about 10 seconds after a canopy loads (and 2 seconds after Advanced logging is ticked), every render pass of two frames, `pass N: into <picture>, depth <picture>; latest camera aspect A, N frame(s) old, at its start ...; its last draw read t0 <picture> ...`, each picture as `#id WxH format F xS` (the id tells the same picture apart through the frame), followed by `  -> ...` with what the pencil made of it (`a view's HDR picture: its depth and camera kept`, `a picture to draw into`, or why it turned it away). That's how DCS builds a frame on that PC, MSAA and upscaling included, in a few dozen lines.
- `census of DCS's draws, frame N: ...`: after you get into a jet (every 600 frames, 5 times, or up to 20 until anchors are found), one frame's draws are counted (how many were recorded on deferred contexts too, and how many had the glass's index count), and every model draw's placement read back. The line lists the vertex-shader constant buffers bound where the placements are (slot, length, whole or a range of a bigger buffer, and at how many draws), then the draws placed nearest where the pencil reckons the glass is: index count, first index, instances, the placements buffer's stride, and how far and how turned from the reckoning. `anchored to DCS's draws placed as the jet itself, of N (xV, X cm, Y deg), N (...) indices` names the two anchors kept, with how many times each was drawn that frame (see How it works, step 6).

## How it works

1. **Canopy file.** `tools\extract_canopy.py` reads the canopy glass from the aircraft's cockpit model (`.edm`) in the DCS install, placing it through the model's nodes as EDM-Importer's `edm_math` composes them. It writes a `.gpc` file with:
   - the glass, as a mesh
   - the canopy's hinge, as keyframes on the cockpit argument that opens it (and its slide, if it slides as it opens)
   - where the cockpit sits in the jet (the first seat's `CockpitLocalPoint` from `Views.lua`)
   - each seat's eye point
2. **Drawing.** The pencil casts a ray from your eye through the cursor and finds where it meets that mesh. Each stroke is a list of points on the glass, stored in the canopy's own coordinates, so the ink moves with the canopy when it opens.
3. **Hook.** Every simulation frame, the hook sends the DLL your jet's position, attitude and camera. The DLL keeps your head's place in the jet.
4. **DLL.** The DLL (`src\`) watches the camera constants DCS uploads to the GPU and the render passes it runs. Before DCS moves on from each finished 8-bit view picture (the screen's, or each VR eye's), the DLL draws the strokes into it, depth-tested against DCS's own depth buffer. Each picture is placed by the latest camera; when that's another's (with MSAA on, DCS renders its mirrors between a view's HDR pass and its 8-bit picture), by the camera its pass began with, or the one its view's HDR pass drew with that frame. The strokes go first into two pictures of the DLL's own, coverage (MAXed, so a stroke's overlapping pieces don't darken the see-through wax) and colour, then over DCS's picture with their shadow.
5. **Placing it.** DCS draws each picture from a camera a fraction of a simulation step off the one Lua reads, which at speed is metres. So the jet isn't placed from where Lua says it is. It's placed from the camera DCS drew that picture with: your head (its place in the jet from the hook's frames), less the eye's offset from your head in VR. The two eyes' offsets come from DCS's two cameras in the same frame. The jet's attitude is taken for that same moment: where the picture's head falls on your head's track through the hook's frames gives the moment, and the attitude is blended between the frames either side (or run on past the newest). Rolling at 180°/s, the jet turns a degree or more in that fraction of a step, which would swing the cockpit, the ink and the panel round your head by centimetres. That keeps the ink still on the glass at any speed, maneuvering too, in both eyes.
6. **Locked to the airframe.** The reckoning above comes from Lua, whose timing is uneven, so the ink can still jitter in a hard maneuver. DCS's model shader takes each part's placement from a buffer of matrices on the GPU (`sbPositions`, at the draw's `posStructOffset`, in its 304-byte `def_uniforms`: a buffer of its own, or a range of a bigger one, 512 bytes as Direct3D rounds it). DCS draws the F-15E's and the F/A-18C's canopy glass on its own every frame, but seldom the F-16C's (its cockpit's parts are drawn merged); every frame, though, it draws the external model, whose root parts are placed as the jet itself. The census finds those (big draws placed where the reckoning puts the jet, within 2 cm and 0.2°: a part with a place of its own a few centimetres off isn't one) and keeps two by index count as anchors, one to spare: those drawn in the most views that frame, then the biggest. A part that moves on the jet is placed as the jet too while it's at rest, though: the F/A-18C's census took one of its gear's parts, retracted, and lowering the gear turned it 101° off the jet. So each read-back of an anchor's copy is checked: against the glass's own copy that frame (with the canopy still, the same to the millimetre for a true anchor; off by 5 cm or 0.5°), or with no glass drawn against the reckoning (turned 3° or more: DCS can draw the airframe metres along its path, but not turned). Off twice running, it's dropped for that jet, and a census looks for another when none's left. At the glass's own draw (found by its index count) the DLL copies the matrix on the GPU into a buffer of its own; at an anchor's, into another, times the canopy's jet-to-glass at the argument the hook read. Each copy's tagged with the draw and the frame that recorded it. Its shaders place what's on the glass (the ink and cursor), and the panel with the canopy still, by the glass's own copy when it's that frame's, as DCS drew the glass however the canopy's moving, else by the anchors'; the panel, in the jet, by the anchors' first while the canopy moves, since their jet-to-glass and its inverse cancel at the same argument. The hook's argument can be a step or so off the one DCS drew with: while the canopy moved, placing the ink by the anchors left it trailing the glass. If neither copy's that frame's (in a hitch, DCS can play the frame's copies back after the pencil's view), that view's placed by the reckoning instead of last frame's matrix (a frame's travel back). In the frame's first view, the copies are also copied out, read back a frame or two later and the one placed by checked against the reckoning: within 0.5 m and 10° three frames running, the lock's used; apart three frames running, it's dropped. DCS now and then draws the airframe a simulation step off its camera for a frame (a metre or two along the flight path, at the same angle), most often as it moves its world's origin on; the lock holds through that. The copy's taken in the view, not at Present: by Present, DCS may have played back the next frame's first passes (the jet's shadows among them), and the copy would be a frame ahead, metres off at speed. Where the pencil points is found from that read-back too: on a flat screen, the mouse's ray from the camera and glass as DCS drew them that frame (which hardly change against each other in a frame or two), and in VR, from your head as that placement puts it.
7. **Crew sharing.** In multiplayer the hook hands the DLL your slot (`unit_seat`), the server's address (`net.get_server_host()`) and the mission's name, once a second; on a server it also starts the relay, and its own mission's name tells the relay which players are its own. The DLL's connection runs on threads of its own (WinHTTP WebSockets): first `ws://<server>:33312/greasepencil?m=<the first 16 hex digits of the mission name's SHA-256>` (a relay on another mission answers 409), then, if nothing there answers, `wss://<Cloudflare relay>/greasepencil/<room>`, the room a SHA-256 of the server's address and the mission's name. Strokes keep the canopy's own frame, so they're the same on every PC with the same canopy file. Each has an id (a random number for your flight, then a count). At each Present, what's come from the relay is applied, then what's changed here since is sent, at most every 100 ms: strokes gone (erased, undone, cleared) and strokes new (finished, or the pieces the eraser left). The protocol, JSON text frames:
   - you to the relay: `{"t":"hello","v":1,"unit":"1234","seat":2,"type":"F-15ESE"}`, `{"t":"add","stroke":{"id":"<16 hex>","rgba":<u32>,"w":<metres>,"by":"<8 hex>","pts":"<base64 float32s, x y z nx ny nz per point>"}}`, `{"t":"del","ids":[...]}` (Clear sends your strokes' ids), `{"t":"ping"}`. `"by"` is whose stroke it is (the flight's random number its ids start with; the pieces the eraser leaves keep it); a stroke without it is taken for its id's. 0.4.3 and before send `{"t":"wipe"}` for Clear: the relay empties the unit's ink, and 0.4.4 on takes it as that crewmate's strokes gone and sends its own again.
   - for the jets around (the relays carry these; the DLL doesn't send them yet, see Not yet): `{"t":"pos","type":"F-15ESE","time":<DCS model time, s>,"p":[x,y,z],"v":[vx,vy,vz],"hpb":[h,p,b],"arg":<canopy argument>}`, a jet in DCS's world (metres, m/s, radians), passed on with its `"unit"` to everyone aboard another unit and not kept; `{"t":"watch","units":["5678",...]}`, the other units whose ink a connection gets from then on (it replaces the last; kept across hellos, less the unit it joins).
   - the relay to you: `{"t":"welcome","v":1,"relay":"server"|"cloudflare"}` first, then `{"t":"state","unit":...,"members":N,"strokes":[...]}` for a hello, and the others aboard's add, del and wipe (with `"unit"`), never your own back; `{"t":"pong"}`. Other jets' pos (with their `"unit"`); for each unit new to your watch set, `{"t":"seen","unit":...,"strokes":[...]}` (`[]` for one nobody's aboard), then its crew's add, del and wipe as its crew gets them, and a wipe when its last member leaves.
   - a unit's ink is cleared when someone joins it with nobody else aboard (a fresh jet), and forgotten when its last member leaves; 2000 strokes and 64 members a unit; 16 units watched and 4 pos a second a connection (the rest dropped); frames over 256 KiB close the connection (1009). On joining, strokes you have that the relay hasn't are sent.
   - after 60 s sending nothing, the DLL sends a ping. Cloudflare kept connections open with nothing sent either way for the 20 minutes measured, so the ping doesn't hold the link: it's how a dead one (a dropped network, a router's expired mapping) gets noticed, its send failing, and the DLL connects again. That's one message a minute per idle player: the Cloudflare relay answers it without waking, and bills it as 1/20 of a request.
8. **Your jet among others, and from outside.** Another jet of your type is drawn with the same parts as your anchors, so an anchor's draw is copied only within 6 m of where your jet is reckoned (your jet from the hook's camera, put on the camera DCS is recording with, so DCS moving its origin doesn't matter). A view whose camera isn't the hook's (an outside camera, the map) gets your ink placed only by the anchors' copy of that frame, and not drawn at all without one; in a view from outside, 5 cm more depth is allowed than in the cockpit (the external model's glass is a little off the cockpit's).

The panel (`panel.cpp`) is a mesh of quads in the jet's frame, rebuilt at each Present. Its shapes are worked out per pixel by `psUi`, each quad carrying its shape's half size, corner radius and ring width: rounded rectangles and circles with a one-pixel anti-aliased edge however near or far the panel is, rings, soft shadows, the colour picker's field and hue bar in exact HSV, and the hue ring of the colour wheel. Icons (Segoe Fluent Icons, or Segoe MDL2 Assets on Windows 10) and the words of the title and tooltips are drawn into a small atlas with GDI as the DLL starts.

The DCS render integration (`dcs_view.cpp`) is ported from [SonicBoom3D](https://github.com/KanaiCasual/SonicBoom3D). It uses MinHook detours instead of patching Direct3D's method tables, so it runs alongside SonicBoom3D without either one calling back into itself. Direct3D swaps the functions in its context's method table back and forth at runtime (two sets of its own, some slots at a time). So at each Present the DLL checks the slots it follows and detours any function new to a slot, each with a detour of its own that calls on to its own original. A call that passes through two of its detours is followed once. DCS records most of its draws on deferred contexts, whose methods are other functions again: a deferred context of the DLL's own shows where they are, and their draw functions are detoured too. The glass's copy then runs on DCS's recording thread, in its command list, so it plays back in order with the draw.

## Adding an aircraft

1. Clone [EDM-Importer](https://github.com/Mikkaell-Filipe/EDM-Importer) into `third_party\EDM-Importer`. It isn't committed.
2. Find the canopy glass render node in the cockpit `.edm`. Look for material names containing `canopy` or `glass`.
3. Add the aircraft to `AIRCRAFT` in `tools\extract_canopy.py`, and to `AIRCRAFT` in `Mods\tech\GreasePencil\controls.lua` (its unit type, and its controls' profiles: the keys and folders of its `entry.lua`'s `InputProfiles`).
4. Run `python tools\extract_canopy.py <type> --plot canopy.png` (it reads `Views.lua` with lupa: `pip install lupa`).
5. Check the plot: the closed glass should arch over the eye points with its lower edges well below them (down to the sills), and the open canopy should swing the right way.
6. Fly it: the ink should sit on the glass (in VR, at the glass's depth), right down to its lower edges. `head from the eye point` in `dcs.log` should be within a few tens of centimetres; in VR it's wherever you sit.

## Build and test

- `build.bat` builds `Mods\tech\GreasePencil\bin\GreasePencil.dll` with Visual Studio 2022. It then runs `build\harness.exe`, which drives the DLL the way DCS does and checks the pixels. The DLL reads none of the machine's own keyboard, mouse or joysticks under it, and sets no Windows hooks, so using the PC while it runs can't upset a check:
  - the F-15E's and the F/A-18C's canopy files load: closed, slid and swung part-way, and fully open, where their cockpit models put them
  - the line falls under the cursor and is the right width
  - it's hidden behind the canopy bow
  - with MSAA x2 (DCS's pictures and depth multisampled) and a mirror's camera uploaded between the view's HDR pass and its 8-bit picture: the line drawn where it was, still hidden behind the bow
  - it stays on the glass as you turn your head, fly on and bank
  - parked, with Lua's camera a couple of millimetres off the picture's, your head swung fast each way: every picture is drawn, none taken as another camera's
  - it's drawn into VR eye pictures
  - it isn't drawn into other cameras
  - it moves up as the canopy opens
  - locked, the canopy opening with DCS's glass drawn a step ahead of the argument the hook reads: the ink where DCS drew the glass, the panel and the cursor put, the movement logged
  - erase, undo, save and load work
  - RCtrl+G (through the bindings, as DCS's Controls hand them over) opens the pencil and its panel and closes them; so do a mouse button bound to Open / Close, and Esc
  - the panel's buttons: undo, picking a colour, the eraser tool, and close
  - the size slider: held and dragged past its right end, the pencil at its widest (25 mm); past its left, its thinnest (1 mm); with the eraser picked, the eraser's size alone (60 mm); nothing drawn
  - a single pilot in the F-15E switching seats with the pencil open: the panel in front of them in the back seat as it was in the front; moved there, where they left it when they're back, the front seat's in front
  - the right button held to erase with the pencil in hand: the panel shows the eraser in hand; let go, the pencil
  - the mouse hook, the pencil open: the click bringing DCS to the front (pressed with another window in front) gets through, press and release; a press in DCS is kept, and so is its release with DCS behind by then
  - Advanced logging: off by default, nothing about DCS's pictures in the log; ticked, the picture drawn into logged, and a pass trace with the view's HDR pass kept and its picture drawn into
  - the colour picker: the wheel opens it below the tools (the rest of the panel where it was) with your own colour in hand; held on its hue bar and dragged, then off it, the hue follows (green), the rest unchanged; held on its field and dragged off past its corner, full saturation and value; the panel not moved and nothing drawn while picking; a line then drawn is that green; the wheel puts it away again
  - the wheel sizes the pencil and the eraser each on its own
  - the glass's edges: looking down at the F-16's canopy rail, a line swept fast down past the edge stops short of it (the pencil keeps 8 mm off it, past half the line's width); the F-15E's two panes, scanned along the top of the canopy, have the frame between them as an edge, and a line from one pane to the other ends at the frame while one along a pane runs on
  - the wax is see-through, with its shadow round it, one even layer where a stroke's pieces overlap
  - the cursor shows off the glass too
  - the panel moves when held by its handle, and stays put
  - in VR, each eye sees the ink as that eye would
  - in flight, the ink stays put with DCS's camera up to 2 m off the one Lua reads
  - maneuvering (rolling at 180°/s, pulling and turning), the ink, the panel and the cursor stay put, by the hook's reckoning
  - locked to the airframe (DCS's glass draw emulated, with its placements buffer and uniforms at slots of their own): maneuvering with the hook's bank 1.5° off each way frame by frame, the ink, the panel and the cursor stay put
  - a census of the draws finds the glass's draw where it's reckoned to be
  - the glass never drawn, three parts of the external model drawn as the jet and a bigger one 4.7 cm off it: the census anchors to the two biggest of the three, still locked, the ink, the panel and the cursor stay put
  - the next frame's shadows (the anchors, 5 m on) played back before Present: the lock holds, the ink, the panel and the cursor stay put
  - DCS's airframe a step off its camera for a frame now and then: the lock holds through it; off three frames running, it's dropped, then taken again
  - a hitch: a frame's copy played back after its view's ink: that frame placed by the reckoning, the lock held, the stale copy not checked
  - the glass drawn on a deferred context and played back, as DCS records its draws, its `def_uniforms` a range of a bigger buffer: followed there, still locked, the ink, the panel and the cursor stay put
  - Direct3D's DrawIndexed swapped for another function (one that draws through DrawIndexedInstancedIndirect, where the index count can't be seen): followed there, still locked, the ink, the panel and the cursor stay put
  - another program undoes the detour of OMSetRenderTargets (its first bytes written back as they were): redone at the next Present, DCS's view seen again from the next frame
  - another program puts a jump of its own on Present over the pencil's detour, to a function that doesn't lead on to it (as a DINPUT8.dll next to DCS.exe did on one PC): noticed from the hook's frames (10 with no Present), that function detoured, the frames seen again and the pencil opens; the log names it by its full path and its product, version and company
  - the gear lowered with the pencil open, one of the anchors a gear part (placed as the jet while retracted) turning 90° off it: the ink and the panel stay put, and it's dropped as an anchor; a door opening with no glass drawn, the other anchor turning off: dropped too, another found, the ink and the panel back where they were
  - an outside camera near the cockpit doesn't open the pencil or upset the lag
  - another jet of the same type, and a new mission, start with a clean canopy (the ink's picture built again, not left showing)
  - your ink in a view whose camera isn't the hook's (half a metre behind your head, the glass not drawn): placed by your jet's own anchors, where it is from your head, smaller
  - another jet of your type 8 m ahead, its root parts drawn after yours with the same index counts: your ink stays put frame by frame
  - crew sharing, on the DLL's own server relay with a crewmate on a WebSocket of the harness's: the crewmate gets this seat's strokes when it joins and each stroke drawn here once finished; its stroke shows here and goes when it deletes it; Options > Special off takes it off the relay and the hook's joins leave it off, on again joins; its wipe (0.4.3's Clear) takes its stroke off here, this seat's stay and go to the relay again; this seat's eraser cuts its stroke, what's left still its; this seat's Clear takes only this seat's strokes off, sent as a del, no wipe; out of the slot, off the relay
  - Options > Special off in flight, with the hook still sending frames: no ink drawn, the pencil doesn't open or draw; on again, the same ink back
  - the update check (GitHub's answer from a file, the release zip made by the harness): versions compared as numbers, up to date, no answer, a newer release's version, page and zip; installed into a Saved Games of its own with its DLL held open as DCS holds it: the mod's files and hook written over, the DLL moved aside and the new one in its place, nothing else from the zip copied, the old DLL removed at the next start
- `harness.exe build\GreasePencil.dll <repo> <SonicBoom3D.dll> [after]` runs the same checks with SonicBoom3D in the same process.
- `python tools\test_hook.py` runs the hook in Lua 5.1 against stand-ins for DCS (needs `pip install lupa`), single player and multiplayer (the relay served on a server, your slot and the server's address handed over, an announced port taken up), Options > Special unticked and ticked in flight (the DLL told once, nothing else done while it's off), and the update check started with `entry.lua`'s version.
- `python tools\test_update.py` runs `update.lua` against stand-ins for DCS's message windows and the DLL: the popup only in the main menu and once, its buttons (and that their labels fit DCS's 100 px buttons, with Pillow), Skip, an install that works and one that fails, and the quiet cases (up to date, no connection, the repository's 404).
- `python tools\package.py` makes `dist\GreasePencil-<version>.zip` (the version is `entry.lua`'s), and `python tools\publish.py` copies the same files into the release repository, `..\GreasePencil` ([KanaiCasual/GreasePencil](https://github.com/KanaiCasual/GreasePencil)). A release there tagged `v<version>` with that zip attached is what the update check finds. To release: bump `version` in `entry.lua`, `build.bat`, `publish.py`, commit there, then `gh release create v<version> dist\GreasePencil-<version>.zip -R KanaiCasual/GreasePencil`.
- `python tools\test_relay.py <ws://host:port> server|cloudflare` checks a relay against the protocol (needs `pip install websockets`): the DLL's (`build\harness.exe --serve-relay build\GreasePencil.dll 10399 60`, running the mission `GreasePencil relay test` as a server's hook would say it, then `ws://127.0.0.1:10399 server`; it also checks that mission's players are let in and another's turned away) and the Cloudflare one (`relay\`: `npm install`, `npx wrangler dev --port 8787`, then `ws://127.0.0.1:8787 cloudflare`).
- `relay\` is the Cloudflare relay (a Worker and a SQLite-backed Durable Object, on the Workers Free plan), deployed at `wss://greasepencil-relay.greasepencil-relay.workers.dev/greasepencil` (`DEFAULT_RELAY_URL` in `src\GreasePencil.cpp`; `fallback_relay` in `GreasePencil.ini` overrides it). `npx wrangler deploy` from `relay\` puts up a new version. On the Free plan, past any daily limit (5 million rows read, 100,000 rows written, 100,000 requests) every connection fails until 00:00 UTC, so an add reads one row of counts, not the unit's strokes; and `test_relay.py` fills units to 2000 strokes, so run it against `wrangler dev`, not the live relay. `npx wrangler tail` shows the live relay's errors.
- `python tools\test_controls.py` runs DCS's own controls code (`Scripts\Input\Data.lua` from the install) with `controls.lua`. It checks that the commands show up in the F-16C's controls, both of the F-15E's (pilot and WSO) and the F/A-18C's, and that the bindings `controls.lua` reads from your saved files are what DCS's own code makes of them: none saved, a key moved, a key added beside RCtrl+G, a stick button with a stick modifier, either F-15E seat, RCtrl+G cleared. DCS's `Input:` lines about the F/A-18C's own commands sharing names come from its default files, not the pencil.
- `"<DCS>\bin\luae.exe" tools\test_lua.lua Mods\tech\GreasePencil\bin` loads the DLL in DCS's own Lua. It checks the upvalue calls, because DCS's GUI states have no `debug` library. It also runs the whole path: the `lua_pcall` detour, `controls.lua` adding the commands to a stand-in controls module, and the bindings the hook hands over used as they are (nothing, when you've cleared them).

## Not yet

- Other jets' ink isn't shown on their canopies from outside. It's built and tested in the harness (branch `other-jets`), held back from 1.0.
- The ink isn't drawn in the mirrors.
