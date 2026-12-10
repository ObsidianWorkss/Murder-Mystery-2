-- Source-extracted charged-release body revalidation; no real weapon remote.
local meta={}
local function vec(x,y,z) return setmetatable({X=x,Y=y,Z=z},meta) end
meta.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
meta.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
meta.__mul=function(a,b)
    if type(a)=="number" then return vec(a*b.X,a*b.Y,a*b.Z) end
    return vec(a.X*b,a.Y*b,a.Z*b)
end
meta.__index=function(a,k)
    if k=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
    if k=="Unit" then return a/a.Magnitude end
end
meta.__div=function(a,n) return vec(a.X/n,a.Y/n,a.Z/n) end
local Vector3={new=vec}
local function typeof(v) return getmetatable(v)==meta and "Vector3" or type(v) end
local Enum={RaycastFilterType={Include="Include"}}
local RaycastParams={new=function() return {} end}
local char={}
local part={Name="LeftUpperArm",CanQuery=true,Transparency=0,Size=vec(2,2,1),Parent=char}
function part:IsA(name) return name=="BasePart" end
local moved=false
local function partSpace(point)
    return point-(moved and vec(0,3,0) or vec(0,0,0))
end
part.CFrame={PointToObjectSpace=function(_,point) return partSpace(point) end}
function char:FindFirstChild(name) return name=="LeftUpperArm" and self.Available~=false and part or nil end
local workspace={}
local rayHit=true
function workspace:Raycast(_,_,params)
    return rayHit and {Instance=params.FilterDescendantsInstances[1]} or nil
end
local function reliableGunPart(name)
    return name=="UpperTorso" or name=="Torso" or name=="LowerTorso"
        or name=="Head" or name=="HumanoidRootPart"
end
-- INSERT_KNIFE_LIMB_RELEASE_EVIDENCE

local passed=0
local function check(ok,desc)
    assert(ok,desc)
    passed+=1
    print("PASS: "..desc)
end
local origin,body=vec(0,0,-10),vec(0,0,0)
local solution={Character=char,AimPart="LeftUpperArm",BodyPoint=body}
check(knifeLimbReleaseEvidence(origin,body,solution)==true,
    "present opaque limb with a current body-only intersection remains eligible")
rayHit=false
check(knifeLimbReleaseEvidence(origin,body,solution)==false,
    "ray misses a moved or no-longer-intersecting limb")
rayHit=true
part.CanQuery=false
check(knifeLimbReleaseEvidence(origin,body,solution)==false,
    "limb becoming non-queryable during charge rejects the throw")
part.CanQuery=true
part.Transparency=1
check(knifeLimbReleaseEvidence(origin,body,solution)==false,
    "transparent limb cannot be selected at release")
part.Transparency=0
char.Available=false
check(knifeLimbReleaseEvidence(origin,body,solution)==false,
    "removed limb cannot receive a stale release request")
char.Available=true
moved=true
check(knifeLimbReleaseEvidence(origin,body,solution)==false,
    "limb moving away from the saved body sample invalidates release")
moved=false
solution.AimPart="UpperTorso"
check(knifeLimbReleaseEvidence(origin,body,solution)==true,
    "ordinary torso shot retains existing validated path")
solution.AimPart="LeftUpperArm"
solution.BodyPoint=nil
check(knifeLimbReleaseEvidence(origin,body,solution)==false,
    "missing body sample cannot prove a limb hit")
print(("Knife limb release evidence passed: %d"):format(passed))
