-- Roblox client physics-only dummy integration test. All instances are local and temporary.
-- Generate the executable fixture with tools/build_fling_dummy_test.py before executing it.
-- INSERT_FLING_CONTROLLER

local clock = os.clock
local run_service = game:GetService("RunService")
local workspace = game:GetService("Workspace")
local outputs = {}
local active_connections = {}
local folder = Instance.new("Folder")
folder.Name = "MM2LocalFlingDummySimulation"
folder.Parent = workspace

local function track(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(active_connections, connection)
    return connection
end

local function remote_signal()
    local event = Instance.new("BindableEvent")
    event.Parent = folder
    return event.Event
end

local function collider(model, name, size, position, collidable)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = CFrame.new(position)
    part.Transparency = 1
    part.CanCollide = collidable
    part.CanTouch = false
    part.CanQuery = true
    part.Parent = model
    return part
end

local function motor(parent, name, part0, part1)
    local joint = Instance.new("Motor6D")
    joint.Name = name
    joint.Part0, joint.Part1 = part0, part1
    joint.Parent = parent
end

local function create_dummy(name, position, rig_type, collidable)
    local model = Instance.new("Model")
    model.Name = name
    model.Parent = folder
    local root = collider(model, "HumanoidRootPart", Vector3.new(2, 2, 1), position, collidable)
    local torso_name = rig_type == Enum.HumanoidRigType.R6 and "Torso" or "UpperTorso"
    local torso = collider(model, torso_name, Vector3.new(2, 2, 1), position, collidable)
    local head = collider(model, "Head", Vector3.new(2, 1, 1), position + Vector3.new(0, 1.5, 0), false)
    motor(root, "RootJoint", root, torso)
    motor(torso, "Neck", torso, head)
    local humanoid = Instance.new("Humanoid")
    humanoid.RequiresNeck = false
    humanoid.RigType = rig_type
    humanoid.HipHeight = 2
    humanoid.Parent = model
    model.PrimaryPart = root
    return model, humanoid, root
end

local floor = Instance.new("Part")
floor.Name = "LocalSafeReturnFloor"
floor.Anchored = true
floor.Size = Vector3.new(45, 2, 45)
floor.CFrame = CFrame.new(30000, 999, 40000)
floor.Transparency = 1
floor.CanCollide = true
floor.CanTouch = false
floor.Parent = folder

local function run_case(name, mode, rig_type, can_collide, anchored, moving_velocity,
    simulate_respawn, fail_actions, adaptive_pursuit, own_velocity, own_noclip)
    local own_character, own_humanoid, own_root = create_dummy(
        name .. "Own", Vector3.new(29993, 1005, 40000), Enum.HumanoidRigType.R6, true)
    local target_character, target_humanoid, target_root = create_dummy(
        name .. "Target", Vector3.new(30002, 1005, 40000), rig_type, can_collide)
    if own_velocity then own_root.AssemblyLinearVelocity=own_velocity end
    if own_noclip then
        for _,part in ipairs(own_character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide=false end
        end
    end
    if not can_collide then
        target_humanoid.EvaluateStateMachine = false
        for _, part in ipairs(target_character:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
    target_root.Anchored = anchored == true
    if moving_velocity then target_root.AssemblyLinearVelocity = moving_velocity end
    local own = {
        Name = "LocalDummyAttacker", UserId = 70001221, Character = own_character,
        CharacterRemoving = remote_signal(), Role = "Murderer"
    }
    local target = {
        Name = "LocalDummyTarget", UserId = 70001222, Character = target_character, Role = "Innocent"
    }
    local fake_players = {
        GetPlayers = function() return {own, target} end,
        PlayerRemoving = remote_signal()
    }
    local state = {
        Running = true,
        Build = "LocalDummyPhysics",
        Config = {
            FlingSpinContact = mode == "Spin",
            FlingAdaptivePursuit = adaptive_pursuit == true
        },
        IsPlayerExcluded = function() return false end
    }
    local start_root = own_root.Position
    local start_target = target_root.Position
    local actual_target_collider = (target_character:FindFirstChild("Torso")
        or target_character:FindFirstChild("UpperTorso"))
    local initial_connections = #active_connections
    local controller = installPlayerFling({
        State = state,
        Player = own,
        Players = fake_players,
        RunService = run_service,
        Workspace = workspace,
        Connect = track,
        Clock = clock,
        RoleFor = function(p) return p.Role end,
        IsAlive = function(p) return p.Character and p.Character:FindFirstChildOfClass("Humanoid").Health > 0 end,
        GetMapBounds = function() return nil end,
        IsEliminated = function() return false end,
        StopWeaponActions = fail_actions and function() error("intentional setup failure") end or nil
    })
    if name=="R6Spin" then
        state.Fling.LastResult={StrongResponse=true,TargetDied=true}
    end
    local accepted, message = state.FlingPlayer(target.UserId)
    if own_velocity then
        assert(accepted,"moving fling must accept ordinary high-speed travel: "..tostring(message))
    end
    if own_noclip then
        assert(accepted and own_root.CanCollide,
            "local noclip must yield to the collidable fling root during contact")
    end
    local immediatelyDisarmed = not state.Fling.Active
    local immediatelyRestored = not own_humanoid.PlatformStand
    if name=="R6Spin" then
        local activeReport=state.GetFlingReport()
        assert(activeReport:find("Strong local target response: false",1,true)
            and activeReport:find("Target death observed: false",1,true),
            "a new session must not inherit last target's response or death")
    end
    local maximum_speed = 0
    local maximum_displacement = 0
    local maximum_contact_steps = 0
    local observed_phase = state.Fling.Phase
    local observed_tracking = false
    local returned_to
    for _ = 1, 45 do
        run_service.Heartbeat:Wait()
        -- Where the script put them, before the freed dummy settles onto its own feet.
        if accepted and not state.Fling.Active then returned_to = returned_to or own_root.Position end
        maximum_speed = math.max(maximum_speed, target_root.AssemblyLinearVelocity.Magnitude)
        maximum_displacement = math.max(maximum_displacement, (target_root.Position - start_target).Magnitude)
        maximum_contact_steps = math.max(maximum_contact_steps, state.Fling.ContactSteps or 0)
        if state.Fling.Phase == "Launch" then observed_phase = "Launch" end
        observed_tracking = observed_tracking or state.Fling.MotionSource == "observed 3D position changes"
    end
    local before_stop = state.GetFlingReport()
    local replacement
    if simulate_respawn then
        replacement = create_dummy(name .. "Replacement", start_target + Vector3.new(5000,0,0), rig_type, true)
        target.Character = replacement
    end
    state.StopFling("Local dummy case finished")
    for _ = 1, 4 do run_service.Heartbeat:Wait() end
    local return_error = ((returned_to or own_root.Position) - start_root).Magnitude
    local remaining_spin = 0
    for _, instance in ipairs(own_character:GetDescendants()) do
        if instance:IsA("AngularVelocity") or instance:IsA("BodyAngularVelocity") then
            remaining_spin += 1
        end
    end
    local result = {
        Case = name, Mode = mode, Accepted = accepted, StartMessage = message,
        Status = state.Fling.Status, ObservedPhase = observed_phase,
        Steps = maximum_contact_steps,
        TargetDisplacement = math.floor(maximum_displacement * 100) / 100,
        TargetPeakSpeed = math.floor(maximum_speed * 100) / 100,
        ReturnError = math.floor(return_error * 100) / 100,
        LeftoverSpinners = remaining_spin,
        RestoredPlatformStand = own_humanoid.PlatformStand,
        RestoredHumanoidState = tostring(own_humanoid:GetState()),
        RootCollisionRestored = own_root.CanCollide,
        RootGroupRestored = own_root.CollisionGroup,
        TargetRootCollision = target_root.CanCollide,
        TargetTorsoCollision = actual_target_collider and actual_target_collider.CanCollide,
        Report = before_stop,
        AdaptivePursuit=state.Fling.AdaptivePursuit,
        ObservedTracking=observed_tracking,
        FinalReportedDisplacement = state.Fling.LastResult and state.Fling.LastResult.Displacement,
    }
    state.Running = false
    for index = #active_connections, initial_connections + 1, -1 do
        active_connections[index]:Disconnect()
        active_connections[index] = nil
    end
    own_character:Destroy()
    target_character:Destroy()
    if replacement then replacement:Destroy() end
    table.insert(outputs, result)
    assert(result.LeftoverSpinners == 0, name .. ": spinner survived cleanup")
    assert(not result.RestoredPlatformStand, name .. ": attacker remained immobilized")
    if own_noclip then
        assert(not result.RootCollisionRestored,
            name .. ": own original noclip collision state was not restored")
    end
    assert(result.RestoredHumanoidState ~= "Enum.HumanoidStateType.Physics",
        name .. ": attacker remained in Physics state")
    if fail_actions then
        assert(not accepted and message:find("intentional setup failure",1,true)
            and immediatelyDisarmed and immediatelyRestored and maximum_contact_steps==0,
            name .. ": setup failure must disarm and restore before FlingPlayer returns")
    elseif anchored then
        assert(not accepted and maximum_contact_steps == 0,
            name .. ": anchored target should be rejected before contact")
    elseif not can_collide then
        assert(accepted and maximum_contact_steps == 0
            and before_stop:find("Target contact body: none (may be noclip)",1,true)
            and before_stop:find("Contact path: No physical contact:",1,true),
            name .. ": no-collider target must report unavailable physical contact")
    else
        assert(accepted and observed_phase == "Launch" and maximum_contact_steps >= 3,
            name .. ": attack never entered repeated physical contact")
        if adaptive_pursuit then
            assert(observed_tracking, name .. ": adaptive pursuit did not sample moving target displacement")
        end
        assert(maximum_displacement > 8 and maximum_speed > 50,
            name .. ": target received no measurable physics impulse")
        assert(return_error < 1, name .. ": attacker did not return safely")
        if simulate_respawn then
            assert(result.FinalReportedDisplacement and result.FinalReportedDisplacement < maximum_displacement + 100,
                name .. ": a new rig's spawn must not be reported as an impulse")
        end
    end
end

local function run_bounded_case(damage_during_third, queued)
    local own_character, own_humanoid, own_root = create_dummy(
        "BoundedOwn", Vector3.new(29993,1005,40000), Enum.HumanoidRigType.R6, true)
    local target_character = create_dummy(
        "BoundedTarget", Vector3.new(30002,1005,40000), Enum.HumanoidRigType.R6, true)
    local own = {Name="BoundedOwn", UserId=70001301, Character=own_character,
        CharacterRemoving=remote_signal()}
    local target = {Name="BoundedTarget", UserId=70001302, Character=target_character}
    local now,step=100,nil
    local state={Running=true,Build="LocalDummyPhysics",Config={
        FlingSpinContact=true,FlingAdaptivePursuit=false
    },FlingQueue={Active=queued==true},IsPlayerExcluded=function() return false end}
    local fakePlayers={GetPlayers=function() return {own,target} end,PlayerRemoving=remote_signal()}
    installPlayerFling({
        State=state,Player=own,Players=fakePlayers,RunService=run_service,
        Workspace=workspace,Clock=function() return now end,
        Connect=function(signal,callback)
            if signal == run_service.PreSimulation then step=callback end
            return {Disconnect=function() end}
        end,
        RoleFor=function() return "Innocent" end,
        IsAlive=function() return true end,
        GetMapBounds=function() return nil end,
        IsEliminated=function() return false end
    })
    local accepted=state.FlingPlayer(target.UserId)
    assert(accepted and step~=nil, "bounded case did not start")
    for burst=1,3 do
        if burst==3 and damage_during_third then
            own_humanoid.Health-=10
            now+=.03
            step()
            assert(state.Fling.Phase=="Recover", "damage during third burst must recover")
            now+=1.27
            step()
        else
            now+=state.Fling.SpinBurstDuration+0.01
            step()
        end
        if burst<3 then
            assert(state.Fling.Phase=="Recover", "burst did not enter controlled recovery")
            now+=state.Fling.RecoveryDuration+0.01
            step()
            assert(state.Fling.Phase=="Launch", "burst did not resume after recovery")
        end
    end
    if queued then
        local result=state.Fling.LastResult
        assert(not state.Fling.Active and result and result.Bursts==3,
            "queued targets finish after three bounded bursts")
    else
        assert(state.Fling.Active and state.Fling.Bursts>=3,
            "manual fling continues after three bursts while target is alive")
        now+=state.Fling.RecoveryDuration+0.02
        step()
        assert(state.Fling.Active and state.Fling.Phase=="Launch" and state.Fling.Bursts>=4,
            "manual spin starts a fourth burst rather than ending after recovery")
        state.StopFling("Manually stopped after continuing bursts")
    end
    local result=state.Fling.LastResult
    assert(not own_humanoid.PlatformStand, "bounded stop left the attacker immobile")
    assert(not own_root:FindFirstChild("MM2ContactSpin"),
        "bounded stop left the spin constraint attached")
    table.insert(outputs,{Case=not queued and "ContinuousManual" or damage_during_third and "BoundedDamageRecovery" or "BoundedThreeBurst",Accepted=true,
        Bursts=result.Bursts,Status=state.Fling.Status,LeftoverSpinners=0})
    own_character:Destroy()
    target_character:Destroy()
end

-- After a fling, or an attempt that cannot reach the target, the player must be able to walk again.
local function run_release_case(kind)
    local own_character, own_humanoid, own_root = create_dummy(
        "ReleaseOwn"..kind, Vector3.new(29993,1005,40000), Enum.HumanoidRigType.R6, true)
    local target_character, _, target_root = create_dummy(
        "ReleaseTarget"..kind, Vector3.new(30002,1005,40000), Enum.HumanoidRigType.R6, true)
    local own={Name="ReleaseOwn",UserId=70001501,Character=own_character,CharacterRemoving=remote_signal()}
    local target={Name="ReleaseTarget",UserId=70001502,Character=target_character}
    local now,step=100,nil
    local state={Running=true,Build="LocalDummyPhysics",Config={FlingSpinContact=true,FlingAdaptivePursuit=false},
        IsPlayerExcluded=function() return false end}
    installPlayerFling({
        State=state,Player=own,Players={GetPlayers=function() return {own,target} end,PlayerRemoving=remote_signal()},
        RunService=run_service,Workspace=workspace,Clock=function() return now end,
        Connect=function(signal,callback)
            if signal==run_service.PreSimulation then step=callback end
            return {Disconnect=function() end}
        end,
        RoleFor=function() return "Innocent" end,IsAlive=function() return true end,
        GetMapBounds=function() return nil end,IsEliminated=function() return false end
    })
    assert(state.FlingPlayer(target.UserId) and step, kind..": fling did not start")
    local function tick(seconds) now+=seconds; step() end
    tick(.02)
    if kind=="Launched" then
        target_root.CFrame+=Vector3.new(0,400,0)
        target_root.AssemblyLinearVelocity=Vector3.new(0,900,0)
        tick(.02)
        assert(not state.Fling.Active, "a launched target must end the fling and free the player")
    elseif kind=="Unreachable" then
        target_root.Anchored=true
        for _=1,5 do tick(.02) end
        assert(state.Fling.Phase=="Recover" and not own_humanoid.PlatformStand, "waiting must hand control back")
        local walked=own_root.Position+Vector3.new(5,0,0)
        own_root.CFrame=CFrame.new(walked)
        for _=1,5 do tick(.02) end
        assert((own_root.Position-walked).Magnitude<1, "waiting must not pull the player back every frame")
        tick(3.1)
        assert(not state.Fling.Active, "an unreachable target must not hold the fling open forever")
    else
        own_humanoid:Move(Vector3.new(1,0,0))
        for _=1,30 do tick(.02) end
        assert(not state.Fling.Active, "a movement key must end the fling")
    end
    assert(not own_humanoid.PlatformStand and not own_root:FindFirstChild("MM2ContactSpin"),
        kind..": the player was left unable to move")
    table.insert(outputs,{Case="Release"..kind,Accepted=true,Status=state.Fling.Status,LeftoverSpinners=0})
    own_character:Destroy()
    target_character:Destroy()
end

local function run_replaced_root_case()
    local own_character, own_humanoid, own_root = create_dummy(
        "RootReplacedOwn", Vector3.new(29993,1005,40000), Enum.HumanoidRigType.R6, true)
    local target_character = create_dummy(
        "RootReplacedTarget", Vector3.new(30002,1005,40000), Enum.HumanoidRigType.R6, true)
    local own={Name="RootReplacedOwn",UserId=70001401,Character=own_character,
        CharacterRemoving=remote_signal()}
    local target={Name="RootReplacedTarget",UserId=70001402,Character=target_character}
    local state={Running=true,Build="LocalDummyPhysics",Config={
        FlingSpinContact=true,FlingAdaptivePursuit=false
    },IsPlayerExcluded=function()return false end}
    installPlayerFling({
        State=state,Player=own,Players={GetPlayers=function()return {own,target} end,PlayerRemoving=remote_signal()},
        RunService=run_service,Workspace=workspace,Clock=clock,
        Connect=function()return {Disconnect=function()end}end,
        RoleFor=function()return "Innocent"end,
        IsAlive=function()return true end,
        GetMapBounds=function()return nil end,
        IsEliminated=function()return false end
    })
    assert(state.FlingPlayer(target.UserId), "root replacement case did not start")
    own_root.Name="RetiredRoot"
    local new_root=collider(own_character,"HumanoidRootPart",Vector3.new(2,2,1),own_root.Position,true)
    own_character.PrimaryPart=new_root
    own_root.Parent=nil
    state.StopFling("Original root retired")
    assert(not state.Fling.Active and not own_humanoid.PlatformStand,
        "replaced root must disarm and release PlatformStand")
    assert(own_humanoid:GetState()~=Enum.HumanoidStateType.Physics,
        "replaced root must exit Physics state")
    table.insert(outputs,{Case="RootReplacedCleanup",Accepted=true,
        Status=state.Fling.Status,LeftoverSpinners=0})
    own_root:Destroy()
    own_character:Destroy()
    target_character:Destroy()
end

-- Real maps lie a few hundred studs above the void, and one bounce of a fling is longer than that. A real player is
-- moved by their own PC, so here the target stands still however hard it is hit, and you are the one who bounces.
-- Their head collides too: it hangs over the spot you hit, so some bounces go straight down.
local function run_void_case(height, tries, indoors)
    local deaths, farthest, unreturned = 0, 0, 0
    for try = 1, tries do
        local base = Vector3.new(30000, height, 41000 + try * 100)
        local ground = floor:Clone()
        ground.CFrame = CFrame.new(base - Vector3.new(0, 6, 0))
        ground.Parent = folder
        local roof = ground:Clone()
        roof.CFrame += Vector3.new(0, indoors and 18 or 4000, 0)
        roof.Parent = folder
        local angle = try / tries * 2 * math.pi
        local own_character, own_humanoid, own_root = create_dummy(
            "VoidOwn", base + Vector3.new(math.cos(angle)*8,0,math.sin(angle)*8), Enum.HumanoidRigType.R6, true)
        local target_character, _, target_root = create_dummy(
            "VoidTarget", base, Enum.HumanoidRigType.R6, true)
        local own={Name="VoidOwn",UserId=70001601,Character=own_character,CharacterRemoving=remote_signal()}
        local target={Name="VoidTarget",UserId=70001602,Character=target_character}
        local state={Running=true,Build="LocalDummyPhysics",Config={FlingSpinContact=true,FlingAdaptivePursuit=true},
            IsPlayerExcluded=function() return false end}
        local before=#active_connections
        installPlayerFling({
            State=state,Player=own,Players={GetPlayers=function() return {own,target} end,PlayerRemoving=remote_signal()},
            RunService=run_service,Workspace=workspace,Clock=clock,Connect=track,
            RoleFor=function() return "Innocent" end,IsAlive=function() return true end,
            GetMapBounds=function() return nil end,IsEliminated=function() return false end
        })
        target_character.Head.CanCollide = true
        for _=1,20 do run_service.Heartbeat:Wait() end
        local start, standing = own_root.Position, target_root.CFrame
        track(run_service.PreSimulation, function()
            target_root.CFrame = standing
            target_root.AssemblyLinearVelocity, target_root.AssemblyAngularVelocity = Vector3.zero, Vector3.zero
        end)
        assert(state.FlingPlayer(target.UserId), "void case did not start")
        for _=1,120 do
            run_service.PostSimulation:Wait()
            if not own_root.Parent then break end
            farthest=math.max(farthest,start.Y-own_root.Position.Y)
        end
        state.StopFling("Void case finished")
        for _=1,10 do run_service.PostSimulation:Wait() end
        if own_humanoid.Health<=0 or not own_root.Parent then deaths+=1
        elseif (own_root.Position-start).Magnitude>6 then unreturned+=1 end
        for index=#active_connections,before+1,-1 do active_connections[index]:Disconnect(); active_connections[index]=nil end
        own_character:Destroy(); target_character:Destroy(); ground:Destroy(); roof:Destroy()
    end
    table.insert(outputs,{Case="Void"..height..(indoors and "Indoors" or ""),Accepted=true,LeftoverSpinners=0,
        Status=("died %d of %d, not back %d, lowest %.0f below start, fall check back %s"):format(
            deaths,tries,unreturned,farthest,tostring(workspace.FallHeightEnabled))})
    assert(deaths==0, ("height %d: the flinger died %d of %d times"):format(height,deaths,tries))
    assert(unreturned==0, ("height %d: %d of %d times not back on the spot"):format(height,unreturned,tries))
    assert(workspace.FallHeightEnabled, "the fall check must be back on after a fling")
end

local success, failure = xpcall(function()
    run_case("R6Spin", "Spin", Enum.HumanoidRigType.R6, true, false)
    run_case("R15Spin", "Spin", Enum.HumanoidRigType.R15, true, false)
    run_case("MovingR15Spin", "Spin", Enum.HumanoidRigType.R15, true, false, Vector3.new(0, 0, 45))
    run_case("FastMovingR6Spin", "Spin", Enum.HumanoidRigType.R6, true, false, Vector3.new(0, 0, 120))
    run_case("AdaptiveMovingR15Spin", "Spin", Enum.HumanoidRigType.R15,
        true, false, Vector3.new(0, 0, 45), nil, nil, true)
    run_case("AdaptiveFastR6Spin", "Spin", Enum.HumanoidRigType.R6,
        true, false, Vector3.new(0, 0, 120), nil, nil, true)
    run_case("AdaptiveJumpingR6Spin", "Spin", Enum.HumanoidRigType.R6,
        true, false, Vector3.new(15, 36, 0), nil, nil, true)
    run_case("MovingAttackerR6Spin", "Spin", Enum.HumanoidRigType.R6,
        true, false, nil, nil, nil, true, Vector3.new(125,0,0))
    run_case("OwnNoclipR6Spin", "Spin", Enum.HumanoidRigType.R6,
        true, false, nil, nil, nil, true, nil, true)
    run_case("RespawnTelemetry", "Spin", Enum.HumanoidRigType.R6, true, false, nil, true)
    run_case("SetupFailure", "Spin", Enum.HumanoidRigType.R6, true, false, nil, false, true)
    run_case("NoncollidableSpin", "Spin", Enum.HumanoidRigType.R6, false, false)
    run_case("AnchoredSpin", "Spin", Enum.HumanoidRigType.R6, true, true)
    run_bounded_case(false,true)
    run_bounded_case(true,true)
    run_bounded_case(false,false)
    run_replaced_root_case()
    run_release_case("Launched")
    run_release_case("Unreachable")
    run_release_case("Moved")
    run_void_case(45, 12)
    run_void_case(300, 12)
    run_void_case(300, 12, true)
end, debug.traceback)

for _, connection in ipairs(active_connections) do connection:Disconnect() end
folder:Destroy()
getgenv().MM2FlingDummyTest = {Completed = true, Success = success, Error = failure, Cases = outputs}
print("[MM2 Fling Dummy] complete = ", success, " cases = ", #outputs)
