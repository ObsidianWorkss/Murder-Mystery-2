-- Mocked world geometry: unlimited target range, bounded finite Roblox casts.
local passed=0
local function check(ok,message) assert(ok,message); passed+=1 end
local COMBAT_QUERY_LIMIT=14000
local vectorMeta={}
local function vec(x,y,z)
    return setmetatable({X=x,Y=y,Z=z,__vector=true},vectorMeta)
end
vectorMeta.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
vectorMeta.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vectorMeta.__unm=function(a) return vec(-a.X,-a.Y,-a.Z) end
vectorMeta.__mul=function(a,b)
    if type(a)=="number" then return vec(a*b.X,a*b.Y,a*b.Z) end
    if type(b)=="number" then return vec(a.X*b,a.Y*b,a.Z*b) end
    error("invalid vector product")
end
vectorMeta.__eq=function(a,b) return a.X==b.X and a.Y==b.Y and a.Z==b.Z end
vectorMeta.__index=function(a,key)
    local m=math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)
    if key=="Magnitude" then return m end
    if key=="Unit" then return m>0 and vec(a.X/m,a.Y/m,a.Z/m) or vec(0,0,0) end
end
local Vector3={new=vec}
local CFrame={new=function(position) return {Position=position,__frame=true} end,
    lookAt=function(origin) return {Position=origin,__frame=true} end}
local function typeof(v)
    if type(v)=="table" and v.__vector then return "Vector3" end
    if type(v)=="table" and v.__frame then return "CFrame" end
    return type(v)
end
local RaycastParams={new=function() return {} end}
local Enum={RaycastFilterType={Exclude="Exclude"}}
local player={Character={}}
local State={Config={UnlimitedCombatRange=true}}
local blocked=false
local rays=0
local workspace={}
function workspace:Raycast(_,direction)
    check(direction.Magnitude<=15000,"physics rays stay within engine limits")
    rays+=1
    return blocked and {Instance="wall"} or nil
end
local function clearPath() return not blocked end
-- INSERT_COMBAT_ORIGINS
local origin=CFrame.new(vec(0,0,0))
local target=vec(7000,0,0)
local char={}
local candidates=targetSideGunFrames(origin,target,char,10,false)
check(#candidates>0 and candidates[1].Studs==10,
    "unlimited mode accepts 7000-stud target but tests short origins first")
check(targetSideEffectiveLimit(10)==COMBAT_QUERY_LIMIT,
    "unlimited mode bypasses the numeric 1000-stud slider")
check(rays<=9,"candidate evaluation remains bounded")
State.Config.UnlimitedCombatRange=false
check(#targetSideGunFrames(origin,target,char,10,false)==0,
    "gun target-side legacy mode keeps its default distance restriction")
check(#targetSideGunFrames(origin,target,char,10,true)==0,
    "invisible-knife legacy mode keeps its separate restriction")
State.Config.UnlimitedCombatRange=true
check(#targetSideGunFrames(origin,vec(14001,0,0),char,10,true)==0,
    "distances beyond the engine-safe 14000-stud bound are rejected")
blocked=true
check(#targetSideGunFrames(origin,target,char,10,true)==0,
    "unlimited range does not allow origin selection through solid geometry")
blocked=false
check(#targetSideGunFrames(origin,vec(30,0,0),char,10,true)>0,
    "nearby targets still receive a finite local candidate")
check(targetSideStudLimit(math.huge)==10,
    "literal infinity is rejected before a physics cast")
print(passed.." unlimited combat geometry assertions passed")
