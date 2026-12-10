-- Source-extracted native gun redirect final-body gate. No remotes.
local meta={}
local function vec(x,y,z)
    return setmetatable({Kind="Vector3",X=x or 0,Y=y or 0,Z=z or 0},meta)
end
meta.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
local function typeof(value)
    return getmetatable(value)==meta and "Vector3" or type(value)
end
local Enum={RaycastFilterType={Include="Include"}}
local RaycastParams={new=function() return {} end}
local stateRay=true
local ghost=false
local State={Config={SmartNormalShot=false,ConservativeGun=false},
    IsGhostMurderer=function() return ghost end}
local function reliableGunPart(name)
    return name=="UpperTorso" or name=="Torso" or name=="LowerTorso"
        or name=="Head" or name=="HumanoidRootPart"
end
local char={}
local part={Name="UpperTorso",CanQuery=true,Transparency=0,Parent=char}
function part:IsA(name) return name=="BasePart" end
function char:FindFirstChild(name)
    if name==part.Name and self.Available~=false then return part end
end
local originFrame={Position=vec(0,0,-25)}
local point=vec(0,0,0)
local solution={Character=char,BodyPoint=point,AimPart="UpperTorso"}
local function sampleRayHitsBody() return stateRay end
local lastReason
local function noRedirect(message) lastReason=message;return false end
local function nativeFinalBodyGate()
-- INSERT_NATIVE_GUN_BODY_GATE
    return true
end

local passed=0
local function check(ok,desc)
    assert(ok,desc)
    passed+=1
    print("PASS: "..desc)
end
check(nativeFinalBodyGate()==true,"valid native predicted body intersection remains eligible")
stateRay=false
check(nativeFinalBodyGate()==false and lastReason:find("misses body",1,true),
    "native redirect refuses a map-clear ray that missed the target body")
stateRay=true
part.CanQuery=false
check(nativeFinalBodyGate()==false and lastReason:find("no longer queryable",1,true),
    "native redirect refuses a non-queryable body part")
part.CanQuery=true
char.Available=false
check(nativeFinalBodyGate()==false,"native redirect refuses a deleted target part")
char.Available=true
solution.BodyPoint=nil
check(nativeFinalBodyGate()==false,"native redirect refuses an absent body sample")
solution.BodyPoint=point
part.Transparency=1
check(nativeFinalBodyGate()==false,"native redirect refuses fully transparent ordinary body")
ghost=true
check(nativeFinalBodyGate()==true,"eligible ghost torso retains its supported body ray")
part.Name="HumanoidRootPart"
solution.AimPart="HumanoidRootPart"
check(nativeFinalBodyGate()==false,"fully transparent root cannot become a ghost-only hit")
print(("Native gun final-body evidence passed: %d"):format(passed))
