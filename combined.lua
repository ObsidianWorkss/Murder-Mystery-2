-- MM2 Universal + optional F3 fake death, F9 dynamic reach, F10 reach toggle.
-- This entry point leaves main.lua and its existing key gate unchanged.
if type(loadstring) ~= "function" then
	error("MM2 combined: loadstring is required", 0)
end

local env = (type(getgenv) == "function" and getgenv()) or _G
local base = "https://raw.githubusercontent.com/ObsidianWorkss/Murder-Mystery-2/refs/heads/main/"

local function launch(path)
	local ok, source = pcall(function()
		return game:HttpGet(base .. path)
	end)
	if not ok or type(source) ~= "string" or #source == 0 then
		error("MM2 combined: download failed for " .. path .. ": " .. tostring(source), 0)
	end
	local chunk, compileError = loadstring(source, "@MM2/" .. path)
	if not chunk then
		error("MM2 combined: invalid " .. path .. ": " .. tostring(compileError), 0)
	end
	return chunk()
end

if env.MM2CombinedExtras and type(env.MM2CombinedExtras.Stop) == "function" then
	env.MM2CombinedExtras.Stop()
end

local hub = launch("loader.lua")
if type(hub) ~= "table" or not hub.Running then
	error("MM2 combined: main hub did not finish starting", 0)
end
local hasTargetSide = type(hub.Config) == "table"
	and type(hub.Config.TargetSideShot) == "boolean"
	and type(hub.Config.TargetSideStuds) == "number"
if not hasTargetSide then
	warn("[MM2 combined] The P-mode Magic Bullet update is missing from main.lua. Retry after GitHub refreshes.")
end

local extras = { Hub = hub }
env.MM2CombinedExtras = extras

function extras.Stop()
	if env.FakeDeadF3 and type(env.FakeDeadF3.Stop) == "function" then
		env.FakeDeadF3.Stop()
	end
        if hub.ReachControl and type(hub.ReachControl.Stop) == "function" then
            hub.ReachControl.Stop()
        end
	if env.MM2CombinedExtras == extras then
		env.MM2CombinedExtras = nil
	end
end

local function optionalFeature(path)
	local ok, result = pcall(launch, path)
	if not ok then
		warn("[MM2 combined] " .. path .. " failed: " .. tostring(result))
	end
end

optionalFeature("extras/fake-death.lua")
print("[MM2 combined] Ready | F3 fake death | F9/F10 reach | P Magic Bullet "
	.. (hasTargetSide and "available" or "unavailable"))
return hub
