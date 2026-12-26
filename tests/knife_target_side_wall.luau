-- Source-extracted local geometry tests. No game objects or combat remotes are touched.
local passed=0
local function check(ok,label)
    assert(ok,label)
    passed+=1
end
local obstacle={Name="Wall"}
local queryableCover={Name="NonCollidableCover",CanQuery=true,CanCollide=false,Transparency=0}
function queryableCover:IsA(name) return name=="BasePart" end
local transparentHelper={Name="TransparentHelper",CanQuery=true,CanCollide=false,Transparency=1}
function transparentHelper:IsA(name) return name=="BasePart" end
local mode="clear"
local sphereCount,reverseCount=0,0
local solidSweeps,coverSweeps=0,0
-- The engine keeps only instances in an exclusion list; the stand-in keeps anything.
local tagged={Name="Terrain"}
local CollectionService={GetTagged=function(_,tag)
    return tag=="WeaponPassthrough" and {tagged} or {}
end}
local State={ServerBlockers={},Config={UnlimitedCombatRange=false}}
local COMBAT_QUERY_LIMIT=14000
local player={Character={}}
local clearPath=function()
    return mode~="center"
end
local workspace={}
function workspace:GetPartBoundsInRadius(origin,radius,params)
    if not params.RespectCanCollide then
        check(radius==.3 and params.MaxParts==16,
            "M-mode queryable-origin overlap scan has a bounded radius and item limit")
        if mode=="queryableError" then error("Queryable origin scan failed") end
        if mode=="queryableCover" then return {queryableCover} end
        if mode=="queryableFull" then return table.create(16,transparentHelper) end
        if mode=="transparentHelper" then return {transparentHelper} end
        return {}
    end
    check(radius==.3 and params.RespectCanCollide and params.MaxParts==1,
        "spawn clearance uses a bounded collidable overlap check")
    if mode=="overlapError" then error("Overlap check failed") end
    return mode=="overlap" and {obstacle} or {}
end
function workspace:Spherecast(origin,radius,direction,params)
    sphereCount+=1
    check(radius==.3,"knife spherecast uses a nonzero blade radius")
    if params.RespectCanCollide then solidSweeps+=1 else coverSweeps+=1 end
    if mode=="sweepError" then error("Spherecast unavailable") end
    if mode=="edge" then return {Instance=obstacle} end
    if mode=="tagged" then
        local filtered=params.FilterDescendantsInstances
        local found=false
        for _,part in ipairs(filtered) do
            if part==tagged then found=true end
        end
        check(found,"weapon-passthrough part is excluded from the knife sweep")
    end
    return nil
end
function workspace:Raycast(origin,direction,params)
    reverseCount+=1
    if mode=="reverseError" then error("Raycast failed") end
    if mode=="reverse" then return {Instance=obstacle} end
    return nil
end
-- INSERT_KNIFE_WALL_CHECK
local from=Vector3.new(0,5,0)
local to=Vector3.new(10,5,0)
local victim={}
local allowed,reason=knifeProjectilePathClear(from,to,victim)
check(allowed and reason==nil,"clear knife route is accepted")
mode="center"
allowed,reason=knifeProjectilePathClear(from,to,victim)
check(not allowed and reason=="Ray blocked by cover","directly intersecting cover rejects shot")
mode="edge"
allowed,reason=knifeProjectilePathClear(from,to,victim)
check(not allowed and reason=="Knife width would hit cover","near-miss cover edge rejects swept knife")
mode="overlap"
allowed,reason=knifeProjectilePathClear(from,to,victim)
check(not allowed and reason=="Knife origin inside cover",
    "knife spawn overlapping a wall is rejected before the sweep")
mode="overlapError"
allowed,reason=knifeProjectilePathClear(from,to,victim)
check(not allowed and reason=="Knife origin overlap check unavailable",
    "unavailable origin-overlap check fails closed")
mode="reverse"
allowed,reason=knifeProjectilePathClear(from,to,victim)
check(not allowed and reason=="Knife origin touches cover","reverse cast rejects origin embedded in wall")
mode="sweepError"
allowed,reason=knifeProjectilePathClear(from,to,victim)
check(not allowed and reason=="Swept knife collision check unavailable",
    "missing sweep capability cancels experimental knife rather than firing blindly")
mode="reverseError"
allowed,reason=knifeProjectilePathClear(from,to,victim)
check(not allowed and reason=="Reverse wall check unavailable",
    "failed reverse wall check cancels experimental knife")
mode="tagged"
allowed,reason=knifeProjectilePathClear(from,to,victim)
check(allowed,"known weapon passthrough does not block normal flight")
mode="clear"
mode="queryableCover"
allowed,reason=knifeProjectilePathClear(from,to,victim,true)
check(not allowed and reason=="Knife alternate origin intersects queryable cover",
    "M-mode cannot spawn a knife inside opaque queryable noncollidable cover")
mode="queryableError"
allowed,reason=knifeProjectilePathClear(from,to,victim,true)
check(not allowed and reason=="Knife alternate origin query check unavailable",
    "failed queryable origin scan refuses a virtual knife launch")
mode="queryableFull"
allowed,reason=knifeProjectilePathClear(from,to,victim,true)
check(not allowed and reason=="Knife alternate origin cover query capacity reached",
    "full overlap result cannot hide additional queryable cover behind benign parts")
mode="transparentHelper"
allowed,reason=knifeProjectilePathClear(from,to,victim,true)
check(allowed,"fully transparent query-only helpers do not block M-mode origins")
mode="clear"
allowed,reason=knifeProjectilePathClear(from,to,victim,true)
check(allowed,"clear M-mode candidate still passes the full swept projectile check")
State.ServerBlockers[tagged]=true
local orig=workspace.Spherecast
function workspace:Spherecast(origin,radius,direction,params)
    for _,instance in ipairs(params.FilterDescendantsInstances) do
        check(instance~=tagged,"known server blocker is never removed from the cast")
    end
    return nil
end
allowed,reason=knifeProjectilePathClear(from,to,victim)
check(allowed,"server-blocker filter remains usable for safe geometry checks")
workspace.Spherecast=orig
allowed=knifeProjectilePathClear(from,from,victim)
check(not allowed,"zero-length projectile is rejected")
allowed=knifeProjectilePathClear(from,from+Vector3.new(1300,0,0),victim)
check(not allowed,"excessive trajectory length is rejected")
State.Config.UnlimitedCombatRange=true
allowed,reason=knifeProjectilePathClear(from,from+Vector3.new(7000,0,0),victim)
check(allowed,"unlimited mode allows a long swept trajectory when the world path is clear")
allowed,reason=knifeProjectilePathClear(from,from+Vector3.new(14001,0,0),victim)
check(not allowed and reason=="Unsafe distance",
    "unlimited knife travel still respects the finite engine-safe cast length")
State.Config.UnlimitedCombatRange=false
check(solidSweeps>0 and coverSweeps>0,"the sweep looks for solid walls and for cover you can walk through")
check(sphereCount>0 and reverseCount>0,"swept and reverse collision checks both executed")
print(passed.." wall-safe knife geometry assertions passed")
