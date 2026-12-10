-- Deterministic production knife release-body evidence tests. No remotes.
local meta={}
local function vec(x,y,z)
    return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},meta)
end
meta.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
meta.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
meta.__mul=function(a,b)
    if type(a)=="number" then a,b=b,a end
    return vec(a.X*b,a.Y*b,a.Z*b)
end
meta.__div=function(a,b) return vec(a.X/b,a.Y/b,a.Z/b) end
meta.__index=function(a,k)
    if k=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
    if k=="Unit" then return a/a.Magnitude end
end
local function typeof(x) return getmetatable(x)==meta and "Vector3" or type(x) end
local Enum={RaycastFilterType={Include="Include"}}
local RaycastParams={new=function() return {} end}
local character={}
local part={Parent=character,Name="UpperTorso",CanQuery=true,Transparency=0,
    Size=vec(2,2,2),Position=vec(0,0,0)}
function part:IsA(name) return name=="BasePart" end
part.CFrame={PointToObjectSpace=function(_,point) return point-part.Position end}
function character:FindFirstChild(name)
    return name=="UpperTorso" and part or nil
end
local blocked=false
local lastRayOrigin
local workspace={}
local State={}
function workspace:Raycast(origin,direction,params)
    lastRayOrigin=origin
    if blocked or params.FilterDescendantsInstances[1]~=part or not part.CanQuery then return nil end
    -- Standard segment/axis-aligned box slab intersection.
    local tMin,tMax=0,1
    for _,axis in ipairs({"X","Y","Z"}) do
        local lo=part.Position[axis]-part.Size[axis]*.5
        local hi=part.Position[axis]+part.Size[axis]*.5
        local d=direction[axis]
        if math.abs(d)<1e-7 then
            if origin[axis]<lo or origin[axis]>hi then return nil end
        else
            local a,b=(lo-origin[axis])/d,(hi-origin[axis])/d
            if a>b then a,b=b,a end
            tMin,tMax=math.max(tMin,a),math.min(tMax,b)
            if tMin>tMax then return nil end
        end
    end
    return {Instance=part}
end

-- INSERT_KNIFE_SAMPLE_RAY
-- INSERT_KNIFE_FINAL_BODY

local passed=0
local function check(value,description)
    assert(value,description)
    passed+=1
    print("PASS: "..description)
end
local source=vec(0,0,-20)
local body=vec(0,0,0)
local solution={Character=character,AimPart="UpperTorso",BodyPoint=body}
check(knifeFinalBodyEvidence(source,body,solution),
    "a current exposed torso sample is valid at the actual knife source")
local leadPoint=vec(3,0,0)
check(knifeFinalBodyEvidence(source,leadPoint,solution)
    and lastRayOrigin and math.abs(lastRayOrigin.X+3)<.001,
    "moving target verification translates the ray into the current torso pose")
solution.BodyPoint=vec(1.7,0,0)
check(not knifeFinalBodyEvidence(source,leadPoint,solution),
    "body sample outside real torso dimensions cannot be called a verified throw")
solution.BodyPoint=body
blocked=true
check(not knifeFinalBodyEvidence(source,leadPoint,solution),
    "missing body-only intersection cancels a stale predicted ray")
blocked=false
part.CanQuery=false
check(not knifeFinalBodyEvidence(source,leadPoint,solution),
    "streamed or nonqueryable torso rejects an assisted knife release")
part.CanQuery=true
part.Transparency=1
check(not knifeFinalBodyEvidence(source,leadPoint,solution),
    "fully transparent part cannot count as a regular knife body intersection")
part.Transparency=0
part.Parent={}
check(not knifeFinalBodyEvidence(source,leadPoint,solution),
    "character replacement invalidates a saved body part")
part.Parent=character
solution.AimPart="LeftHand"
check(not knifeFinalBodyEvidence(source,leadPoint,solution),
    "missing or substituted aim part fails closed")
solution.AimPart="UpperTorso"
check(not knifeFinalBodyEvidence(source,leadPoint,{Character=character,AimPart="UpperTorso"}),
    "missing predicted body sample cannot dispatch an assisted throw")
local originalRaycast=workspace.Raycast
function workspace:Raycast()
    return {Instance={Parent=part}}
end
check(not knifeFinalBodyEvidence(source,leadPoint,solution),
    "included descendant hit is not an exact collision with the intended torso")
workspace.Raycast=originalRaycast
print(("Knife final-body evidence passed: %d"):format(passed))
