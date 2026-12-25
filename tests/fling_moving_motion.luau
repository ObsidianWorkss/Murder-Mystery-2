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
local C={Workspace={Gravity=196.2}}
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

-- INSERT_SWEEP_LEAD
-- Every spot the sweep visits for one motion, against where the target really is after the network delay.
local function closest(motion,drop,truth)
    local best,lowest=math.huge,math.huge
    for tick=0,40 do
        local lead=sweepLead(motion,(tick+.5)/45,.15,.5,drop,196.2,50)
        best=math.min(best,(lead-truth).Magnitude); lowest=math.min(lowest,lead.Y)
    end
    return best,lowest
end
local delay=.33
check(closest({Velocity=vector(0,0,0)},0,vector(0,0,0))==0,"a standing target is hit dead on")
check(closest({Velocity=vector(16,0,0)},0,vector(16*delay,0,0))<1,"a runner is met where the delay has taken them")
check(closest({Velocity=vector(0,40,0),Falls=1},2,vector(0,40*delay-98.1*delay^2,0))<1.3,"a jumper is met on the arc, not above it")
local _,lowest=closest({Velocity=vector(0,-60,0),Falls=1},3,vector(0,-3,0))
check(lowest>=-3.001,"a falling target is never chased through the floor")
check(closest({Velocity=vector(0,-10,0),Falls=1},.8,vector(0,-.8+50*.25-98.1*.25^2,0))<2.5,"someone who keeps jumping is met on the next jump")
check(closest({Velocity=vector(0,-20,0),Falls=-1},40,vector(0,-20*delay,0))<1.2,"a flying target is followed without gravity")
local radius,angle=16/2.5,2.5*delay
check(closest({Velocity=vector(16,0,0),Turn=2.5},0,vector(radius*math.sin(angle),0,radius*(1-math.cos(angle))))<1,"a circling target is met along the curve")

local here=vector(0,20,0)
local function same(a,b)return (a-b).Magnitude==0 end
check(same(safeLead(here,vector(10,0,0),-420),here+vector(10,0,0)),"a normal lead is used as is")
check(same(safeLead(vector(0,-400,0),sweepLead({Velocity=vector(0,-400,0),Falls=-1},.5/45,.15,.5,80,196.2,50),-420),vector(0,-400,0)),"a target diving into the void is not followed below the safe height")
check(same(safeLead(here,vector(400,0,0),-420),here),"an extreme speed reading cannot send you far away")
check(same(safeLead(here,vector(0/0,0,0),-420),here),"an invalid lead falls back to where the target is seen")

print(("Moving target motion tests passed: %d"):format(count))
