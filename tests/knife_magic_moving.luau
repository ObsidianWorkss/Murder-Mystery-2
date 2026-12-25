-- Isolated moving-target Magic Throw selection. No Roblox characters or remotes.
local vectorMeta={}
local function vec(x,y,z)
    return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,Kind="Vector3"},vectorMeta)
end
vectorMeta.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
vectorMeta.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vectorMeta.__mul=function(a,b)
    if type(a)=="number" then return vec(a*b.X,a*b.Y,a*b.Z) end
    return vec(a.X*b,a.Y*b,a.Z*b)
end
vectorMeta.__index=function(a,k)
    if k=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
end
local Vector3={new=vec,zero=vec(0,0,0)}
local CFrame={
    new=function(x,y,z)
        return {Position=type(x)=="table" and x or vec(x,y,z),Kind="CFrame"}
    end,
    lookAt=function(origin,target) return {Position=origin,Target=target,Kind="CFrame"} end
}
local function typeof(value)
    return type(value)=="table" and value.Kind or type(value)
end
local actualClock=os.clock
local clockOffset=0
local os={clock=function() return actualClock()+clockOffset end}
local passed=0
local function check(condition,message)
    assert(condition,message)
    passed+=1
    print("PASS: "..message)
end

local torso={Position=Vector3.new(20,0,0)}
local head={Name="Head",Position=Vector3.new(20,2,0),CanQuery=true,Transparency=0}
local shoulder={Name="LeftUpperArm",Position=Vector3.new(20,1.1,1.5),CanQuery=true,Transparency=0}
function head:IsA(className) return className=="BasePart" end
function shoulder:IsA(className) return className=="BasePart" end
local root={AssemblyLinearVelocity=Vector3.zero}
local character={}
function character:FindFirstChild(name)
    if name=="UpperTorso" then return torso end
    if name=="HumanoidRootPart" then return root end
    if name=="Head" then return head end
    if name=="LeftUpperArm" then return shoulder end
end
local victim={Name="MovingTarget",UserId=2,Character=character}
local player={Name="Own",UserId=1,Character={}}
local spectatorCharacter={}
local spectatorRoot={Position=Vector3.new(20,240,0)}
function spectatorCharacter:FindFirstChild(name)
    if name=="HumanoidRootPart" then return spectatorRoot end
end
function spectatorCharacter:FindFirstChildOfClass(name)
    if name=="Humanoid" then return {Health=100} end
end
local spectator={Name="AliveOutsideRound",UserId=3,Character=spectatorCharacter}
local Players={GetPlayers=function() return {player,victim,spectator} end}
local State={Config={KnifeTargetSideStuds=10,KnifeAim=true},
    Invis={Active=false,Phase="Off"},LastKnifeTargetSideScan=nil,
    GameContext={InRound=function(who) return who~=spectator end}}
State.IsCombatTarget=function(_,who) return who==victim end
State.IsPlayerExcluded=function(who) return who.Excluded==true end
State.ExcludedPlayerInShotPath=function(origin,point)
    if State.BystanderBlocksMoving and origin.X>16 then return true end
    if State.BystanderStaleOnly and origin.X>17 and point and point.X>24 then return true end
    if State.BystanderBlocksFinal and origin.X>17 and point
        and point.X>23.5 and point.X<23.7 then return true end
    return false
end
local alive=function(who) return who~=victim or not State.Rootless end
local sampleCount=0
local function sampleMotion(_,force)
    assert(force==true,"Magic Throw must refresh live motion")
    sampleCount+=1
    if State.ForceBudgetTimeout then clockOffset+=.10 end
end
local targetSideEffectiveLimit=function() return 10 end
local function targetSideGunFrames(_,bodyPosition,character,maxDistance,invis,overhead,allowObstructed,allowClose,allowRear)
    assert(allowObstructed==true and allowClose==true and overhead==true,
        "M-mode candidate search must include close and obstructed virtual origins")
    assert(allowRear==(State.MuzzleOccluded==true or State.CoverBlocksMoving==true
        or State.HeadOnly==true or State.ShoulderOnly==true),
        "rear-side origins must be enabled only while the real handle path is blocked")
    if State.LateTorsoCase then
        local choices={}
        if bodyPosition.Y>1 or bodyPosition.X>20.5 then
            for i=1,2 do
                choices[#choices+1]={Frame=CFrame.new(30+i,0,0),Studs=4}
            end
        else
            for i=1,12 do
                choices[#choices+1]={Frame=CFrame.new(10+i,0,0),Studs=5}
            end
        end
        return choices
    end
    if State.MuzzleOccluded then
        return {{Frame=CFrame.new(bodyPosition+Vector3.new(3,0,0)),Studs=3,BehindTarget=true}}
    end
    if State.ShortestCase then
        return {
            {Frame=CFrame.new(bodyPosition-Vector3.new(12,0,0)),Studs=12},
            {Frame=CFrame.new(bodyPosition-Vector3.new(3,0,0)),Studs=3},
            {Frame=CFrame.new(bodyPosition-Vector3.new(7,0,0)),Studs=7},
        }
    end
    if State.FallbackCase then
        local choices={}
        if bodyPosition.X>21 then
            for i=1,4 do
                choices[#choices+1]={Frame=CFrame.new(30+i,0,0),Studs=5}
            end
        else
            for i=1,6 do
                choices[#choices+1]={Frame=CFrame.new(9+i,0,0),Studs=5}
            end
        end
        return choices
    end
    if State.MaxCostCase then
        local choices={}
        for i=1,11 do choices[#choices+1]={Frame=CFrame.new(15-i*.01,0,0),Studs=5} end
        return choices
    end
    return {{Frame=CFrame.new(bodyPosition-Vector3.new(5,0,0)),Studs=5}}
end
local projectileSpeed=96
local movingVelocity=Vector3.zero
local solves=0
local function predict()
    local function positionAt(t)
        if State.ForecastThrows then error("unavailable motion forecast") end
        return torso.Position+movingVelocity*t
    end
    return nil,State.ForecastUseLead and .35 or nil,false,"Mock",positionAt,projectileSpeed,.08
end
local function chooseTarget(kind,origin,tool,other,strict,screen,partial)
    assert(kind=="Knife" and other==victim and strict==true and screen==false,
        "prediction must remain locked to the eligible target")
    assert(partial==(State.MuzzleOccluded==true or State.CoverBlocksMoving==true
        or State.HeadOnly==true or State.ShoulderOnly==true),
        "only the covered M-origin solver may ask for the expanded limb body policy")
    solves+=1
    if State.DelaySolverPastBudget then clockOffset+=.10 end
    local lead=0.08+(torso.Position-origin).Magnitude/projectileSpeed
    local body=State.HeadOnly and head.Position
        or State.ShoulderOnly and shoulder.Position or torso.Position
    local solution={Player=victim,Character=character,
        BodyPoint=body,
        Position=body+movingVelocity*lead,LeadTime=lead,
        CursorDistance=0,KnifePredictionSpeed=projectileSpeed}
    if State.LateTorsoCase then solution.BodyPoint=nil;solution.Position=torso.Position end
    if State.FallbackCase then solution.BodyPoint=nil end
    return solution
end
local function clearPath(muzzle,destination)
    if State.HeadOnly or State.ShoulderOnly then
        if destination.Y<1 then return false end
    end
    if State.MuzzleOccluded and muzzle.X==0 and destination.X==torso.Position.X then return false end
    if State.CoverBlocksMoving and destination.X>16 then return false end
    return true
end
local function knifeProjectilePathClear(origin,point)
    if State.LateTorsoCase and math.abs(origin.X-22)>.01 then return false end
    if State.HeadOnly and point and point.Y<1 then return false end
    if State.ShoulderOnly and point and math.abs(point.Z-shoulder.Position.Z)>.2 then return false end
    if State.AllBodyCover then return false end
    if State.FallbackCase and math.abs(origin.X-15)>.01 then return false end
    if State.AllCandidatesFail and point and point.X>20.2 then return false end
    if State.ProjectileStaleOnly and origin.X>17 and point and point.X>24 then return false end
    if State.OriginalOriginBlocked and math.abs(origin.X-15)<0.01 then return false end
    if State.OldTorsoPathBlocked and origin.X>17 and point and point.X<=20.1 then return false end
    if State.CoverBlocksMoving and origin.X>16 then return false end
    if State.ProjectileBlocksMoving and origin.X>16 then return false end
    return true
end

-- INSERT_MAGIC_THROW_SELECTOR

local record={Item={}}
local muzzle=CFrame.new(0,0,0)
local startFrame,target,solution=targetSideKnifeThrow(record,muzzle,nil,false)
check(startFrame~=nil and target~=nil and solution~=nil,
    "stationary Magic Throw returns a valid target")
check(math.abs(startFrame.Position.X-15)<0.001
    and State.LastKnifeTargetSideScan.MovingRefinements==0,
    "stationary targets preserve the original safe candidate origin")
check(sampleCount==1,"stationary selection refreshes motion once")

State.ShortestCase=true
local previousSolves=solves
local shortestFrame=targetSideKnifeThrow(record,muzzle,nil,false)
check(shortestFrame and math.abs(shortestFrame.Position.X-17)<.001,
    "Magic Throw tries the shortest already-clear projectile route before longer paths")
check(State.LastKnifeTargetSideScan.EstimatedFlightMs
    and State.LastKnifeTargetSideScan.EstimatedFlightMs<35
    and solves==previousSolves+1,
    "short route reduces flight exposure without increasing full target scans")
check(State.LastKnifeTargetSideScan.Status:find("estimated flight",1,true)
    and State.LastKnifeTargetSideScan.Status:find("Server hit unknown",1,true),
    "flight-time diagnostics never claim the server confirmed a hit")
State.ShortestCase=false

movingVelocity=Vector3.new(35,0,0)
local movingBeforeSolves=solves
local movingBeforeSamples=sampleCount
local movingFrame,movingTarget,movingSolution=targetSideKnifeThrow(record,muzzle,nil,false)
check(movingFrame~=nil and movingTarget~=nil and movingSolution~=nil,
    "moving Magic Throw retains a valid target")
check(movingFrame.Position.X>17
    and State.LastKnifeTargetSideScan.MovingRefinements>0,
    "moving target leads the alternate origin forward")
local anticipatedDrift=movingSolution.Position.X-torso.Position.X
check(math.abs((movingFrame.Position.X-15)-anticipatedDrift)<1,
    "refined origin follows the latest predicted travel, not the stale first lead")
check(State.LastKnifeTargetSideScan.MovingShiftStuds>2
    and State.LastKnifeTargetSideScan.SourceDisplacement>15,
    "Magic Throw diagnostics expose the chosen moving-origin correction")
check(sampleCount==movingBeforeSamples+1 and solves-movingBeforeSolves<=5,
    "moving selection performs bounded prediction rescans")

movingVelocity=Vector3.new(-25,0,0)
local reverseFrame,reverseTarget=targetSideKnifeThrow(record,muzzle,nil,false)
check(reverseFrame and reverseTarget
    and reverseFrame.Position.X<15,
    "opponent sprinting toward the thrower shifts the Magic Throw origin backward")

movingVelocity=Vector3.new(0,0,32)
local sidewaysFrame,sidewaysTarget=targetSideKnifeThrow(record,muzzle,nil,false)
check(sidewaysFrame and sidewaysTarget
    and sidewaysFrame.Position.Z>2,
    "lateral strafing is predicted in three dimensions")

movingVelocity=Vector3.new(0,25,0)
local jumpingFrame,jumpingTarget=targetSideKnifeThrow(record,muzzle,nil,false)
check(jumpingFrame and jumpingTarget and jumpingFrame.Position.Y>2,
    "jumping target shifts the origin vertically before release")

projectileSpeed=700
movingVelocity=Vector3.new(280,0,0)
root.AssemblyLinearVelocity=movingVelocity
State.ForecastUseLead=true
local sprintFrame,sprintTarget,sprintSolution=targetSideKnifeThrow(record,muzzle,nil,false)
check(sprintFrame and sprintTarget and sprintSolution
    and State.LastKnifeTargetSideScan.FutureCandidates>0,
    "extremely fast moving opponent keeps a candidate when projectile interception is reachable")
check(State.LastKnifeTargetSideScan.MovingShiftStuds>10
    and sprintSolution.Position.X>torso.Position.X+10,
    "extreme sprinting retains meaningful forward motion lead rather than shooting stale torso")
check((State.LastKnifeTargetSideScan.ForecastHorizonMs or 0)>340
    and (State.LastKnifeTargetSideScan.ForecastShiftStuds or 0)>90,
    "extreme-speed M-mode source search uses actual impact lead, not the old 10-stud estimate")
State.ForecastUseLead=false
projectileSpeed=96
root.AssemblyLinearVelocity=Vector3.zero

movingVelocity=Vector3.new(35,0,0)
root.AssemblyLinearVelocity=movingVelocity
State.OriginalOriginBlocked=true
local futureFrame,futureTarget=targetSideKnifeThrow(record,muzzle,nil,false)
check(futureFrame and futureTarget and futureFrame.Position.X>18
    and State.LastKnifeTargetSideScan.FutureCandidates>0,
    "predicted future torso origins can succeed when every current-origin path is blocked")
local futureSolution=select(3,targetSideKnifeThrow(record,muzzle,nil,false))
check(futureSolution and math.abs((futureSolution.Position-futureFrame.Position).Magnitude-5)<1.5,
    "future-origin prediction does not add the same target travel a second time")
State.OldTorsoPathBlocked=true
local aheadFrame,aheadTarget=targetSideKnifeThrow(record,muzzle,nil,false)
check(aheadFrame and aheadTarget and State.LastKnifeTargetSideScan.FutureCandidates>0,
    "future origins validate the predicted body, not a blocked ray to its old torso position")
State.OldTorsoPathBlocked=false
State.OriginalOriginBlocked=false
root.AssemblyLinearVelocity=Vector3.zero

State.FallbackCase=true
root.AssemblyLinearVelocity=movingVelocity
local fallbackFrame,fallbackTarget=targetSideKnifeThrow(record,muzzle,nil,false)
check(fallbackFrame and fallbackTarget and math.abs(fallbackFrame.Position.X-15)<.01
    and State.LastKnifeTargetSideScan.FutureCandidates>0
    and State.LastKnifeTargetSideScan.CandidatesTried<=11,
    "a blocked future origin never discards a viable current-origin fallback")
State.FallbackCase=false
root.AssemblyLinearVelocity=Vector3.zero

State.ProjectileStaleOnly=true
local updatedFrame,updatedTarget=targetSideKnifeThrow(record,muzzle,nil,false)
check(updatedFrame and updatedTarget,
    "an obsolete predicted projectile path cannot veto a newly clear fresh solve")
State.ProjectileStaleOnly=false

State.BystanderStaleOnly=true
updatedFrame,updatedTarget=targetSideKnifeThrow(record,muzzle,nil,false)
check(updatedFrame and updatedTarget,
    "a stale bystander segment cannot veto a clear recalculated flight path")
State.BystanderStaleOnly=false

root.AssemblyLinearVelocity=movingVelocity
State.ForecastThrows=true
State.Config.MaxLead=-1
local fallbackOnError=targetSideKnifeThrow(record,muzzle,nil,false)
check(fallbackOnError~=nil,
    "bad forecast settings or callback errors preserve ordinary current-origin fallback")
State.Config.MaxLead=8
State.ForecastThrows=false
root.AssemblyLinearVelocity=Vector3.zero

State.CoverBlocksMoving=true
local blocked=targetSideKnifeThrow(record,muzzle,nil,false)
check(blocked==nil and State.LastKnifeTargetSideScan.WallRejected>0,
    "moving-origin adjustment cannot bypass cover checks")
State.CoverBlocksMoving=false

State.MuzzleOccluded=true
local rearFrame,rearTarget=targetSideKnifeThrow(record,muzzle,nil,false)
check(rearFrame and rearTarget and rearFrame.Position.X>torso.Position.X
    and State.LastKnifeTargetSideScan.SelectedBehindTarget,
    "M uses a rear-side candidate when the original handle-to-body path is covered")
State.MuzzleOccluded=false
local ordinaryFrame=targetSideKnifeThrow(record,muzzle,nil,false)
check(ordinaryFrame and not State.LastKnifeTargetSideScan.SelectedBehindTarget,
    "ordinary exposed targets retain front/side M candidate policy")

State.LateTorsoCase=true
State.MuzzleOccluded=true
local beforeLateMoving,beforeLateRoot=movingVelocity,root.AssemblyLinearVelocity
movingVelocity=Vector3.new(5,0,0)
root.AssemblyLinearVelocity=movingVelocity
local lateFrame,lateTarget=targetSideKnifeThrow(record,muzzle,nil,false)
check(lateFrame and lateTarget and math.abs(lateFrame.Position.X-22)<.01
    and State.LastKnifeTargetSideScan.FutureCandidates>0,
    "motion and head/limb seeds cannot discard the last previously eligible torso origin")
State.LateTorsoCase=false
State.MuzzleOccluded=false
movingVelocity=beforeLateMoving
root.AssemblyLinearVelocity=beforeLateRoot

State.HeadOnly=true
local headFrame,headTarget,headSolution=targetSideKnifeThrow(record,muzzle,nil,false)
check(headFrame and headTarget and headSolution.Position.Y==head.Position.Y
    and State.LastKnifeTargetSideScan.SelectedSeedPart=="Head"
    and State.LastKnifeTargetSideScan.PartialBodySeeds>0,
    "torso occlusion does not reject an exposed head from a verified knife origin")
State.HeadOnly=false

State.ShoulderOnly=true
local shoulderFrame,shoulderTarget,shoulderSolution=targetSideKnifeThrow(record,muzzle,nil,false)
check(shoulderFrame and shoulderTarget and math.abs(shoulderSolution.Position.Z-shoulder.Position.Z)<.01
    and State.LastKnifeTargetSideScan.SelectedSeedPart=="LeftUpperArm",
    "partially exposed shoulder can supply a valid throw when torso and head are hidden")
State.ShoulderOnly=false

State.HeadOnly=true
State.AllBodyCover=true
local allBlocked=targetSideKnifeThrow(record,muzzle,nil,false)
check(allBlocked==nil and State.LastKnifeTargetSideScan.WallRejected>0,
    "fully covered opponent is not falsely labelled locally hittable without a valid path")
State.AllBodyCover=false
State.HeadOnly=false

State.ProjectileBlocksMoving=true
blocked=targetSideKnifeThrow(record,muzzle,nil,false)
check(blocked==nil and State.LastKnifeTargetSideScan.WallRejected>0,
    "clear path to new origin is insufficient when the outgoing projectile would hit a wall")
State.ProjectileBlocksMoving=false

State.BystanderBlocksMoving=true
blocked=targetSideKnifeThrow(record,muzzle,nil,false)
check(blocked==nil and State.LastKnifeTargetSideScan.WallRejected>0,
    "moving-origin adjustment rejects an excluded player in the shot path")
State.BystanderBlocksMoving=false

State.BystanderBlocksFinal=true
blocked=targetSideKnifeThrow(record,muzzle,nil,false)
check(blocked==nil and State.LastKnifeTargetSideScan.WallRejected>0,
    "final predicted flight path rechecks excluded players after the last fresh solve")
State.BystanderBlocksFinal=false

State.MaxCostCase=true
State.AllCandidatesFail=true
local exhausted=targetSideKnifeThrow(record,muzzle,nil,false)
check(exhausted==nil and State.LastKnifeTargetSideScan.Solves<=18
    and State.LastKnifeTargetSideScan.BudgetExceeded,
    "worst-case rejected targets cannot trigger unbounded full prediction scans")
check(State.LastKnifeTargetSideScan.BudgetReason=="Solve limit"
    and State.LastKnifeTargetSideScan.Status:find("scan incomplete",1,true),
    "solve-budget exhaustion cannot be mislabeled as complete geometry rejection")
State.MaxCostCase=false
State.AllCandidatesFail=false

State.ForceBudgetTimeout=true
local expired=targetSideKnifeThrow(record,muzzle,nil,false)
check(expired==nil and State.LastKnifeTargetSideScan.BudgetExceeded
    and State.LastKnifeTargetSideScan.BudgetReason=="Time limit"
    and State.LastKnifeTargetSideScan.PlayersChecked==0
    and State.LastKnifeTargetSideScan.Status:find("scan incomplete",1,true),
    "whole-roster deadline stops before geometry when the motion refresh consumes the budget")
State.ForceBudgetTimeout=false
clockOffset=0

State.DelaySolverPastBudget=true
local overdue=targetSideKnifeThrow(record,muzzle,nil,false,.01)
check(overdue==nil and State.LastKnifeTargetSideScan.Selected==false
    and State.LastKnifeTargetSideScan.BudgetReason=="Time limit",
    "a successful body solve that returns after the deadline cannot be dispatched")
State.DelaySolverPastBudget=false
clockOffset=0

State.Rootless=true
local missingRoot=targetSideKnifeThrow(record,muzzle,nil,false)
check(missingRoot==nil and State.LastKnifeTargetSideScan.Eligible==0
    and State.LastKnifeTargetSideScan.LivingOutsideDetectedRoundArea==1
    and State.LastKnifeTargetSideScan.Status:find("outside the client-detected round area",1,true),
    "rootless target remains ineligible while healthy avatars outside detected areas are diagnosed separately")
State.Rootless=false

victim.Excluded=true
blocked=targetSideKnifeThrow(record,muzzle,nil,false)
check(blocked==nil and State.LastKnifeTargetSideScan.Eligible==0,
    "excluded targets cannot be selected after motion refinement")

-- Shot line: the throw uses the planned start and aim only when they cover more.
victim.Excluded=false
State.IsCombatTarget=State.IsCombatTarget or function() return true end
local planned,coverage=0,.95
root.Position=root.Position or vec(20,0,0)
local lineStart,linePoint=vec(1,2,3),vec(4,5,6)
State.PlanVirtualShot=function(kind,_,target,_,_,_,current)
    planned+=1
    check(kind=="Knife" and target==victim,"the throw line is planned for the selected opponent")
    return {Frame=CFrame.new(lineStart),Origin=lineStart,Point=linePoint,Coverage=coverage,Current=current and .4 or 0,Studs=8,
        Solution={Player=victim,Position=linePoint,BodyPoint=linePoint,AimPart="UpperTorso",KnifePredictionSpeed=96}}
end
local frame,aim,chosen=targetSideKnifeThrow(record,muzzle,nil,false)
check(frame and frame.Position==lineStart and aim.Position==linePoint and chosen.Position==linePoint
    and State.LastKnifeTargetSideScan.Selected and State.LastKnifeTargetSideScan.LineCoverage==.95,
    "a line that covers more positions replaces the single-point throw")
coverage=.41
frame,aim=targetSideKnifeThrow(record,muzzle,nil,false)
check(frame and frame.Position~=lineStart,"a line that is no better leaves the original throw alone")
State.AllCandidatesFail=true
coverage=.45
check(targetSideKnifeThrow(record,muzzle,nil,false)==nil,"an unlikely line is not thrown when nothing else solved")
coverage=.6
frame=targetSideKnifeThrow(record,muzzle,nil,false)
check(frame and frame.Position==lineStart,"a likely line is thrown when no single point solved")
State.AllCandidatesFail=false
victim.Excluded=true
local before=planned
check(targetSideKnifeThrow(record,muzzle,nil,false)==nil and planned==before,"a protected player is never planned for")
State.PlanVirtualShot=nil

print(("Moving Magic Throw selection passed: %d"):format(passed))
