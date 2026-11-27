-- GreasePencil: draw on your canopy, like Heatblur's F-14 and F-4E grease pencil, in jets without one.
-- This hook loads the mod's DLL (Saved Games\DCS\Mods\tech\GreasePencil\bin) and feeds it your jet and camera
-- every frame; the DLL puts the ink on the glass, in DCS's own picture. Everything lives in Saved Games, so the
-- integrity check (IC) stays clean.
-- Bindings: Options > Controls > (your aircraft) > Grease Pencil. Colours and sizes: Saved Games\DCS\Config\GreasePencil.ini.
-- On or off: Options > Special > GreasePencil (Mods\tech\GreasePencil\Options), read every frame, in flight too.
-- As DCS starts it asks GitHub whether there's a newer GreasePencil (Mods\tech\GreasePencil\update.lua).

local Sim = Sim or DCS -- DCS 2.9.31 renamed DCS.* to Sim.*
local lfs = require("lfs")
local WRITE = lfs.writedir()
local DIR = WRITE .. "Mods\\tech\\GreasePencil\\bin\\"
local CONTROLS_FILE = WRITE .. "Mods\\tech\\GreasePencil\\controls.lua"
local INPUT_DIR = WRITE .. "Config/Input/"   -- where DCS saves your controls (as its Data.lua names it)

local GP, errored, nextStatus = nil, false, nil
local aircraft, canopyArg = nil, -2   -- your jet's type, and the cockpit argument that opens its canopy (-2: no canopy known)
local aircraftUnit = nil              -- and which jet it is (its unit's name): another of the same type starts clean too
local Controls, bindingsStamp, nextBindings = nil, nil, 0   -- controls.lua; when your saved bindings were last read

-- Crew sharing in multiplayer: a server with the mod runs a relay for its crews (on relay_port in
-- Config\GreasePencil.ini); players find it at the server's own address. One on another port than the default
-- says so in chat to each player who joins, as SRS does ("GreasePencil Running on <port>").
local DEFAULT_RELAY_PORT = 33312
local servingPort, announcedPort, nextRelay = nil, 0, 0

local function say(msg)
	log.write("GREASEPENCIL", log.INFO, msg)
end

-- Options > Special > GreasePencil: on unless it's been unticked there (or the page can't be read); Advanced logging
-- off unless ticked.
local hasOptions, OptionsData = pcall(require, "Options.Data")
local enabled, advanced = nil, false   -- as last handed to the DLL

local function readOption(name)
	if not hasOptions then return nil end
	local ok, v = pcall(OptionsData.getPlugin, "GreasePencil", name)
	if not ok then return nil end
	return v
end

-- The status line in dcs.log: every 2 minutes, every 10 s with Advanced logging on.
local function statusEvery() return advanced and 10 or 120 end

-- Hands the DLL the page's settings when they change; whether it's on.
local function checkEnabled()
	local adv = readOption("advancedLogging") == true
	if adv ~= advanced then
		advanced = adv
		GP.logging(adv)
		if nextStatus then nextStatus = math.min(nextStatus, Sim.getRealTime() + statusEvery()) end
	end
	local on = readOption("enabled") ~= false
	if on ~= enabled then
		enabled = on
		GP.enable(on)
	end
	return on
end

-- The update check (Mods\tech\GreasePencil\update.lua), started below once the DLL is loaded.
local UPDATE

-- Positive bank is taken as right wing down; in the cockpit, the camera confirms that (or turns it round) the
-- first time you bank, as it does for SonicBoom3D.
local bankSign, bankVote, bankSamples = 1, 0, 0

local function jetUp(H, P, B)
	local cb, sb = math.cos(B), math.sin(B)
	local ux, uy, uz = -math.sin(P) * math.cos(H), math.cos(P), -math.sin(P) * math.sin(H)   -- wings level
	local rx, rz = -math.sin(H), math.cos(H)                                               -- the right wing, level
	return ux * cb + rx * sb, uy * cb, uz * cb + rz * sb
end

local function checkBank(me, cam)
	if bankSamples >= 60 or math.abs(me.Bank or 0) < 0.35 then return end
	local p, c = me.Position, cam.p
	if (c.x - p.x) ^ 2 + (c.y - p.y) ^ 2 + (c.z - p.z) ^ 2 > 64 then return end   -- not in the cockpit
	local px, py, pz = jetUp(me.Heading, me.Pitch, me.Bank)
	local mx, my, mz = jetUp(me.Heading, me.Pitch, -me.Bank)
	bankVote = bankVote + (px - mx) * cam.y.x + (py - my) * cam.y.y + (pz - mz) * cam.y.z
	bankSamples = bankSamples + 1
	if bankSamples == 60 then
		bankSign = bankVote < 0 and -1 or 1
		say(bankSign > 0 and "bank check: positive bank is right wing down, as assumed"
			or "bank check: DCS counts bank the other way round; turned round")
	end
end

local function argument(n)
	if n < 0 then return 0 end
	local ok, v = pcall(function() return Export.GetDevice(0):get_argument_value(n) end)
	return ok and tonumber(v) or 0
end

local function inVR()
	local f = Sim.HMD_isActive or (DCS and DCS.HMD_isActive)
	local ok, on = pcall(function() return f and f() end)
	return ok and on and true or false
end

-- DCS's own log lines from the DLL (the Controls entries, the bindings it acts on).
local function flushMessages()
	local text = GP.messages()
	for line in text:gmatch("[^\n]+") do say(line) end
end

local function sendFrame()
	local cam = Export.LoGetCameraPosition()
	local me = Export.LoIsOwnshipExportAllowed() and Export.LoGetSelfData()
	if not (cam and me and me.Position) then return end
	local name, unit = me.Name or "", me.UnitName or ""
	if name ~= aircraft or unit ~= aircraftUnit then   -- another jet, of another type or not: a clean canopy
		local sameType = name == aircraft
		aircraft, aircraftUnit = name, unit
		canopyArg = GP.aircraft(name)
		if sameType then say("into another " .. name .. ": a clean canopy")
		else say(canopyArg >= -1 and ("canopy for " .. name .. " loaded") or ("no canopy for " .. name .. ": the pencil is off in it")) end
	end
	if canopyArg < -1 then return end
	checkBank(me, cam)
	local p, c = me.Position, cam.p
	GP.frame(Sim.getModelTime(), p.x, p.y, p.z, me.Heading, me.Pitch, (me.Bank or 0) * bankSign,
		c.x, c.y, c.z, cam.x.x, cam.x.y, cam.x.z, cam.y.x, cam.y.y, cam.y.z, cam.z.x, cam.z.y, cam.z.z,
		argument(canopyArg), inVR() and 1 or 0)
end

local function crewSharing()
	if not (Sim.isMultiplayer and Sim.isMultiplayer()) then return end
	local server = Sim.isServer()
	if server and servingPort == nil then servingPort = GP.relay_serve() end
	if Sim.getRealTime() < nextRelay then return end
	nextRelay = Sim.getRealTime() + 1
	local _, slot = net.get_slot(net.get_my_player_id())
	local host = server and "127.0.0.1" or (net.get_server_host and net.get_server_host() or "")
	slot = (aircraft and canopyArg >= -1 and slot) and tostring(slot) or ""   -- in a jet with a canopy, or not aboard
	GP.relay_join(host, Sim.getMissionName() or "", slot, aircraft or "", server and (servingPort or 0) or announcedPort)
end

-- Your bindings for the pencil as DCS saved them (Options > Controls, OK), read again whenever those files change:
-- in a mission too.
local function readBindings()
	if not (Controls and aircraft and canopyArg >= -1) or Sim.getRealTime() < nextBindings then return end
	nextBindings = Sim.getRealTime() + 1
	local stamp = aircraft .. "\n" .. Controls.stamp(aircraft, INPUT_DIR, lfs)
	if stamp == bindingsStamp then return end
	bindingsStamp = stamp
	GP.bindings(aircraft, Controls.saved(aircraft, INPUT_DIR, lfs))
end

local cb = {}

function cb.onSimulationStart()
	aircraft, canopyArg, errored, bindingsStamp = nil, -2, false, nil
	bankVote, bankSamples = 0, 0
	nextStatus = Sim.getRealTime() + 10
	if UPDATE then UPDATE.inMission = true end
	if GP then flushMessages() end
end

function cb.onSimulationFrame()
	if UPDATE then   -- the update check's answer and popup: this runs in the main menu too
		local okU, errU = pcall(UPDATE.tick)
		if not okU then
			UPDATE = nil   -- one log line, then it's left alone
			say("update check: " .. tostring(errU))
		end
	end
	if not GP then return end
	if not checkEnabled() then   -- off in Options > Special: nothing but its log lines
		flushMessages()
		return
	end
	local ok, err = pcall(sendFrame)
	if not ok and not errored then
		errored = true -- one log line, not one per frame
		say("frame error: " .. tostring(err))
	end
	local okb, errb = pcall(readBindings)
	if not okb and not errored then
		errored = true
		say("bindings error: " .. tostring(errb))
	end
	flushMessages()
	local ok2, err2 = pcall(crewSharing)
	if not ok2 and not errored then
		errored = true
		say("crew sharing error: " .. tostring(err2))
	end
	if nextStatus and Sim.getRealTime() >= nextStatus then
		nextStatus = Sim.getRealTime() + statusEvery()
		say(GP.status())
	end
end

function cb.onSimulationStop()
	if GP then
		GP.stop()
		flushMessages()
		say(GP.status())
	end
	aircraft, canopyArg, nextStatus = nil, -2, nil
	if UPDATE then UPDATE.inMission = false end
	announcedPort = 0
end

function cb.onChatMessage(msg, from)
	local port = from == 1 and type(msg) == "string" and msg:match("^GreasePencil Running on (%d+)")
	if port then announcedPort = tonumber(port) end
end

local function announce(id)
	if servingPort and servingPort ~= 0 and servingPort ~= DEFAULT_RELAY_PORT and id ~= net.get_my_player_id() then
		net.send_chat_to("GreasePencil Running on " .. servingPort, id)
	end
end

function cb.onPlayerConnect(id) pcall(announce, id) end
function cb.onPlayerChangeSlot(id) pcall(announce, id) end

package.cpath = package.cpath .. ";" .. DIR .. "?.dll"
local ok, mod = pcall(require, "GreasePencil")
if ok and type(mod) == "table" then
	GP = mod
	local started = GP.setup(WRITE)
	local okV, UPD = pcall(dofile, WRITE .. "Mods\\tech\\GreasePencil\\update.lua")
	local version = okV and type(UPD) == "table" and UPD.version(WRITE) or "?"
	say((started and "loaded " or "loaded, but not hooked, ") .. version .. ": " .. GP.status())
	checkEnabled()
	-- Options > Controls > (your aircraft) > Grease Pencil: see Mods\tech\GreasePencil\controls.lua.
	local armed, why = GP.controls(CONTROLS_FILE)
	say(armed and "Controls entries: waiting for DCS's controls" or ("Controls entries not added: " .. tostring(why)))
	local loaded, controls = pcall(dofile, CONTROLS_FILE)
	if loaded and type(controls) == "table" then Controls = controls else say("your bindings can't be read: " .. tostring(controls)) end
	local checking, errU = pcall(function()   -- whatever happens to it, never the pencil
		if not (okV and type(UPD) == "table") then error(tostring(UPD)) end
		UPDATE = UPD
		UPDATE.start(GP, WRITE, say, Sim.getRealTime)
	end)
	if not checking then say("update check: " .. tostring(errU)) end
else
	say("not loaded: " .. tostring(mod))
end

Sim.setUserCallbacks(cb)
