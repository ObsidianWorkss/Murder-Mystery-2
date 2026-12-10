-- The final gun validation must hit the exact chosen body BasePart,
-- not another collidable child admitted by the include filter.
local vecMeta={}
local function vec(x) return setmetatable({X=x},vecMeta) end
vecMeta.__sub=function(a,b) return vec(a.X-b.X) end
vecMeta.__mul=function(a,n) return vec(a.X*n) end
vecMeta.__div=function(a,n) return vec(a.X/n) end
vecMeta.__index=function(a,key)
    if key=="Magnitude" then return math.abs(a.X) end
    if key=="Unit" then return vec(math.sign(a.X)) end
end
local workspace={}
local State={}
local exact={Name="Torso"}
local child={Parent=exact}
local result={Instance=exact}
function workspace:Raycast() return result end
-- INSERT_GUN_RAY_SAMPLE
local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
check(sampleRayHitsBody(vec(0),vec(10),{},exact),
    "final gun ray accepts an exact predicted torso intersection")
result={Instance=child}
check(not sampleRayHitsBody(vec(0),vec(10),{},exact),
    "final gun ray rejects a descendant of the intended collision part")
check(sampleRayHitsBody(vec(0),vec(10),{}),
    "older non-final broad body scans retain their existing descendant behavior")
result=nil
check(not sampleRayHitsBody(vec(0),vec(10),{},exact),
    "final body ray rejects absent intersections")
check(not sampleRayHitsBody(vec(0),vec(0),{},exact),
    "zero-length final ray fails closed")
print(("Gun exact-body final ray passed: %d"):format(passed))
