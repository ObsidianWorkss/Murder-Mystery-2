-- Exercise the shipped P-mode current-body fallback against controlled geometry.
local vectorMeta={}
local function vector(x,y,z)
    return setmetatable({X=x,Y=y,Z=z},vectorMeta)
end
vectorMeta.__index=function(v,key)
    if key=="Magnitude" then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) end
    if key=="Unit" then
        local n=v.Magnitude
        return n>0 and vector(v.X/n,v.Y/n,v.Z/n) or vector(0,0,0)
    end
end
vectorMeta.__sub=function(a,b) return vector(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vectorMeta.__mul=function(a,n) return vector(a.X*n,a.Y*n,a.Z*n) end
local Vector3={new=vector,zero=vector(0,0,0)}
local Enum={RaycastFilterType={Include="Include"}}
local RaycastParams={new=function() return {} end}
local State={Config={UnlimitedCombatRange=true,MaxRange=1000}}
local COMBAT_QUERY_LIMIT=14000
local muzzleFrame={Position=vector(0,1,0)}
local mapClear=true
local crossfireClear=true
local excluded=false
local rayHitsBody=true
local rayCount=0
local function clearPath() return mapClear end
local function reliableGunPart(name)
    return name=="UpperTorso" or name=="Torso" or name=="LowerTorso" or name=="Head"
end
local function finite(v)
    return v and v.X==v.X and v.Y==v.Y and v.Z==v.Z
        and math.abs(v.X)<1e8 and math.abs(v.Y)<1e8 and math.abs(v.Z)<1e8
end
State.IsGhostMurderer=function() return false end
State.GunPathClear=function() return crossfireClear end
State.ExcludedPlayerInShotPath=function() return excluded end
-- INSERT_P_BODY_ELIGIBLE
local char={}
local torso={Name="UpperTorso",CanQuery=true,Transparency=0,Position=vector(0,1,10),Parent=char}
function torso:IsA(name) return name=="BasePart" end
function char:FindFirstChild(name)
    if name=="UpperTorso" and self.TorsoEnabled~=false then return torso end
    if name=="Head" and self.HeadEnabled then return self.Head end
    return nil
end
local workspace={}
function workspace:Raycast(_,_,params)
    rayCount+=1
    return rayHitsBody and params.FilterDescendantsInstances
        and {Instance=params.FilterDescendantsInstances[1]} or nil
end
-- INSERT_P_BODY_RAYCAST
-- INSERT_P_TIMING_EVIDENCE
-- INSERT_P_CURRENT_BODY_RAY

local passed=0
local function check(condition,message)
    assert(condition,message)
    passed+=1
    print("PASS: "..message)
end
local origin=vector(0,1,0)
local snapshot={}
local solution=currentBodyRay(char,origin,snapshot)
check(solution and solution.Position==torso.Position and solution.BodyPoint==torso.Position,
    "current-body fallback selects the real torso center")
check(solution.ValidationMode=="CurrentBodyRay" and solution.TimingUnverified==true,
    "current-body ray does not claim predicted timing or a server hit")
check(State.GunTimingEvidenceValid(true,solution,5)==true,
    "explicit manual P shot can use the directly validated unpredicted ray")
check(State.GunTimingEvidenceValid(false,solution,5)==false,
    "selected-player auto attack and triggerbot cannot bypass conservative timing")
check(State.GunTimingEvidenceValid(false,{TimingCoverage=1,TimingPassed=5},5)==true,
    "automatic trigger still accepts fully validated predicted timing rays")
check(State.GunTimingEvidenceValid(false,{TimingCoverage=.4,TimingPassed=2},5)==false,
    "automatic trigger rejects insufficient predicted timing rays")
check(State.GunTimingEvidenceValid(true,nil,5)==false,
    "missing body solution cannot satisfy conservative timing")
check(rayCount==1,"direct fallback requires a queryable body intersection")
workspace.CurrentCamera={WorldToViewportPoint=function() return vector(0,0,12),false end}
check(currentBodyRay(char,origin,snapshot).Offscreen==true,
    "P current-body ray reports a target behind or outside the viewport")
workspace.CurrentCamera={WorldToViewportPoint=function() return vector(0,0,12),true end}
check(currentBodyRay(char,origin,snapshot).Offscreen==false,
    "P current-body ray reports visible targets as on-screen")
workspace.CurrentCamera=nil
State.Config.UnlimitedCombatRange=false
State.Config.MaxRange=6
check(currentBodyRay(char,origin,snapshot)==nil,
    "direct-body fallback respects the configured capped gun distance")
State.Config.MaxRange=20
check(currentBodyRay(char,origin,snapshot)~=nil,
    "within-range target remains eligible with unlimited range disabled")
muzzleFrame.Position=vector(0,1,-30)
check(currentBodyRay(char,origin,snapshot)==nil,
    "virtual gun origin cannot evade the shooter's real configured range cap")
muzzleFrame.Position=origin
State.Config.UnlimitedCombatRange=true

mapClear=false
check(currentBodyRay(char,origin,snapshot)==nil,
    "map cover blocks current-body fallback")
mapClear=true
crossfireClear=false
check(currentBodyRay(char,origin,snapshot)==nil,
    "another player in the shot path blocks fallback")
crossfireClear=true
excluded=true
check(currentBodyRay(char,origin,snapshot)==nil,
    "excluded player in the shot path blocks fallback")
excluded=false
rayHitsBody=false
check(currentBodyRay(char,origin,snapshot)==nil,
    "a ray that misses the body's query geometry cannot be selected")
rayHitsBody=true
torso.CanQuery=false
check(currentBodyRay(char,origin,snapshot)==nil,
    "non-queryable body part cannot qualify")
torso.CanQuery=true
torso.Transparency=1
check(currentBodyRay(char,origin,snapshot)==nil,
    "fully transparent non-Ghost body cannot qualify")
torso.Transparency=0
char.TorsoEnabled=false
local head={Name="Head",CanQuery=true,Transparency=0,Position=vector(0,2,10),Parent=char}
function head:IsA(name) return name=="BasePart" end
char.Head=head
char.HeadEnabled=true
check(currentBodyRay(char,origin,snapshot).AimPart=="Head",
    "a visible head-only peek remains an eligible fallback")
char.HeadEnabled=false
check(currentBodyRay(char,origin,snapshot)==nil,
    "missing body parts are rejected")
char.TorsoEnabled=true
check(currentBodyRay(char,torso.Position,snapshot)==nil,
    "same-origin body shot is not a valid ray")
check(currentBodyRay(char,vector(0,1,-15000),snapshot)==nil,
    "oversized world rays remain outside the bounded engine query")
check(currentBodyRay(nil,origin,snapshot)==nil,
    "missing character is rejected without raycasting")

print(("P direct current-body fallback passed: %d"):format(passed))
