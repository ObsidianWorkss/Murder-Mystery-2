-- Test production spin contact heading against moving and reversing targets.
local meta={}
local function vector(x,y,z)
    return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},meta)
end
meta.__index=function(a,key)
    if key=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
    if key=="Unit" then
        local n=a.Magnitude
        return n>0 and vector(a.X/n,a.Y/n,a.Z/n) or vector(0,0,0)
    end
end
local Vector3={new=vector,zero=vector(0,0,0)}
local fling={AdaptivePursuit=true}
local function adaptive(record)
    return record.Mode=="Spin" and fling.AdaptivePursuit
end
local function finite(v)
    return v.X==v.X and v.Y==v.Y and v.Z==v.Z
        and math.abs(v.X)<1e6 and math.abs(v.Y)<1e6 and math.abs(v.Z)<1e6
end

-- INSERT_FLING_CONTACT_DIRECTION

local passed=0
local function check(condition,message)
    assert(condition,message)
    passed+=1
    print("PASS: "..message)
end
local base=vector(1,0,0)
local record={Mode="Spin",Direction=base,BaseDirection=base,
    Motion={Samples=3,Velocity=vector(0,0,35)}}
local nextDir=spinContactDirection(record)
check(nextDir.Z>.99 and math.abs(nextDir.X)<.001,
    "spin approach adapts to a target moving sideways")
record.Motion.Velocity=vector(0,0,-60)
nextDir=spinContactDirection(record)
check(nextDir.Z<-.99,"spin approach immediately follows a sharp reversal")
record.Motion.Velocity=vector(0,0,0)
nextDir=spinContactDirection(record)
check(nextDir==base,"stationary target falls back to original launch heading")
record.Motion.Velocity=vector(0,140,0)
nextDir=spinContactDirection(record)
check(nextDir==base,"vertical flight retains a finite horizontal approach")
record.Motion.Velocity=vector(13,50,0)
nextDir=spinContactDirection(record)
check(nextDir.X>.99 and nextDir.Y==0,"horizontal pursuit ignores jump velocity")
record.Motion.Velocity=vector(0/0,0,100)
nextDir=spinContactDirection(record)
check(nextDir==base,"nonfinite reported motion cannot poison contact heading")
record.Motion={Samples=0,Velocity=vector(0,0,90)}
nextDir=spinContactDirection(record)
check(nextDir==base,"contact waits for a real observed motion sample")
fling.AdaptivePursuit=false
record.Motion={Samples=3,Velocity=vector(0,0,90)}
nextDir=spinContactDirection(record)
check(nextDir==base,"disabled adaptive tracking keeps the original heading")

print(("Fling contact direction tests passed: %d"):format(passed))
