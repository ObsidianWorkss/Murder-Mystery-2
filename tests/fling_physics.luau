local passed = 0
local function check(condition, message)
    assert(condition, message)
    passed += 1
    print("PASS: " .. message)
end

local Vector3 = {
    new = function(x, y, z)
        return {X = x, Y = y, Z = z}
    end
}
local Enum = {
    ActuatorRelativeTo = {World = "World"},
    HumanoidStateType = {Physics = "Physics"}
}
local PhysicalProperties = {
    new = function(density, friction, elasticity)
        return {Density = density, Friction = friction, Elasticity = elasticity}
    end
}
local Instance = {
    new = function(kind)
        return {
            ClassName = kind,
            Destroy = function(self)
                self.Destroyed = true
            end
        }
    end
}
local fling = {
    Phase = "Idle",
    LaunchSpeed = 1100,
    LiftSpeed = 450,
    RecoveryDuration = 0.18,
    Bursts = 0
}
local function describe(message)
    fling.Status = message
end

-- INSERT_SPINNER_CLEANUP
-- INSERT_BEGIN_BURST

local function fixture(mode)
    local root = {Parent = true, CanCollide = false, CollisionGroup = "Characters"}
    local limb = {Parent = true, CanCollide = true, Massless = false}
    local humanoid = {
        AutoRotate = true,
        PlatformStand = false,
        ChangeState = function(self, state)
            self.ChangedTo = state
        end
    }
    local record = {
        Mode = mode,
        Humanoid = humanoid,
        Root = root,
        AutoRotate = true,
        Target = {Name = "Target"},
        BodyProperties = {
            {Part = root},
            {Part = limb}
        }
    }
    return record, root, limb, humanoid
end

do
    local record, root, limb, humanoid = fixture("Spin")
    beginBurst(record, 12)
    check(record.Phase == "Launch" and fling.Phase == "Launch", "spin starts a launch")
    check(root.CanCollide and root.CollisionGroup == "Default", "spin enables a physical root collider")
    check(humanoid.PlatformStand and not humanoid.AutoRotate, "normal Humanoid movement stops fighting the spin")
    check(humanoid.ChangedTo == Enum.HumanoidStateType.Physics, "spin explicitly enters physics state")
    check(record.Spinner.ClassName == "AngularVelocity", "spin uses current AngularVelocity constraint")
    check(record.Spinner.Attachment0 == record.SpinAttachment, "spin attaches its torque to the root")
    check(record.SpinAttachment.Parent == root and record.Spinner.Parent == root, "spin attaches both objects to the root")
    check(record.Spinner.RelativeTo == Enum.ActuatorRelativeTo.World, "spin torque is expressed in world space")
    check(record.Spinner.MaxTorque > 0 and record.Spinner.MaxTorque < math.huge,
        "spin torque stays finite instead of using infinite solver forces")
    check(record.Spinner.AngularVelocity.Y > 0 and record.Spinner.AngularVelocity.Y < 1000,
        "spin uses a strong, finite angular speed")
    check(limb.Massless and not limb.CanCollide, "other body parts cannot fight the contact collider")
    local oldSpinner, oldAttachment = record.Spinner, record.SpinAttachment
    clearSpinner(record)
    check(oldSpinner.Destroyed and oldAttachment.Destroyed and not record.Spinner and not record.SpinAttachment,
        "stop removes both spin objects")
end

do
    local record, root, _, humanoid = fixture("Outward")
    beginBurst(record, 15)
    check(humanoid.PlatformStand and not humanoid.AutoRotate, "outward mode retains its existing Humanoid suspension")
    check(humanoid.ChangedTo == nil, "outward mode does not adopt the spin-only Physics state")
    check(record.Spinner.ClassName == "AngularVelocity" and record.Spinner.MaxTorque == 8000000,
        "outward mode retains its original torque configuration")
    clearSpinner(record)
end

do
    local record, _, _, humanoid = fixture("Downward")
    beginBurst(record, 20)
    check(humanoid.ChangedTo == nil, "downward mode retains its existing Humanoid state behavior")
    check(record.Spinner.AngularVelocity.X == 260 and record.Spinner.AngularVelocity.Z == 260,
        "downward mode retains its original torque axes")
    clearSpinner(record)
end

print(("Fling physics tests passed: %d"):format(passed))
