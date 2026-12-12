-- Test the exact murderer-only Sheriff dodge controller extracted from main.lua.
local passed = 0
local function check(value, message)
	assert(value, message)
	passed += 1
	print("PASS: " .. message)
end
local vecMeta = {}
local function vec(x, y, z)
	return setmetatable({ X = x, Y = y or 0, Z = z or 0 }, vecMeta)
end
vecMeta.__sub = function(a, b)
	return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z)
end
vecMeta.__add = function(a, b)
	return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z)
end
vecMeta.__mul = function(a, b)
	if type(a)=="number" then a,b=b,a end
	return vec(a.X*b,a.Y*b,a.Z*b)
end
local typeof=function(value)
	return getmetatable(value)==vecMeta and "Vector3" or type(value)
end
vecMeta.__index = function(v, key)
	if key == "Magnitude" then
		return math.sqrt(v.X * v.X + v.Y * v.Y + v.Z * v.Z)
	end
	if key == "Unit" then
		local magnitude = v.Magnitude
		return magnitude > 0 and vec(v.X / magnitude, v.Y / magnitude, v.Z / magnitude) or vec(0, 0, 0)
	end
	if key == "Dot" then
		return function(_, other)
			return v.X * other.X + v.Y * other.Y + v.Z * other.Z
		end
	end
end
local Vector3 = { new = vec, zero=vec(0,0,0) }
local gun = {
	IsA = function(_, class)
		return class == "Tool"
	end,
}
local hum = { Health = 100, Sit = false, PlatformStand = false }
local sheriffHum = { Health = 100 }
local ownRoot = { Position = vec(20, 0, 0),AssemblyLinearVelocity=vec(0,0,0) }
local sheriffRoot = { Position = vec(0, 0, 0), CFrame = { LookVector = vec(1, 0, 0) } }
local useMuzzle = false
local muzzle = {
    WorldPosition=vec(0,1.25,0),
    WorldCFrame = {LookVector=vec(1,0,0)},
    IsA=function(_,kind) return kind=="Attachment" end,
}
function gun:FindFirstChild(name)
    return useMuzzle and name=="GunRaycastAttachment" and muzzle or nil
end
function sheriffRoot:FindFirstChild(name)
    return useMuzzle and name=="GunRaycastAttachment" and muzzle or nil
end
local armed = true
local ownChar = {}
function ownChar:FindFirstChildOfClass(class)
	return class == "Humanoid" and hum or nil
end
function ownChar:FindFirstChild(name)
	return name == "HumanoidRootPart" and ownRoot or nil
end
local sheriffChar = {}
function sheriffChar:FindFirstChildOfClass(class)
	return class == "Humanoid" and sheriffHum or nil
end
function sheriffChar:FindFirstChild(name)
	if name == "HumanoidRootPart" then
		return sheriffRoot
	end
	if name == "Gun" and armed then
		return gun
	end
end
local player = { Character = ownChar }
local sheriff = { Character = sheriffChar }
local players = {
	GetPlayers = function()
		return { player, sheriff }
	end,
}
local ownRole, enemyRole, gameMode = "Innocent", "Sheriff", "Classic"
local inRound, blocked, protected, menu, otherMove = true, false, false, false, false
local now = 10
local calls = 0
local saves=0
local State = { Running = true, StyleMoves = {}, GameContext = {},
    Config={SheriffShotDodge=false,SheriffDodgeRange=48}}
State.SaveSettings=function() saves+=1;return true end
State.GameContext.InRound = function()
	return inRound
end
State.GameContext.Mode = function()
	return gameMode
end
State.IsPlayerExcluded = function()
	return protected
end
function State.StartJuke(automatic, root)
	check(automatic == true and root == sheriffRoot, "reuses the existing automatic juke on the identified Sheriff")
	calls += 1
	State.StyleMoves.Active = { Kind = "Juke" }
	return true, "Started"
end
function State.StopStyleMove()
	State.StyleMoves.Active = nil
end
local hooks = {}
local function connect(signal, fn)
	hooks[signal] = fn
end
local heartbeat = {}
local focusLost = {}
local focusGained = {}
local visible = true
-- INSERT_SHERIFF_LANE_POLICY
-- INSERT_SHERIFF_DODGE
installSheriffShotDodge({
	State = State,
	Player = player,
	Players = players,
	Clock = function()
		return now
	end,
	Heartbeat = heartbeat,
	Connect = connect,
	FocusLost = focusLost,
	FocusGained = focusGained,
	Role = function(who)
		return who == player and ownRole or enemyRole
	end,
	InputBlocked = function()
		return menu
	end,
	MovementBlocked = function()
		return otherMove or State.StyleMoves.Active ~= nil
	end,
	ClearShotLine = function()
		return visible
	end,
})
local dodge = State.SheriffShotDodge
local function tick()
	hooks[heartbeat](0.2)
end
check(not dodge.Enabled and dodge.Status == "Off", "starts off")
tick()
check(calls == 0, "disabled control does not intervene")
check(dodge.SetEnabled(true) and dodge.Enabled, "can be armed separately from Auto Juke")
check(State.Config.SheriffShotDodge==true and saves==1,
    "F1 and menu controller changes immediately persist the enabled toggle")
check(dodge.MaxRange==48,"saved Sheriff dodge reaction radius is restored at startup")
tick()
check(calls == 0, "does not act when local player is not Murderer")
ownRole = "Murderer"
inRound = false
tick()
check(calls == 0, "does not act outside the round")
inRound = true
gameMode = "Infection"
tick()
check(calls == 0, "does not act in unrelated team modes")
gameMode = "Classic"
armed = false
tick()
check(calls == 0, "does not act when the Sheriff gun is only in inventory")
armed = true
enemyRole = "Innocent"
tick()
check(calls == 0, "does not act against innocent gun holders")
enemyRole = "Hero"
protected = true
tick()
check(calls == 0, "respects protected players")
protected = false
sheriffRoot.CFrame.LookVector = vec(-1, 0, 0)
tick()
check(calls == 0, "does not act when gun holder faces away")
sheriffRoot.CFrame.LookVector = vec(1, 0, 0)
visible = false
tick()
check(calls == 0, "does not act when the shot line is obstructed")
visible = true
ownRoot.Position = vec(52, 0, 0)
tick()
check(calls == 0, "ignores gun holders beyond the reaction range")
ownRoot.Position = vec(20, 0, 0)
menu = true
tick()
check(calls == 0, "pauses while chat or menu is open")
menu = false
otherMove = true
tick()
check(calls == 0, "does not conflict with active movement controllers")
otherMove = false
hooks[focusLost]()
tick()
check(calls == 0, "pauses when the game window loses focus")
hooks[focusGained]()
tick()
check(
	calls == 1 and dodge.Attempts == 1 and State.StyleMoves.Active.SheriffDodge,
	"predictive Sheriff threat starts exactly one owned juke"
)
State.StyleMoves.Active = nil
now += 0.5
tick()
check(calls == 1, "cooldown prevents repeated emergency jukes")
now += 2.3
tick()
check(calls == 2, "can repeat after cooldown if Sheriff still aims")
check(dodge.SetRange(120) and dodge.MaxRange==120
    and State.Config.SheriffDodgeRange==120 and saves>=2,
    "user-tuned Sheriff dodge reaction radius is saved immediately")
check(not dodge.SetRange(251) and dodge.MaxRange==120,
    "invalid distant reaction ranges are refused rather than creating an unbounded scan")
State.StyleMoves.Active = nil
sheriffRoot.CFrame.LookVector=vec(-1,0,0)
useMuzzle=true
muzzle.WorldCFrame.LookVector=vec(1,0,0)
ownRoot.Position=vec(70,0,0)
now+=2.3
tick()
check(calls==3 and dodge.Attempts==3,
    "aimed gun attachment triggers a dodge when Sheriff root faces away in first person")
State.StyleMoves.Active=nil
useMuzzle=false
sheriffRoot.CFrame.LookVector=vec(1,0,0)
ownRoot.Position=vec(20,0,0)
check(dodge.Stop(true) and not dodge.Enabled and State.Config.SheriffShotDodge==true,
    "reload cleanup disarms the old controller without clearing saved Sheriff dodge")
check(dodge.SetEnabled(true) and State.Config.SheriffShotDodge,
    "new instance can restore the persisted enabled state")
check(
	dodge.Stop() and not dodge.Enabled and not State.StyleMoves.Active and dodge.Status == "Off",
	"OFF stops only a dodge this controller owns"
)
check(State.Config.SheriffShotDodge==false,
    "intentional Sheriff dodge OFF is persisted for the next game")
State.StyleMoves.Active = { Kind = "Juke", SheriffDodge = false }
check(
	dodge.SetEnabled(true) and dodge.Stop() and State.StyleMoves.Active ~= nil,
	"stopping Sheriff dodge leaves another controller's juke alone"
)
State.StyleMoves.Active = nil
State.Running = false
local ok, reason = dodge.SetEnabled(true)
check(not ok and reason == "Hub is unloaded" and not dodge.Enabled, "cannot re-enable after hub unload")
print(string.format("%d Sheriff shot dodge assertions passed", passed))
