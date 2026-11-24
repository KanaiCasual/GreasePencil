-- GreasePencil's command in DCS's Options > Controls, under "Grease Pencil" in each supported aircraft's controls,
-- so you bind it there like any other: keyboard, mouse or HOTAS, with modifiers. It opens and closes the pencil;
-- everything else is on the pencil's panel and the mouse. Its ID does nothing in DCS; the DLL watches whatever you
-- bind to it.
--
-- DCS's controls live in another Lua state than the hooks (the main menu's, where Options is), so the DLL runs this
-- file there: it finds that state's Scripts\Input\Data.lua module and calls inject() once. The command is added in
-- memory as DCS reads the aircraft's controls; no DCS file is changed. The hook runs it too, for saved(): what you
-- bound, read from the files DCS saves.

local CONTROLS = {
	{ id = 10951, action = "toggle", name = "Grease Pencil - Open / Close", keyboard = { { key = "G", reformers = { "RCtrl" } } } },
}
-- The aircraft that get them: unit type, then its controls' profiles, as its entry.lua's InputProfiles has them:
-- each profile's key (DCS's name for it, not always the unit type: the F-15E's seats have one each) and folder.
local AIRCRAFT = {
	["F-16C_50"] = { ["F-16C_50"] = "mods/aircraft/f-16c/input/f-16c/" },
	["F-15ESE"] = { ["F-15E"] = "mods/aircraft/f-15e/input/f-15e/", ["F-15E_WSO"] = "mods/aircraft/f-15e/input/f-15e_wso/" },
	["FA-18C_hornet"] = { ["FA-18C_hornet"] = "mods/aircraft/fa-18c/input/fa-18c/" },
}
local KEYBOARD_MODIFIERS = { LCtrl = true, RCtrl = true, LShift = true, RShift = true, LAlt = true, RAlt = true, LWin = true, RWin = true }

local function commandHash(id)
	return "d" .. id .. "pnilunilcdnilvdnilvpnilvunil"
end

-- Adds the commands to one device's controls as DCS loads them from the aircraft's folder.
local function addControls(result, deviceName, folder)
	if type(result) ~= "table" or type(result.keyCommands) ~= "table" or type(folder) ~= "string" then return end
	local path = folder:gsub("\\", "/"):lower()
	local ours = false
	for _, profiles in pairs(AIRCRAFT) do
		for _, f in pairs(profiles) do
			if path:find(f, 1, true) then ours = true end
		end
	end
	if not ours then return end
	local keyboard = deviceName == "Keyboard"
	if not keyboard and not (deviceName or ""):find("{", 1, true) then return end   -- joysticks have a GUID; mouse, head trackers don't
	local have = {}
	for _, c in ipairs(result.keyCommands) do
		if type(c) == "table" and c.down then have[c.down] = true end
	end
	for _, c in ipairs(CONTROLS) do
		if not have[c.id] then   -- once: the default file may have pulled the same commands in through another
			local entry = { down = c.id, name = c.name, category = { "Grease Pencil" } }
			if keyboard and c.keyboard then
				entry.combos = {}
				for i, combo in ipairs(c.keyboard) do entry.combos[i] = { key = combo.key, reformers = combo.reformers } end
			end
			table.insert(result.keyCommands, entry)
		end
	end
end

local M = {}

-- Data.lua loads each device's commands through one local function, reached through the module's functions'
-- upvalues and wrapped; then its profiles are dropped, to be loaded again with ours. DCS's GUI states have no debug
-- library: getupvalue and setupvalue are the DLL's. Returns nothing when done, else why not.
function M.inject(InputData, getupvalue, setupvalue)
	if type(InputData) ~= "table" then return "DCS's controls module not found" end
	local seen, holder, index = {}, nil, nil
	local function walk(f, depth)
		if holder or seen[f] or depth > 12 then return end
		seen[f] = true
		for i = 1, 255 do
			local name, v = getupvalue(f, i)
			if not name then break end
			if name == "loadDeviceProfileFromFile" and type(v) == "function" then
				holder, index = f, i
				return
			end
			if type(v) == "function" then walk(v, depth + 1) end
		end
	end
	for _, f in pairs(InputData) do
		if type(f) == "function" then walk(f, 0) end
	end
	if not holder then return "DCS's controls loader not found" end
	local _, load = getupvalue(holder, index)
	setupvalue(holder, index, function(filename, deviceName, folder, ...)
		local result = load(filename, deviceName, folder, ...)
		pcall(addControls, result, deviceName, folder or filename)
		return result
	end)
	if InputData.unloadProfiles then InputData.unloadProfiles() end
end

-- Your bindings come from the files DCS saves when you press OK in Options > Controls (in a mission too):
-- Config\Input\<profile>\, each device's <device>\<device>.diff.lua and the profile's modifiers.lua, all in
-- Saved Games. DCS's own controls code builds a command's bindings the same way from them (Data.lua's loadProfile):
-- its defaults, less what a device's diff removes, plus what it adds or changes. Read here rather than from that
-- code's tables: those live in the GUI's Lua state, which doesn't run while you fly.
local DEVICE_FOLDERS = { "keyboard", "joystick", "mouse" }

local function run(path)   -- a settings file DCS wrote: the table it returns, or nil
	local f = loadfile(path)
	if not f then return nil end
	setfenv(f, {})
	local ok, t = pcall(f)
	return ok and type(t) == "table" and t or nil
end

-- A profile's folder (Data.lua's getProfileUserConfigPath_: its name less what can't be in a file name).
local function profileFolder(dir, key)
	return dir .. key:gsub('[%*/%?<>%|%\\%:"]', "") .. "/"
end

-- The device diffs a profile has saved: device name -> file. lfs.dir throws on a missing folder: checked first.
local function diffFiles(folder, lfs)
	local files = {}
	for _, sub in ipairs(DEVICE_FOLDERS) do
		local a = lfs.attributes(folder .. sub)
		if a and a.mode == "directory" then
			for name in lfs.dir(folder .. sub) do
				local device = name:match("^(.+)%.diff%.lua$")
				if device then files[device] = folder .. sub .. "/" .. name end
			end
		end
	end
	return files
end

local function sameCombo(a, b)   -- the same key with the same modifiers, in any order
	if a.key ~= b.key then return false end
	local ra, rb = a.reformers or {}, b.reformers or {}
	if #ra ~= #rb then return false end
	for _, r in ipairs(ra) do
		local found = false
		for _, s in ipairs(rb) do found = found or r == s end
		if not found then return false end
	end
	return true
end

-- What's bound to the pencil's commands for a unit type, for the DLL: a line per binding, tab-separated: action,
-- device, key, then each modifier's device and key; from each of its profiles (either seat's, in the F-15E), once
-- each. `dir`: Saved Games' Config\Input\ ("/"-separated); `lfs`: DCS's.
function M.saved(unit, dir, lfs)
	local lines, seen = {}, {}
	for key in pairs(AIRCRAFT[unit] or {}) do
		local folder = profileFolder(dir, key)
		local mods = run(folder .. "modifiers.lua") or {}
		local files = diffFiles(folder, lfs)
		files.Keyboard = files.Keyboard or false   -- the keyboard has the defaults, whether or not it has a diff
		for device, file in pairs(files) do
			local diffs = file and (run(file) or {}).keyDiffs or {}
			for _, c in ipairs(CONTROLS) do
				local combos = {}
				if device == "Keyboard" then
					for _, combo in ipairs(c.keyboard or {}) do combos[#combos + 1] = combo end
				end
				local d = type(diffs[commandHash(c.id)]) == "table" and diffs[commandHash(c.id)] or {}
				for _, gone in ipairs(d.removed or {}) do
					for i = #combos, 1, -1 do
						if sameCombo(combos[i], gone) then table.remove(combos, i) end
					end
				end
				for _, list in ipairs({ d.added or {}, d.changed or {} }) do
					for _, new in ipairs(list) do
						local have = false
						for _, combo in ipairs(combos) do have = have or sameCombo(combo, new) end
						if not have and new.key then combos[#combos + 1] = new end
					end
				end
				for _, combo in ipairs(combos) do
					local parts = { c.action, device, combo.key == "Backspace" and "Back" or combo.key }   -- Data.lua's rename (2018)
					for _, r in ipairs(combo.reformers or {}) do
						local m = mods[r]
						if type(m) == "table" and m.device and m.key then
							parts[#parts + 1], parts[#parts + 2] = m.device, m.key
						elseif KEYBOARD_MODIFIERS[r] then
							parts[#parts + 1], parts[#parts + 2] = "Keyboard", r
						else
							parts[#parts + 1], parts[#parts + 2] = "?", r   -- a modifier DCS doesn't know: never held
						end
					end
					local line = table.concat(parts, "\t")
					if not seen[line] then
						seen[line] = true
						lines[#lines + 1] = line
					end
				end
			end
		end
	end
	table.sort(lines)
	return table.concat(lines, "\n")
end

-- When those files were last written, as one string: read them again when it changes.
function M.stamp(unit, dir, lfs)
	local parts = {}
	for key in pairs(AIRCRAFT[unit] or {}) do
		local folder = profileFolder(dir, key)
		local files = diffFiles(folder, lfs)
		files.modifiers = folder .. "modifiers.lua"
		for _, file in pairs(files) do
			local a = lfs.attributes(file)
			parts[#parts + 1] = file .. "|" .. tostring(a and a.modification) .. "|" .. tostring(a and a.size)
		end
	end
	table.sort(parts)
	return table.concat(parts, "\n")
end

-- The default bindings, for until the hook has read yours (or if it can't).
function M.defaults()
	local lines = {}
	for _, c in ipairs(CONTROLS) do
		for _, combo in ipairs(c.keyboard or {}) do
			local parts = { c.action, "Keyboard", combo.key }
			for _, r in ipairs(combo.reformers or {}) do parts[#parts + 1], parts[#parts + 2] = "Keyboard", r end
			lines[#lines + 1] = table.concat(parts, "\t")
		end
	end
	return table.concat(lines, "\n")
end

return M
