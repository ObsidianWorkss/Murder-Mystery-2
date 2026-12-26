-- Isolated knife origin choice. All player, geometry and weapon calls are mocks.
local passed=0
local function check(value,label)
    assert(value,label)
    passed+=1
end
local torso={Position=Vector3.new(20,0,0)}
local character={}
function character:FindFirstChild(name)
    return name=="UpperTorso" and torso or nil
end
local victim={Name="TestTarget",UserId=2,Character=character}
local player={Name="Own",UserId=1,Character={}}
local Players={GetPlayers=function() return {player,victim} end}
local State={Config={KnifeTargetSideStuds=1000,KnifeAllDirections=true},
    Invis={Active=true,Phase="Active"}}
State.IsCombatTarget=function() return true end
State.IsPlayerExcluded=function(t) return t.Excluded==true end
State.IsAimPointOnScreen=function() return false end
State.ExcludedPlayerInShotPath=function() return false end
local alive=function() return true end
local targetSideStudLimit=function(x) return math.clamp(x,3,1000) end
local targetSideEffectiveLimit=targetSideStudLimit
local saw1000,sawDistant=false,false
local function targetSideGunFrames(_,_,_,distance,invisible)
    saw1000=distance==1000
    sawDistant=invisible==true
    return {{Frame=CFrame.new(10,0,0),Studs=10},
        {Frame=CFrame.new(15,0,0),Studs=5}}
end
local forceBlocked=false
local function knifeProjectilePathClear(origin,position)
    return not forceBlocked and origin.X==10
end
local chooseTarget=function(_,origin,_,other)
    if other~=victim then return nil end
    return {Player=victim,Character=character,Position=torso.Position,CursorDistance=50}
end
local sampleMotion=function() end
local clearPath=function() return true end
local knifePartialSeedPartNames={}
local knifeForecastShift=function() return Vector3.zero end
-- INSERT_KNIFE_ORIGIN_CHOOSER
local record={Item={}}
local muzzle=CFrame.new(0,0,0)
local frame,target,solution,name=targetSideKnifeThrow(record,muzzle,nil,false)
check(frame~=nil and target~=nil and solution~=nil and name==victim.Name,
    "selector returns a valid target despite the first blocked knife origin")
check((frame.Position-Vector3.new(10,0,0)).Magnitude<.001
    and State.LastKnifeTargetSideScan.SelectedStuds==10,
    "selector uses the second clear candidate instead of hitting the first wall")
check(State.LastKnifeTargetSideScan.WallRejected==1
    and State.LastKnifeTargetSideScan.CandidatesTried==2,
    "blocked candidate is counted and a second one is actually evaluated")
check(saw1000 and sawDistant and State.LastKnifeTargetSideScan.InvisibilityPhase=="Active",
    "invisibility source and 1000-stud setting are passed to geometry search")
forceBlocked=true
frame,target=targetSideKnifeThrow(record,muzzle,nil,false)
check(frame==nil and target==nil and not State.LastKnifeTargetSideScan.Selected,
    "fully covered enemy never returns an experimental knife origin")
check(State.LastKnifeTargetSideScan.Status:find("cover",1,true),
    "fully blocked selection explains the wall rather than claiming a hit")
forceBlocked=false
victim.Excluded=true
frame=targetSideKnifeThrow(record,muzzle,nil,false)
check(frame==nil and State.LastKnifeTargetSideScan.Eligible==0,
    "excluded target is never selected even with an available origin")
print(passed.." wall-safe knife origin selection assertions passed")
