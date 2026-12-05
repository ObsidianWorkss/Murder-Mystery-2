-- F10 toggles murderer-only reach. F9 switches adaptive/fixed distance.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local env = (type(getgenv) == "function" and getgenv()) or _G
local hub = env.MM2Assist

assert(game.PlaceId == 142823291, "MM2 reach: incorrect place")
assert(
	hub
		and hub.Running
		and type(hub.SetKillAura) == "function"
		and type(hub.SetKillAuraRange) == "function"
		and type(hub.IsCombatTarget) == "function",
	"MM2 reach: main hub is not ready"
)

if env.MM2CombinedReach and type(env.MM2CombinedReach.Stop) == "function" then
	env.MM2CombinedReach.Stop()
end
if env.MM2DynamicReach and type(env.MM2DynamicReach.Stop) == "function" then
	env.MM2DynamicReach:Stop()
end
if env.MM2HitboxToggle then
	env.MM2HitboxToggle:Disconnect()
	env.MM2HitboxToggle = nil
end
if env.__NearbyMurdererReach and type(env.__NearbyMurdererReach.Unload) == "function" then
	env.__NearbyMurdererReach.Unload()
end

local previous = {
	Range = hub.Config.KillAuraRange,
	Reach = hub.Config.AuraReachRange,
	Extended = hub.Config.AuraExtendedReach,
	Mode = hub.Config.KillAuraTargetMode,
}

local reach = {
	Running = true,
	Enabled = true,
	Dynamic = true,
	Radius = 8,
	MaxRadius = 8,
	MinRadius = 5.5,
	Nearby = 0,
	Status = "Waiting for murderer knife",
	Activations = 0,
	RangeUpdates = 0,
}
env.MM2CombinedReach = reach

local function applyRange(value)
	if math.abs(hub.Config.KillAuraRange - value) >= 0.05 then
		local ok, reason = hub.SetKillAuraRange(value)
		if ok == false then
			warn("[MM2 reach] Range update rejected: " .. tostring(reason))
			return
		end
		reach.RangeUpdates += 1
	end
	reach.Radius = hub.Config.KillAuraRange
end

local function knifeAvailable(character)
	local backpack = player:FindFirstChildOfClass("Backpack")
	return character:FindFirstChild("Knife") ~= nil or backpack ~= nil and backpack:FindFirstChild("Knife") ~= nil
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude

local function scan(character, root)
	local nearest = math.huge
	local speed = 0
	local crowded = 0
	local records = {}
	local ownVelocity = root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
	rayParams.FilterDescendantsInstances = { character }

	for _, other in ipairs(Players:GetPlayers()) do
		if other ~= player and not hub.IsPlayerExcluded(other) then
			local target = other.Character
			local humanoid = target and target:FindFirstChildOfClass("Humanoid")
			local targetRoot = target and target:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and targetRoot and hub.IsCombatTarget("Knife", other) then
				local offset = targetRoot.Position - root.Position
				local distance = offset.Magnitude
				if distance < 14 then
					crowded += 1
				end
				if distance < nearest then
					nearest = distance
					local targetVelocity = targetRoot.AssemblyLinearVelocity * Vector3.new(1, 0, 1)
					speed = ownVelocity.Magnitude + targetVelocity.Magnitude
				end
				records[#records + 1] = { Character = target, Offset = offset, Distance = distance }
			end
		end
	end

	local radius = 5.5 + math.clamp(speed / 30, 0, 1) * 2
	if crowded > 1 then
		radius -= 0.5
	end
	radius = math.clamp(radius, reach.MinRadius, reach.MaxRadius)
	return records, radius
end

local function hasVisibleTarget(origin, records, radius)
	for _, record in ipairs(records) do
		if record.Distance <= radius then
			local hit = workspace:Raycast(origin, record.Offset, rayParams)
			if hit == nil or hit.Instance:IsDescendantOf(record.Character) then
				return true
			end
		end
	end
	return false
end

local function setAura(value)
	if hub.Config.KillAura == value then
		return
	end
	local ok, reason = hub.SetKillAura(value)
	if ok ~= false and value then
		reach.Activations += 1
	elseif ok == false and value then
		reach.Status = "Aura unavailable: " .. tostring(reason)
	end
end

function reach.Stop()
	if not reach.Running then
		return
	end
	reach.Running = false
	if reach.Input then
		reach.Input:Disconnect()
	end
	if env.MM2Assist == hub and hub.Running then
		setAura(false)
		hub.SetKillAuraRange(previous.Range)
		hub.SetAuraReachRange(previous.Reach)
		hub.SetAuraExtendedReach(previous.Extended)
		hub.SetKillAuraTargetMode(previous.Mode)
	end
	if env.MM2CombinedReach == reach then
		env.MM2CombinedReach = nil
	end
	reach.Status = "Stopped"
	print("[MM2 reach] Unloaded")
end

reach.Input = UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.F10 then
		reach.Enabled = not reach.Enabled
		if not reach.Enabled then
			setAura(false)
		end
		print("[MM2 reach] " .. (reach.Enabled and "ON" or "OFF") .. " (F10)")
	elseif input.KeyCode == Enum.KeyCode.F9 then
		reach.Dynamic = not reach.Dynamic
		print("[MM2 reach] Dynamic " .. (reach.Dynamic and "ON" or "OFF") .. " (F9)")
	end
end)

hub.SetKillAura(false)
hub.SetKillAuraTargetMode("All eligible")
applyRange(reach.MaxRadius)

task.spawn(function()
	local lastRangeUpdate = -math.huge
	local lastAuraAttempt = -math.huge
	while reach.Running do
		if env.MM2Assist ~= hub or not hub.Running then
			reach.Stop()
			break
		end

		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if
			not reach.Enabled
			or not character
			or not humanoid
			or not root
			or humanoid.Health <= 0
			or humanoid.PlatformStand
			or not knifeAvailable(character)
		then
			if hub.Config.KillAura then
				setAura(false)
			end
			reach.Nearby = 0
			reach.Status = not reach.Enabled and "Disabled" or "Waiting for murderer knife"
		else
			local targets, ideal = scan(character, root)
			local wanted = reach.Dynamic and ideal or reach.MaxRadius
			local now = os.clock()
			if now - lastRangeUpdate > 0.8 then
				local blended = reach.Radius + (wanted - reach.Radius) * 0.5
				local rounded = math.clamp(math.floor(blended * 2 + 0.5) / 2, reach.MinRadius, reach.MaxRadius)
				if math.abs(rounded - reach.Radius) >= 0.5 then
					applyRange(rounded)
					lastRangeUpdate = now
				end
			end
			local visible = hasVisibleTarget(root.Position, targets, reach.Radius)
			reach.Nearby = #targets
			reach.Status = visible and "Target in range" or "Armed; no target in range"
			if not visible then
				setAura(false)
			elseif not hub.Config.KillAura and now - lastAuraAttempt >= 0.6 then
				lastAuraAttempt = now
				setAura(true)
			end
		end
		task.wait(0.15)
	end
end)

print("[MM2 reach] Loaded | F10 hitbox ON/OFF | F9 dynamic ON/OFF | 5.5–8 studs")
return reach
