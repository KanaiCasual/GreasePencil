-- GreasePencil: draw on your canopy. This mod is the DLL that draws the ink (bin), the canopies it knows (canopy),
-- its settings page (Options > Special > GreasePencil) and its update check (update.lua); the hook that runs it is
-- Saved Games\DCS\Scripts\Hooks\GreasePencil.lua. All in Saved Games: IC stays clean.
-- version is the mod's: its Special page shows it, and the update check compares GitHub's latest release with it.
declare_plugin("GreasePencil", {
	installed = true,
	dirName = current_mod_path,
	displayName = _("GreasePencil"),
	shortName = "GreasePencil",
	version = "0.4.1",
	state = "installed",
	info = _("Draw on your canopy with a grease pencil, as in Heatblur's F-14 and F-4E. On or off: Options > Special > GreasePencil. Bindings: Options > Controls > (your aircraft) > Grease Pencil. Colours and sizes: Saved Games\\DCS\\Config\\GreasePencil.ini."),
	binaries = {},   -- the hook loads the DLL in bin itself
	Options = {
		{ name = "GreasePencil", nameId = "GreasePencil", dir = "Options", allow_in_simulation = true },
	},
})

plugin_done()
