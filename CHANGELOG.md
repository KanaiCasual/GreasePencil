# Changelog

## 1.0.1

A hotfix.

### Fixed

- With some other mods installed, the pencil wouldn't open at all in any jet, though its binding was set. One that ships its own `DINPUT8.dll` next to `DCS.exe` took over the pencil's hooks into DCS's frames as a mission started, and the pencil stopped seeing them. The pencil now notices, puts its hooks back, and works alongside it.
- When another program takes over the pencil's hooks, `dcs.log` now names it by its full path, and its product, version and company where its file says them.

## 1.0

- **Your ink from any outside view.** Your own ink now also shows from outside cameras the pencil used to turn away, placed where DCS draws your jet.
- **A new look for the panel.** Rounded and shadowed, laid out on one grid: the swatches and the colour wheel spread across, pencil and eraser as one switch, a size slider whose thumb shows the size and colour, and quieter undo, clear and close buttons (clear and close turn red under the pencil). Rest on a button for its name; buttons give a little as you press them. Crisp at any distance and in VR.
- **Size slider.** Drag it for the size of the pencil or the eraser, whichever is in hand; the mouse wheel still works. While you hold the right button to erase, the panel shows the eraser in hand.
- **Colour picker.** The colour wheel at the end of the swatches opens a picker below the panel's buttons: drag on its field for saturation and brightness and on its rainbow bar for the hue, to draw in any colour. Your colour is remembered, and your crew sees it too.
- **Keeps off the glass's edges.** The pencil doesn't draw within 8 mm of the glass's edges or of the frames between its panes (the F-15E's bow), and a fast flick of the mouse can no longer carry a line off the glass or across a frame: the line ends there and a new one starts. `edge_mm` in `GreasePencil.ini` sets the margin.
- **Server relay on port 33312.** A server's own relay for crews now listens on TCP 33312 by default (was 10312, among the ports DCS servers on one machine take), clear of DCS, LotATC, SRS, Olympus, DCS-gRPC, Tacview and the WebGUI. On a machine with several servers, give each its own `relay_port`. A settings file from 0.3 still says `relay_port=10312`: change it to move.
- **Each server's players on its own relay.** A player tells the server's relay which mission they're on, and a relay running another (another DCS server on the same machine) turns them away, so they never share ink with a jet on another server.
- **Advanced logging.** A new box under Options > Special > GreasePencil, off by default. Tick it only to send a bug report: it puts more in `dcs.log` (what DCS draws and why the pencil can or can't draw into it, a trace of every render pass of two frames, the GPU's time, a status line every 10 seconds). Off, none of that work is done.
- **Clear takes off only your own ink.** In a shared cockpit, the bin clears your strokes and leaves your crewmate's, including what's left of yours after their eraser cut through it. Undo was already yours only. A crewmate still on 0.4.3 or older pressing Clear takes only their own strokes off your canopy.

### Fixed

- Flying a two-seat jet alone and switching seats, the panel stayed by the seat you'd left (once you'd moved it, at the place you put it). It now goes with you: in front of you in the other seat, or where you last put it in that seat.
- With the pencil open, Alt+Tab away and a click back on DCS left the pencil drawing as if the left button were held, until you pressed Esc holding it.
- With MSAA on, the pencil and its panel could stay invisible: DCS renders its mirrors between a view and its finished picture, and the pencil took the mirror's camera for the view's and didn't draw.
- On some PCs, the pencil opened but never showed, on its panel or the glass: soon after a mission started, the mod stopped seeing DCS set up its frames. It now checks its hooks into Direct3D every frame and puts back any that another program undid, and if DCS's frames still go unseen, it logs why.
- Two stutters gone. Changing the pencil's size or colour no longer holds DCS up for a frame (6 to 9 ms): the setting is saved in the background. A mission's first frame in the cockpit no longer takes 60 to 70 ms longer: the pencil's shaders are now built in the background while you're still in DCS's menus.
- Near another jet of your type, your ink could jump onto that jet for a few frames: DCS draws both with the same parts, and the pencil followed whichever was drawn last. It now follows the one where your jet is.

## 0.3

The first release.

- Draw on the canopy of the F-16C, the F-15E (either seat) and the F/A-18C, on a flat screen and in VR.
- Bind the pencil in Options > Controls (RCtrl+G by default). Changes you save there take effect in a mission too.
- Crew sharing in multiplayer: pilot and WSO share their jet's ink, through the server if it has the mod, or a Cloudflare relay if not.
- **Options > Special > GreasePencil:** turn the mod on or off, in flight too. Its version shows at the top right.
- **Update check:** as DCS starts, the mod looks for a newer release here and offers to install it.
