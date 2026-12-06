-- F3 fake-death ragdoll, adapted from the owner's V4 combined loader.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local env = (type(getgenv) == "function" and getgenv()) or _G

if env.FakeDeadF3 and type(env.FakeDeadF3.Stop) == "function" then
	env.FakeDeadF3.Stop()
end

local active = false
local saved
local lastToggle = 0
local keyConnection
local respawnConnection
local cameraConnection

local function findFloor(position, character)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	local hit = workspace:Raycast(position + Vector3.new(0, 3, 0), Vector3.new(0, -30, 0), params)
	return hit and hit.Normal.Y >= 0.65 and hit.Position or nil
end

local function standUp()
	active = false
	if cameraConnection then
		cameraConnection:Disconnect()
		cameraConnection = nil
	end

	local s = saved
	saved = nil
	if not s then
		return
	end

	if s.died then
		s.died:Disconnect()
	end
	local hum = s.humanoid
	local root = s.root
	local alive = hum and hum.Parent and hum.Health > 0
	if alive then
		for joint, oldEnabled in pairs(s.joints) do
			if joint.Parent then
				joint.Enabled = oldEnabled
			end
		end
		for part, oldCollision in pairs(s.collisions) do
			if part.Parent then
				part.CanCollide = oldCollision
			end
		end
		hum.RequiresNeck = s.requiresNeck
		hum.PlatformStand = s.platformStand
		hum.AutoRotate = s.autoRotate

		if root and root.Parent then
			local floor = findFloor(root.Position, s.character)
			local y = floor and floor.Y + 3.15 or root.Position.Y + 1.6
			s.character:PivotTo(CFrame.new(root.Position.X, y, root.Position.Z) * s.rotation)
			for _, part in ipairs(s.character:GetDescendants()) do
				if part:IsA("BasePart") then
					part.AssemblyLinearVelocity = Vector3.zero
					part.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end
	end

	if s.rootSocket then
		s.rootSocket:Destroy()
	end
	for _, joint in ipairs(s.noCollision) do
		if joint.Parent then
			joint:Destroy()
		end
	end
	if alive then
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
	end

	local camera = workspace.CurrentCamera
	if camera and s.anchor and camera.CameraSubject == s.anchor then
		camera.CameraSubject = (s.cameraSubject and s.cameraSubject.Parent and s.cameraSubject) or hum
		camera.CameraType = s.cameraType
	end
	if s.anchor then
		s.anchor:Destroy()
	end
end

local function fakeDeath()
	local hub = env.MM2Assist
	if hub and hub.FakeLagWalk and hub.FakeLagWalk.Stop then
        hub.FakeLagWalk.Stop(true) -- The temporary ragdoll must not erase saved fake-walk preference.
	end
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local pelvis = character and character:FindFirstChild("LowerTorso")
	local camera = workspace.CurrentCamera
	if not (hum and hum.Health > 0 and root and pelvis and camera) then
		warn("[MM2 fake death] R15 character not ready")
		return
	end

	local a0 = root:FindFirstChild("RootRigAttachment")
	local a1 = pelvis:FindFirstChild("RootRigAttachment")
	if not (a0 and a1) then
		warn("[MM2 fake death] Rig attachments missing")
		return
	end

	local s = {
		character = character,
		humanoid = hum,
		root = root,
		platformStand = hum.PlatformStand,
		autoRotate = hum.AutoRotate,
		requiresNeck = hum.RequiresNeck,
		rotation = root.CFrame.Rotation,
		cameraSubject = camera.CameraSubject,
		cameraType = camera.CameraType,
		joints = {},
		collisions = {},
		noCollision = {},
	}
	saved = s
	s.died = hum.Died:Connect(standUp)
	local anchor = Instance.new("Part")
	anchor.Name = "FakeDeadStableCameraPoint"
	anchor.Size = Vector3.new(0.25, 0.25, 0.25)
	anchor.Anchored = true
	anchor.Transparency = 1
	anchor.CanCollide = false
	anchor.CanTouch = false
	anchor.CanQuery = false
	anchor.CFrame = CFrame.new(root.Position)
	anchor.Parent = workspace
	s.anchor = anchor

	camera.CameraType = Enum.CameraType.Custom
	camera.CameraSubject = anchor
	cameraConnection = RunService.RenderStepped:Connect(function()
		if active and camera.CameraSubject ~= anchor then
			camera.CameraType = Enum.CameraType.Custom
			camera.CameraSubject = anchor
		end
	end)

	hum.RequiresNeck = false
	hum.PlatformStand = true
	hum.AutoRotate = false
	local floor = findFloor(root.Position, character)
	if floor and root.Position.Y - floor.Y < 12 then
		character:PivotTo(
			CFrame.new(root.Position.X, floor.Y + 2.2, root.Position.Z) * s.rotation * CFrame.Angles(math.rad(87), 0, 0)
		)
	else
		character:PivotTo(root.CFrame * CFrame.Angles(math.rad(87), 0, 0))
	end

	local socket = Instance.new("BallSocketConstraint")
	socket.Name = "FakeDeadRootSocket"
	socket.Attachment0 = a0
	socket.Attachment1 = a1
	socket.LimitsEnabled = false
	socket.Parent = pelvis
	s.rootSocket = socket

	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("AnimationConstraint") then
			s.joints[part] = part.Enabled
			part.Enabled = false
		elseif part:IsA("BallSocketConstraint") and part ~= socket then
			s.joints[part] = part.Enabled
			part.Enabled = true
		elseif part:IsA("BasePart") and part.Parent == character then
			s.collisions[part] = part.CanCollide
			part.CanCollide = part ~= root
			part.AssemblyLinearVelocity = Vector3.zero
			part.AssemblyAngularVelocity = Vector3.zero
		end
	end

	for _, joint in ipairs(character:GetDescendants()) do
		if joint:IsA("BallSocketConstraint") and joint.Attachment0 and joint.Attachment1 then
			local p0 = joint.Attachment0:FindFirstAncestorOfClass("BasePart")
			local p1 = joint.Attachment1:FindFirstAncestorOfClass("BasePart")
			if p0 and p1 and p0 ~= p1 then
				local noCollision = Instance.new("NoCollisionConstraint")
				noCollision.Part0 = p0
				noCollision.Part1 = p1
				noCollision.Parent = root
				s.noCollision[#s.noCollision + 1] = noCollision
			end
		end
	end
	hum:ChangeState(Enum.HumanoidStateType.Physics)
	active = true
end

local function toggle()
	if os.clock() - lastToggle < 0.35 then
		return
	end
	lastToggle = os.clock()
	local ok, failure = pcall(function()
		if active then
			standUp()
		else
			fakeDeath()
		end
	end)
	if not ok then
		warn("[MM2 fake death] " .. tostring(failure))
		pcall(standUp)
	end
	print("[MM2 fake death] " .. (active and "ON" or "OFF"))
end

keyConnection = UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.F3 then
		toggle()
	end
end)
respawnConnection = player.CharacterRemoving:Connect(standUp)

local controller
controller = {
	Toggle = toggle,
	IsActive = function()
		return active
	end,
	Stop = function()
		standUp()
		keyConnection:Disconnect()
		respawnConnection:Disconnect()
		if env.FakeDeadF3 == controller then
			env.FakeDeadF3 = nil
		end
	end,
}
env.FakeDeadF3 = controller
print("[MM2 fake death] F3 installed")
return controller
