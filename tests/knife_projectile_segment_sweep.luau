-- Test real production long-distance blade-width sweep in 1023-stud chunks.
-- Pure Luau doubles; no players are attacked or remote calls made.
local meta={}
local function vec(x) return setmetatable({X=x,Kind="Vector3"},meta) end
meta.__sub=function(a,b) return vec(a.X-b.X) end
meta.__add=function(a,b) return vec(a.X+b.X) end
meta.__unm=function(a) return vec(-a.X) end
meta.__mul=function(a,b)
    if type(a)=="number" then a,b=b,a end
    return vec(a.X*b)
end
meta.__div=function(a,b) return vec(a.X/b) end
meta.__index=function(a,key)
    if key=="Magnitude" then return math.abs(a.X) end
    if key=="Unit" then return vec(math.sign(a.X)) end
end
local function typeof(x) return getmetatable(x)==meta and "Vector3" or type(x) end
local Enum={RaycastFilterType={Exclude="Exclude"}}
local RaycastParams={new=function() return {} end}
local OverlapParams={new=function() return {} end}
local COMBAT_QUERY_LIMIT=14000
local State={Config={UnlimitedCombatRange=true},ServerBlockers={}}
local CollectionService={GetTagged=function() return {} end}
local player={Character=nil}
local clearPath=function() return true end
local blockedQuery=false
local blockedCollision=false
local forcedError=false
local casts={}
local workspace={}
function workspace:GetPartBoundsInRadius() return {} end
function workspace:Spherecast(origin,radius,direction,params)
    assert(direction.Magnitude<=1023.001,"spherecast exceeds max 1,024 studs")
    assert(radius==.3)
    casts[#casts+1]={X=origin.X,Distance=direction.Magnitude,Collision= params.RespectCanCollide}
    if forcedError then error("unavailable cast") end
    if (blockedQuery and params.RespectCanCollide==false)
        or (blockedCollision and params.RespectCanCollide==true) then
        return {Instance={CanCollide=params.RespectCanCollide,CanQuery=not params.RespectCanCollide}}
    end
    return nil
end
function workspace:Raycast() return nil end
-- INSERT_PRODUCTION_KNIFE_SWEEP
local checked=0
local function check(ok,description)
    assert(ok,description)
    checked+=1
    print("PASS: "..description)
end
local target={}
check(knifeProjectilePathClear(vec(0),vec(1100),target) and #casts==4
    and casts[1].Distance==1023 and casts[2].Distance==77
    and casts[3].Distance==1023 and casts[4].Distance==77
    and casts[1].Collision==true and casts[3].Collision==false,
    "1100-stud trajectory checks collision and queryable cover in engine-safe segments")
table.clear(casts)
check(knifeProjectilePathClear(vec(0),vec(2200),target)
    and #casts==6 and casts[1].X==0 and casts[2].X==1023
    and casts[3].X==2046 and casts[3].Distance==154
    and casts[4].X==0 and casts[5].X==1023 and casts[6].X==2046,
    "long projectile sweep covers the entire lane without missing a gap")
table.clear(casts)
check(knifeProjectilePathClear(vec(0),vec(100),target) and #casts==2,
    "normal short knife sweep checks both collision and queryable geometry")
blockedQuery=true
local safe,reason=knifeProjectilePathClear(vec(0),vec(100),target)
check(not safe and reason=="Knife width would hit cover",
    "noncollidable queryable near-cover blocks the swept blade")
blockedQuery=false
blockedCollision=true
safe,reason=knifeProjectilePathClear(vec(0),vec(100),target)
check(not safe and reason=="Knife width would hit cover",
    "collidable nonqueryable cover retains the original physical blade-width gate")
blockedCollision=false
forcedError=true
safe,reason=knifeProjectilePathClear(vec(0),vec(2000),target)
check(not safe and reason=="Swept knife collision check unavailable",
    "failed engine sweep holds the request rather than pretending cover is clear")
forcedError=false
State.Config.UnlimitedCombatRange=false
safe,reason=knifeProjectilePathClear(vec(0),vec(1300),target)
check(not safe and reason=="Unsafe distance",
    "normal limited projectile range retains its original 1,200-stud cap")
print(("Knife segmented width sweep passed: %d"):format(checked))
