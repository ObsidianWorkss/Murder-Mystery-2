-- Network movement sampling for moving, jumping, reversing and teleporting dummies.
local meta={}
local function vector(x,y,z)
    return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},meta)
end
meta.__add=function(a,b)return vector(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
meta.__sub=function(a,b)return vector(a.X-b.X,a.Y-b.Y,a.Z-b.Z)end
meta.__div=function(a,b)return vector(a.X/b,a.Y/b,a.Z/b)end
meta.__mul=function(a,b)
    if type(a)=="number"then return vector(a*b.X,a*b.Y,a*b.Z)end
    return vector(a.X*b,a.Y*b,a.Z*b)
end
meta.__index=function(a,k)
    if k=="Magnitude"then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)end
    if k=="Unit"then local m=a.Magnitude return m>0 and a/m or vector(0,0,0)end
end
local Vector3={zero=vector(0,0,0),new=vector}
local fling={}
local function finite(v)
    return v.X==v.X and v.Y==v.Y and v.Z==v.Z
        and math.abs(v.X)<1e6 and math.abs(v.Y)<1e6 and math.abs(v.Z)<1e6
end

-- INSERT_MOVING_MOTION_OBSERVER

local count=0
local function check(ok,description)
    assert(ok,description)
    count+=1
    print("PASS: "..description)
end
local root={Position=vector(0,0,0)}
local record={}
check(observeMotion(record,root,0)==false and record.Motion.Samples==0,
    "first observation establishes an unmoving baseline")
observeMotion(record,root,.01)
root.Position=vector(.75,0,0)
check(not observeMotion(record,root,.055)
    and record.Motion.Velocity.X>10 and record.Motion.Velocity.X<20,
    "a packet step after idle frames measures walking speed over the full interval")
local firstSpeed=record.Motion.Velocity.X
observeMotion(record,root,.063)
check(math.abs(record.Motion.Velocity.X-firstSpeed)<.01
    and fling.MotionSource=="holding recent 3D movement",
    "unchanged render frames preserve the last confirmed movement direction")
root.Position=vector(1.5,0,0)
observeMotion(record,root,.105)
check(record.Motion.Velocity.X>12 and record.Motion.Velocity.X<20,
    "continued movement is not exaggerated by render FPS")
observeMotion(record,root,.145)
check(record.Motion.Velocity.X>0,"brief replication pause does not reset pursuit")
observeMotion(record,root,.23)
check(record.Motion.Velocity.Magnitude==0
    and fling.MotionSource=="target stationary",
    "movement decays to stationary after sustained lack of position changes")
root.Position=vector(.8,0,0)
observeMotion(record,root,.275)
check(record.Motion.Velocity.X < -10,
    "real direction reversal immediately overrides stale positive velocity")
root.Position=vector(0,1.2,0)
observeMotion(record,root,.325)
check(record.Motion.Velocity.X < -10 and record.Motion.Velocity.Y>15,
    "jumping and sideways direction changes preserve full 3D velocity")
root.Position=vector(0,1.2,300)
check(observeMotion(record,root,.375)
    and record.Motion.Reason=="abrupt position change"
    and record.Motion.Velocity.Magnitude==0,
    "large target teleport pauses contact instead of pursuing out of bounds")
for i=1,8 do observeMotion(record,root,.375+i*.05)end
check(record.Motion.Until==nil and record.Motion.Reason==nil,
    "stable post-teleport observations release the bounded motion hold")
local newer={Position=vector(0,1.2,300)}
check(observeMotion(record,newer,.825)
    and record.Motion.Reason=="root replaced",
    "replaced roots cannot inherit movement from the old character")
for i=1,8 do observeMotion(record,newer,.825+i*.05)end
check(record.Motion.Until==nil,"replaced-root hold clears after stable samples")
newer.Position=vector(6,1.2,300)
check(not observeMotion(record,newer,1.255)
    and record.Motion.Velocity.X>0,
    "the first movement packet after standing still resumes tracking")
newer.Position=vector(12,1.2,300)
check(not observeMotion(record,newer,1.28)
    and record.Motion.Velocity.X>150 and record.Motion.Velocity.X<300,
    "consecutive fast movement packets recover the actual high-speed direction")

print(("Moving target motion tests passed: %d"):format(count))
