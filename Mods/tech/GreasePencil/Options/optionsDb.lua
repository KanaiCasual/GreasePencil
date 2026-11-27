-- The settings on GreasePencil's Special page, and what they start at. The hook (Scripts\Hooks\GreasePencil.lua)
-- reads them every frame: in flight too.
local DbOption = require("Options.DbOption")
local lfs = require("lfs")

-- The mod's folder: DCS names it in modulelocation while it loads this file.
local DIR = (type(modulelocation) == "string" and modulelocation:gsub("[\\/]+$", "") or lfs.writedir() .. "Mods\\tech\\GreasePencil") .. "\\"

return {
	enabled = DbOption.new():setValue(true):checkbox(),
	advancedLogging = DbOption.new():setValue(false):checkbox(),
	callbackOnShowDialog = function(container)
		-- Which GreasePencil this is, at the right of the title: entry.lua's version, the one the update check goes by.
		local f = io.open(DIR .. "entry.lua", "rb")
		local version = f and f:read("*a"):match('version%s*=%s*"([^"]+)"')
		if f then f:close() end
		container.gpVersion:setText(version and "Version " .. version or "")
	end,
}
