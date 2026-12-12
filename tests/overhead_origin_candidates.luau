-- Test the actual shared gun/knife candidate generator without live opponents.
local vectorMeta={}
local function vec(x,y,z)
    return setmetatable({Kind="Vector3",X=x or 0,Y=y or 0,Z=z or 0},vectorMeta)
end
vectorMeta.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
vectorMeta.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vectorMeta.__mul=function(a,b)
    if type(a)=="number" then return vec(a*b.X,a*b.Y,a*b.Z) end
    return vec(a.X*b,a.Y*b,a.Z*b)
end
vectorMeta.__unm=function(a) return vec(-a.X,-a.Y,-a.Z) end
vectorMeta.__eq=function(a,b)
    return math.abs(a.X-b.X)<1e-8
        and math.abs(a.Y-b.Y)<1e-8 and math.abs(a.Z-b.Z)<1e-8
end
vectorMeta.__index=function(a,key)
    if key=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
    if key=="Unit" then
        local size=math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z)
        return size>0 and vec(a.X/size,a.Y/size,a.Z/size) or vec(0,0,0)
    end
end
local Vector3={new=vec,yAxis=vec(0,1,0)}
local CFrame={
    new=function(x,y,z) return {Kind="CFrame",Position=vec(x,y,z)} end,
    lookAt=function(origin,target)
        return {Kind="CFrame",Position=origin,Target=target}
    end
}
local function typeof(value)
    return type(value)=="table" and value.Kind or type(value)
end

local State={Config={UnlimitedCombatRange=false}}
local COMBAT_QUERY_LIMIT=14000
local maxCeiling
local player={Character={}}
local Enum={RaycastFilterType={Exclude="Exclude"}}
local OverlapParams={new=function()return {} end}
local overlapUnavailable=false
local workspace={
    GetPartBoundsInRadius=function(_,origin)
        if overlapUnavailable then error("simulated spatial-query failure") end
        if maxCeiling and origin.Y>maxCeiling then return {true} end
        return {}
    end
}
local function targetSideStudLimit(distance) return math.max(3,math.min(1000,distance)) end
local function targetSideEffectiveLimit(distance)
    return State.Config.UnlimitedCombatRange and COMBAT_QUERY_LIMIT
        or targetSideStudLimit(distance)
end
local pathChecks=0
local blockMuzzleCorridor=false
local onlyRearSide=false
local function clearPath(a,b)
    pathChecks+=1
    if blockMuzzleCorridor and a.X==0 and a.Y==0 and a.Z==0 then return false end
    if onlyRearSide then
        local function inClearSide(point)
            return point.X>=29.9 and math.abs(point.Y)<.01 and math.abs(point.Z)<.01
        end
        if not inClearSide(a) or not inClearSide(b) then return false end
    end
    if maxCeiling and (a.Y>maxCeiling or b.Y>maxCeiling) then return false end
    return true
end

-- INSERT_OVERHEAD_CANDIDATES

local checks=0
local function check(ok,message)
    assert(ok,message)
    checks+=1
    print("PASS: "..message)
end
local muzzle=CFrame.new(0,0,0)
local body=Vector3.new(30,0,0)
local character={}
local closeBody=Vector3.new(4,0,0)
local ordinaryClose=targetSideGunFrames(muzzle,closeBody,character,10,false,true)
check(#ordinaryClose==0,"ordinary origin policy still excludes sub-six-stud displacement")
local closeMagic=targetSideGunFrames(muzzle,closeBody,character,10,false,true,true,true)
check(#closeMagic>0,"P/M virtual origins can be evaluated within six studs of the equipped handle")
for _,candidate in ipairs(closeMagic) do
    check(candidate.Studs>=3 and candidate.Frame.Position~=nil,
        "close target candidate preserves a bounded minimum projectile path")
end
local beforeNormalPaths=pathChecks
local normal=targetSideGunFrames(muzzle,body,character,10,false,false)
check(#normal>=8,"standard candidate generator retains its old options")
check(pathChecks-beforeNormalPaths>=#normal*3,
    "each accepted ordinary candidate requires a clear muzzle corridor and both body/source rays")
for _,item in ipairs(normal) do
    check(not item.Overhead and item.Frame.Position.Y==0,
        "opted-out candidates cannot secretly move to an overhead origin")
end

local overhead=targetSideGunFrames(muzzle,body,character,10,false,true)
blockMuzzleCorridor=true
local standardBehindCover=targetSideGunFrames(muzzle,body,character,10,false,true)
check(#standardBehindCover==0,
    "ordinary and knife origin generation still requires a clear muzzle corridor")
local aroundCover=targetSideGunFrames(muzzle,body,character,10,false,true,true)
check(#aroundCover==#overhead,
    "P-mode virtual gun origins remain eligible behind a wall blocking only the real muzzle corridor")
for _,candidate in ipairs(aroundCover) do
    check(candidate.MuzzleCorridorClear==nil,
        "P virtual origins defer real-muzzle validation until the final candidate is selected")
end
for _,candidate in ipairs(overhead) do
    check(candidate.MuzzleCorridorClear==true,
        "normally exposed gun origins retain their clear real-muzzle corridor")
end
blockMuzzleCorridor=false
onlyRearSide=true
local coveredWithoutRear=targetSideGunFrames(muzzle,body,character,10,false,true,true,true)
check(#coveredWithoutRear==0,
    "fully covered target has no usable shooter-side, lateral or overhead origin")
local coveredWithRear=targetSideGunFrames(muzzle,body,character,10,false,true,true,true,true)
check(#coveredWithRear>0,
    "M-only rear-side origin can find a locally clear target ray behind complete shooter-side cover")
for _,candidate in ipairs(coveredWithRear) do
    check(candidate.BehindTarget and candidate.Frame.Position.X>body.X,
        "fully obscured target selection uses a genuine rear-side candidate")
end
onlyRearSide=false
for _,height in ipairs({240,-240}) do
    local displaced=Vector3.new(30,height,0)
    local vertical=targetSideGunFrames(muzzle,displaced,character,10,false,true,true,true,true)
    local backFound=false
    for _,candidate in ipairs(vertical) do
        if candidate.BehindTarget and math.abs(candidate.Frame.Position.Y)>math.abs(height) then
            backFound=true
        end
    end
    check(backFound,"M virtual source supports a target more than 200 studs above or below the shooter")
end
local function overheadHeights(candidates)
    local heights={}
    for _,candidate in ipairs(candidates) do
        if candidate.Overhead then heights[#heights+1]=candidate.Frame.Position.Y end
    end
    table.sort(heights)
    return heights
end
local heights=overheadHeights(overhead)
check(#overhead==#normal+3 and #heights==3,
    "automatic overhead evaluation adds three bounded clear heights")
check(math.abs(heights[1]-3)<.001 and math.abs(heights[2]-4.5)<.001
    and math.abs(heights[3]-6)<.001,
    "missing head data uses safe short-height fallbacks")
for _,candidate in ipairs(overhead) do
    if candidate.Overhead then
        check(candidate.Frame.Target==body,
            "each overhead origin points toward the intended body")
    end
end

local function mockPart(position,height)
    return {Position=position,Size=Vector3.new(2,height,1),
        IsA=function(_,name) return name=="BasePart" end}
end
local scaledCharacter={Head=mockPart(Vector3.new(30,3.8,0),1),
    UpperTorso=mockPart(Vector3.new(30,0,0),2)}
function scaledCharacter:FindFirstChild(name) return self[name] end
local scaled=overheadHeights(targetSideGunFrames(muzzle,body,scaledCharacter,10,false,true))
check(#scaled==3 and math.abs(scaled[1]-4.9)<.001
    and math.abs(scaled[2]-6.4)<.001 and math.abs(scaled[3]-7.9)<.001,
    "height scales with the avatar's actual head crown instead of fixed 4/6 studs")
local predicted=Vector3.new(30,6,0)
local future=targetSideGunFrames(muzzle,predicted,scaledCharacter,10,false,true)
local futureHeights=overheadHeights(future)
check(#futureHeights==3 and math.abs(futureHeights[1]-predicted.Y-4.9)<.001,
    "predicted jumping targets retain their relative head clearance")
local hugeCharacter={Head=mockPart(Vector3.new(30,16,0),2),
    UpperTorso=mockPart(Vector3.new(30,0,0),2)}
function hugeCharacter:FindFirstChild(name) return self[name] end
local oversized=targetSideGunFrames(muzzle,body,hugeCharacter,10,false,true)
check(#oversized==#normal and #overheadHeights(oversized)==0,
    "oversized characters never generate overhead origins below their crown")

maxCeiling=2.5
local ceiling=targetSideGunFrames(muzzle,body,character,10,false,true)
check(#ceiling==#normal,
    "a low ceiling rejects all overhead origins rather than placing them in cover")
check(#overheadHeights(ceiling)==0,
    "when a roof blocks overhead, ordinary side/forward origins remain available")

maxCeiling=nil
overlapUnavailable=true
local noSpatialQuery=targetSideGunFrames(muzzle,body,character,10,false,true)
check(#noSpatialQuery==#normal,
    "unavailable overlap queries fail closed for overhead but preserve ordinary origins")
overlapUnavailable=false
local short=targetSideGunFrames(muzzle,body,character,3,false,true)
local overheadCount=0
for _,item in ipairs(short) do
    if item.Overhead then
        overheadCount+=1
        check(item.Studs<=3 and item.Frame.Position.Y<=3,
            "overhead candidates never exceed the configured three-stud offset")
    end
end
check(overheadCount==1,"a three-stud limit never creates the six-stud overhead candidate")
check(#targetSideGunFrames(muzzle,body,nil,10,false,true)==0,
    "a missing target is rejected")
check(#targetSideGunFrames(muzzle,Vector3.new(3,0,0),character,10,false,true)==0,
    "an invalid near-contact origin is rejected")
for _,bad in ipairs({0/0,math.huge,-math.huge}) do
    for _,axis in ipairs({"X","Y","Z"}) do
        local p=Vector3.new(30,0,0)
        p[axis]=bad
        local ok,results=pcall(targetSideGunFrames,muzzle,p,character,10,false,true,true,true,true)
        check(ok and #results==0,
            "invalid/nonfinite alternate geometry is rejected before direction normalization")
        local malformed=CFrame.new(0,0,0)
        malformed.Position[axis]=bad
        ok,results=pcall(targetSideGunFrames,malformed,body,character,10,false,true,true,true,true)
        check(ok and #results==0,
            "nonfinite alternate muzzle data cannot throw during coordinate hashing")
    end
end
for _,bad in ipairs({"corrupt",false}) do
    local invalidBody=Vector3.new(30,0,0)
    invalidBody.X=bad
    local ok,origins=pcall(targetSideGunFrames,muzzle,invalidBody,character,10,false,true,true,true,true)
    check(ok and #origins==0,
        "malformed nonnumeric target coordinates do not interrupt candidate validation")
    local invalidFrame=CFrame.new(0,0,0)
    invalidFrame.Position.X=bad
    ok,origins=pcall(targetSideGunFrames,invalidFrame,body,character,10,false,true,true,true,true)
    check(ok and #origins==0,
        "malformed nonnumeric muzzle coordinates do not interrupt candidate validation")
end
check(pathChecks>0,"source-extracted alternate candidate engine exercised geometry checks")

print(("Overhead candidate tests passed: %d"):format(checks))
