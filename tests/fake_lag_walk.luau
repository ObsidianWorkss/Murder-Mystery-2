-- Standalone test fixture for the production fake-lag walking animation.
local passed = 0
local function check(ok, message)
	assert(ok, message)
	passed += 1
	print("PASS: " .. message)
end

local walkAnimation = { AnimationId = "rbxassetid://707897309" }
function walkAnimation:IsA(class)
	return class == "Animation"
end
local runAnimation = { AnimationId = "rbxassetid://86891955109302" }
function runAnimation:IsA(class)
	return class == "Animation"
end
local walkFolder = {
	GetChildren = function()
		return { walkAnimation }
	end,
}
local runFolder = {
	GetChildren = function()
		return { runAnimation }
	end,
}
local noRun = false
local animate = {
	FindFirstChild = function(_, name)
		if name == "run" and not noRun then
			return runFolder
		end
		if name == "walk" then
			return walkFolder
		end
	end,
}

local trackCount, tracks = 0, {}
local failLoad = false
local animator = {}
local sampledRate = 1.1727
function animator:GetPlayingAnimationTracks()
	return {
		{ Animation = runAnimation, WeightCurrent = 1, Speed = sampledRate },
		{ Animation = walkAnimation, WeightCurrent = 0.0001, Speed = sampledRate },
	}
end
function animator:LoadAnimation(animation)
	if failLoad then
		error("load rejected")
	end
	trackCount += 1
	local track = { Animation = animation, IsPlaying = false, Destroyed = false }
	function track:Play(fade, weight, speed)
		self.IsPlaying = true
		self.Speed = speed
		self.Fade = fade
		self.Weight = weight
	end
	function track:Stop()
		self.IsPlaying = false
	end
	function track:AdjustSpeed(speed)
		self.Speed = speed
	end
	function track:Destroy()
		self.Destroyed = true
	end
	tracks[#tracks + 1] = track
	return track
end
local deathCallback
local died = {
	Connect = function(_, callback)
		deathCallback = callback
		return {
			Disconnect = function()
				deathCallback = nil
			end,
		}
	end,
}
local rig = "R15"
local healthy = true
local hum = { Died = died, WalkSpeed = 16 }
setmetatable(hum, {
	__index = function(_, key)
		if key == "RigType" then
			return rig
		end
		if key == "Health" then
			return healthy and 100 or 0
		end
	end,
})
function hum:FindFirstChildOfClass(class)
	if class == "Animator" then
		return animator
	end
end
local char = {}
function char:FindFirstChildOfClass(class)
	if class == "Humanoid" then
		return hum
	end
end
function char:FindFirstChild(name)
	if name == "Animate" then
		return animate
	end
end
local player = { Character = char, CharacterRemoving = {}, CharacterAdded = {} }
local saves=0
local State = { Running = true, Pose = { Playing = false },
    Config={FakeLagWalk=false,FakeLagWalkSpeed=1} }
State.SaveSettings=function() saves+=1; return true end
local task={
    defer=function(callback) callback() end,
    delay=function(_,callback) callback() end,
}
local signals = {}
local connect = function(signal, callback)
	signals[signal] = callback
	return {
		Disconnect = function()
			signals[signal] = nil
		end,
	}
end
local Enum = { HumanoidRigType = { R15 = "R15" }, AnimationPriority = { Movement = "Movement" } }
local Instance = {
	new = function(class)
		assert(class == "Animation")
		return {
			Destroyed = false,
			Destroy = function(self)
				self.Destroyed = true
			end,
		}
	end,
}

-- INSERT_FAKE_LAG_WALK
local fakeWalk = State.FakeLagWalk
check(fakeWalk.Enabled == false and fakeWalk.Status == "Off", "effect starts off")
check(fakeWalk.SetEnabled(true) and fakeWalk.Enabled, "effect can start with valid R15 Animator")
check(State.Config.FakeLagWalk and saves==1,"enabling the effect saves its preference")
check(
	fakeWalk.Track
		and fakeWalk.Track.IsPlaying
		and fakeWalk.Track.Looped
		and fakeWalk.Track.Priority == Enum.AnimationPriority.Movement,
	"animation plays, loops and overrides default idle"
)
check(
	fakeWalk.AnimationId == "rbxassetid://86891955109302" and math.abs(fakeWalk.Track.Speed - sampledRate) < 0.001,
	"the natural run asset and measured live playback rate are used"
)
check(
    fakeWalk.SetSpeedMultiplier(1.5) and math.abs(fakeWalk.Track.Speed - sampledRate * 1.5) < 0.001,
    "speed adjustment changes animation playback without moving the character"
)
check(State.Config.FakeLagWalkSpeed==1.5,"playback speed is saved separately from the effect")
check(
	fakeWalk.SetSpeedMultiplier(1) and math.abs(fakeWalk.Track.Speed - sampledRate) < 0.001,
	"speed adjustment can return to normal 1x speed"
)
check(not fakeWalk.SetSpeedMultiplier(0 / 0), "invalid speed multipliers are rejected")
check(fakeWalk.SetEnabled(true) and trackCount == 1, "repeated ON does not create duplicate animation tracks")
local first = fakeWalk.Track
check(
	fakeWalk.SetEnabled(false) and not fakeWalk.Enabled and first.Destroyed and not first.IsPlaying,
	"OFF stops and destroys the track"
)
check(
	fakeWalk.AnimationId == nil and fakeWalk.Track == nil and deathCallback == nil,
	"OFF clears animation references and death listener"
)
check(fakeWalk.SetEnabled(true) and deathCallback ~= nil, "restart installs a character death listener")
local diedHandler = deathCallback
diedHandler()
check(not fakeWalk.Enabled and fakeWalk.Track == nil, "character death automatically stops effect")
check(State.Config.FakeLagWalk,"character death does not erase saved effect preference")
signals[player.CharacterAdded]()
check(fakeWalk.Enabled,"saved effect automatically resumes on an eligible respawn")
fakeWalk.SetEnabled(false)
check(fakeWalk.SetEnabled(true), "effect can restart after death cleanup")
signals[player.CharacterRemoving]()
check(not fakeWalk.Enabled and fakeWalk.Track == nil, "character removal automatically stops effect")
check(State.Config.FakeLagWalk,"character removal preserves saved effect preference")
noRun = true
check(
	fakeWalk.SetEnabled(true) and fakeWalk.AnimationId == walkAnimation.AnimationId,
	"walk animation is used only when the character has no run slot"
)
fakeWalk.Stop()
noRun = false
rig = "R6"
local ok, reason = fakeWalk.SetEnabled(true)
check(not ok and reason:find("R15") ~= nil and not fakeWalk.Enabled, "non-R15 rigs are rejected")
rig = "R15"
healthy = false
ok, reason = fakeWalk.SetEnabled(true)
check(not ok and not fakeWalk.Enabled, "dead characters are rejected")
healthy = true
failLoad = true
ok, reason = fakeWalk.SetEnabled(true)
check(not ok and reason:find("load") ~= nil and not fakeWalk.Enabled, "load failures do not falsely enable effect")
failLoad = false
check(fakeWalk.SetEnabled(true) and fakeWalk.Enabled, "effect recovers after an animation load failure")
fakeWalk.Stop()
check(not fakeWalk.Enabled and fakeWalk.Track == nil, "Stop helper fully restores normal animation")
print(string.format("%d fake-lag-walk assertions passed", passed))
