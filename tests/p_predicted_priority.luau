-- Exercise the actual P-mode candidate selection: predicted > direct fallback.
local function vec(x,y,z)
    local meta={}
    meta.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
    meta.__index=function(v,k)
        if k=="Magnitude" then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) end
    end
    return setmetatable({X=x,Y=y,Z=z},meta)
end
local CFrame={new=function(p) return {Position=p} end}
local player={Name="Own"}
local first={Name="First"}
local second={Name="Second"}
local function character(x)
    local char={}
    char.Torso={Position=vec(x,0,0)}
    function char:FindFirstChild(name)
        if name=="UpperTorso" then return self.Torso end
        return nil
    end
    return char
end
first.Character=character(20)
second.Character=character(35)
local Players={GetPlayers=function() return {player,first,second} end}
local State={Config={TargetSideShot=true,TargetSideStuds=10,ConservativeGun=true}}
State.IsPlayerExcluded=function() return false end
State.IsCombatTarget=function() return true end
local function alive() return true end
local function targetSideEffectiveLimit(n) return n end
local function targetSideSheriffVisible() return true end
local function targetSideTriggerEligible() return true end
local function targetSideScanMessage(s) return s.Selected and "Selected" or "No solution" end
local candidateCount=0
local function targetSideGunFrames(_,body,_,distance,_,overhead,obstructed,close)
    assert(distance==10 and overhead and obstructed and close,"P candidate policies changed")
    candidateCount+=1
    return {
        {Frame=CFrame.new(vec(body.X-3,0,0)),Studs=3,MuzzleCorridorClear=false},
        {Frame=CFrame.new(vec(body.X-7,0,0)),Studs=7,MuzzleCorridorClear=false},
    }
end
local chooseCalls=0
local scenario="PredictedLater"
local function chooseTarget(_,origin,_,who)
    chooseCalls+=1
    if scenario=="SolverError" then error("simulated predictor failure") end
    if scenario=="NoPrediction" then return nil end
    if scenario=="PredictedLater" and who==first and math.abs(origin.X-13)<.01 then
        return {Player=who,Character=who.Character,Position=vec(20,0,1),
            BodyPoint=who.Character.Torso.Position,TimingPassed=5,TimingCoverage=1}
    end
    if scenario=="PredictedOther" and who==second then
        return {Player=who,Character=who.Character,Position=vec(35,0,1),
            BodyPoint=who.Character.Torso.Position,TimingPassed=5,TimingCoverage=1}
    end
    return nil
end
local directCalls=0
local function currentBodyRay(char,origin)
    directCalls+=1
    return {Position=char.Torso.Position,BodyPoint=char.Torso.Position,
        ValidationMode="CurrentBodyRay",TimingUnverified=true}
end
local workspace={CurrentCamera={WorldToViewportPoint=function() return vec(0,0,3),false end}}
local muzzleFrame=CFrame.new(vec(0,0,0))
local record={Item={}}
local snapshot={}
local sheriffScreenOnly=false
local strict=false
local preferred=nil
local onScreenOnly=false
local explicitClick=true
local function selectP()
    local alternateFrame,alternateTarget,alternateName,alternateSolution,alternateMuzzleBlocked
    local originFrame=muzzleFrame
    -- INSERT_P_CANDIDATE_SCAN
    return {solution=alternateSolution,target=alternateName,origin=alternateFrame,
        scan=State.LastTargetSideScan}
end
local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end

local result=selectP()
check(result.solution and result.solution.ValidationMode==nil
    and result.target=="First" and result.scan.SelectedDirectBodyRay==false,
    "later validated prediction wins over an earlier current-body fallback")
check(directCalls>0 and chooseCalls>=2,
    "fallback discovery does not stop the bounded predicted-origin scan")

scenario="PredictedOther"
result=selectP()
check(result.solution and result.solution.ValidationMode==nil
    and result.target=="Second", "predicted shot for another eligible opponent outranks a direct fallback")

scenario="NoPrediction"
result=selectP()
check(result.solution and result.solution.ValidationMode=="CurrentBodyRay"
    and result.target=="First" and result.scan.SelectedDirectBodyRay==true,
    "nearest direct-body candidate is used only after all predicted solutions fail")
check(result.scan.DirectBodyRays>0 and result.scan.Selected,
    "backup choice is explicit in P-mode status telemetry")

explicitClick=false
result=selectP()
check(result.solution==nil and result.scan.Selected==false,
    "conservative automatic P request does not promote an unpredicted backup ahead of real-muzzle search")
State.Config.ConservativeGun=false
result=selectP()
check(result.solution and result.solution.ValidationMode=="CurrentBodyRay",
    "explicitly nonconservative automatic P request can use a verified direct-body ray")

scenario="SolverError"
result=selectP()
check(result.solution==nil and result.scan.SolveErrors>0
    and result.scan.DirectBodyRays==0,
    "prediction exceptions cannot silently fall back to unpredicted body shots")

print(("P predicted-first selection passed: %d"):format(passed))
