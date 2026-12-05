-- Exercise the controller extracted from main.lua with deterministic mock events.
local passed = 0
local function check(condition, message)
    assert(condition, message)
    passed += 1
    print("PASS: " .. message)
end

local vectorMeta = {}
local function vec(x, y, z)
    return setmetatable({ X = x, Y = y or 0, Z = z or 0 }, vectorMeta)
end
vectorMeta.__sub = function(a, b)
    return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
vectorMeta.__mul = function(a, b)
    if type(b) == "table" then
        return vec(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
    end
    return vec(a.X * b, a.Y * b, a.Z * b)
end
vectorMeta.__index = function(v, key)
    if key == "Magnitude" then
        return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
    end
end
local Vector3 = { new = vec }
local Enum = { RaycastFilterType = { Exclude = "Exclude" } }
local RaycastParams = { new = function()
    return {}
end }

local ownRoot = { Position = vec(0), AssemblyLinearVelocity = vec(0) }
local theirRoot = { Position = vec(4), AssemblyLinearVelocity = vec(0) }
local ownHum = { Health = 100, PlatformStand = false }
local theirHum = { Health = 100 }
local knife = { Name = "Knife" }
local ownChar = {}
function ownChar:FindFirstChild(name)
    if name == "HumanoidRootPart" then
        return ownRoot
    elseif name == "Knife" then
        return knife
    end
end
function ownChar:FindFirstChildOfClass(name)
    if name == "Humanoid" then
        return ownHum
    end
end
local theirChar = {}
function theirChar:FindFirstChild(name)
    return name == "HumanoidRootPart" and theirRoot or nil
end
function theirChar:FindFirstChildOfClass(name)
    return name == "Humanoid" and theirHum or nil
end

local player = { Character = ownChar }
function player:FindFirstChildOfClass()
    return nil
end
local other = { Character = theirChar }
local Players = { GetPlayers = function()
    return { player, other }
end }
local blocked = false
local workspace = { Raycast = function()
    if blocked then
        return { Instance = { IsDescendantOf = function()
            return false
        end } }
    end
    return nil
end }

local mode = "Murderer"
local roleFor = function()
    return mode
end
local clock = 1
local os = { clock = function()
    return clock
end }
local heartbeat
local RunService = { Heartbeat = {} }
local connect = function(_, callback)
    heartbeat = callback
end

local State = {
    Running = true,
    Config = {
        KillAuraRange = 23,
        AuraReachRange = 17,
        AuraExtendedReach = false,
        KillAuraTargetMode = "Selected player only",
        KillAura = false,
    },
}
local activations = 0
function State.SetKillAuraRange(value)
    State.Config.KillAuraRange = value
    State.Config.AuraReachRange = value
    State.Config.AuraExtendedReach = true
    return true
end
function State.SetAuraReachRange(value)
    State.Config.AuraReachRange = value
    return true
end
function State.SetAuraExtendedReach(value)
    State.Config.AuraExtendedReach = value
    return true
end
function State.SetKillAuraTargetMode(value)
    State.Config.KillAuraTargetMode = value
    return true
end
function State.SetKillAura(value)
    State.Config.KillAura = value
    if value then
        activations += 1
    end
    return true
end
function State.StopKillAura()
    State.Config.KillAura = false
    return true
end
function State.IsCombatTarget(_, target)
    return target == other
end
function State.IsPlayerExcluded()
    return false
end
function State.CanUseCombatWeapon()
    return true
end

-- INSERT_REACH_CONTROLLER
local reach = State.ReachControl
check(reach ~= nil and not reach.Enabled and reach.Dynamic, "reach starts unarmed and adaptive")
check(reach.SetEnabled(true) and State.Config.KillAuraRange == 8, "arming clamps the active reach")
check(State.Config.KillAuraTargetMode == "All eligible", "arming selects eligible targets")
local original = reach.GetPersistedConfig()
check(original and original.KillAuraRange == 23 and original.AuraReachRange == 17
    and original.AuraExtendedReach == false and original.KillAuraTargetMode == "Selected player only"
    and original.KillAura == false, "original settings are available for persistence")

local C = { Http = { JSONEncode = function(_, value)
    return value
end } }
local unsaved = {}
local function saveable()
    return true
end
-- INSERT_ENCODE_SETTINGS
local saved = State.EncodeSettings().Config
check(saved.KillAuraRange == 23 and saved.AuraReachRange == 17 and not saved.AuraExtendedReach
    and saved.KillAuraTargetMode == "Selected player only" and not saved.KillAura,
    "autosave excludes the temporary reach and active aura")

heartbeat(0.25)
check(State.Config.KillAura and activations == 1, "a nearby clear murderer target starts the aura")
saved = State.EncodeSettings().Config
check(not saved.KillAura and saved.KillAuraRange == 23, "active combat never leaks into saved settings")
blocked = true
heartbeat(0.25)
check(not State.Config.KillAura, "a blocked target stops the aura")
blocked = false
mode = "Innocent"
heartbeat(0.25)
check(not State.Config.KillAura, "reach cannot activate outside the Murderer role")
mode = "Murderer"
theirRoot.Position = vec(50)
heartbeat(0.25)
check(not State.Config.KillAura, "distant opponents do not activate reach")
theirRoot.Position = vec(4)
clock += 1
heartbeat(0.25)
check(State.Config.KillAura, "valid nearby target can reactivate reach")

-- INSERT_EMERGENCY_STOP
installEmergencyStop({ State = State, CancelWeaponActions = function() end })
local ok = State.EmergencyStop()
check(ok and not reach.Enabled and not State.Config.KillAura, "emergency stop disarms reach and aura")
local before = activations
clock += 1
heartbeat(0.25)
check(activations == before, "heartbeat cannot restart the aura after emergency stop")
check(State.Config.KillAuraRange == 23 and State.Config.AuraReachRange == 17
    and not State.Config.AuraExtendedReach and State.Config.KillAuraTargetMode == "Selected player only",
    "emergency stop restores original reach settings")

check(reach.SetEnabled(true) and reach.SetDynamic(false), "fixed reach mode can be selected")
check(State.Config.KillAuraRange == 8 and not reach.Dynamic, "fixed reach uses eight studs")
reach.Stop()
check(not reach.Enabled and reach.GetPersistedConfig() == nil, "manual stop restores state and ends persistence override")
local keep = {}
local function copy(value)
    return value
end
State.DefaultConfig = {
    KillAuraRange = 10,
    AuraReachRange = 9,
    AuraExtendedReach = false,
    KillAuraTargetMode = "Selected player only",
    KillAura = false,
}
local settingsSaved = 0
State.SaveSettings = function()
    settingsSaved += 1
    return true
end
-- INSERT_RESET_SETTINGS
reach.SetEnabled(true)
check(State.ResetSettings() and not reach.Enabled, "reset settings disarms the reach controller")
check(State.Config.KillAuraRange == 10 and State.Config.AuraReachRange == 9 and not State.Config.AuraExtendedReach,
    "reset settings restores user-facing range defaults after disarming")
check(settingsSaved == 1, "reset settings saves the restored defaults once")
print(string.format("%d reach-control assertions passed", passed))
