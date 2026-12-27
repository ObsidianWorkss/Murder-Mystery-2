-- Source-extracted throw tests: every remote is a local mock, not a real weapon.
local passed=0
local function check(value,label)
    assert(value,label)
    passed+=1
end
local shots={}
local player={Character={}}
local handle={Position=Vector3.new(0,5,0),CFrame=CFrame.new(0,5,0),Parent=player.Character}
function handle:IsA(kind) return kind=="BasePart" end
function handle:FindFirstChild() return nil end
local remote={}
function remote:IsA(kind) return kind=="RemoteEvent" end
function remote:FireServer(origin,target)
    table.insert(shots,{Origin=origin,Target=target}); if State_order then table.insert(State_order,"throw") end
end
local events={}
-- Contacts of the knife in hand. "order" keeps what left first.
local contacts,order={},{}
local touched={IsA=function(_,kind) return kind=="RemoteEvent" end,
    FireServer=function(_,part) table.insert(contacts,part); table.insert(order,"contact") end}
function events:FindFirstChild(key) return key=="KnifeThrown" and remote or key=="HandleTouched" and touched or nil end
local item={Enabled=true,Parent=player.Character}
function item:GetAttribute(name) return name=="ThrowSpeed" and .1 or nil end
function item:FindFirstChild(name)
    if name=="Handle" then return handle end
    if name=="Events" then return events end
    return nil
end
local record={Kind="Knife",Item=item,LastStab=-math.huge,LastThrow=-math.huge,
    ThrowToken=0,Active=true,Charging=false}
local State={Config={KnifeAim=true,KnifeTargetSideShot=true,MaxRange=1000},
    Stats={SkippedKnifeThrows=0,KnifeRequests=0,KnifeReleaseRescans=0,StabContactReports=0},
    LastKnifeTargetSideScan={Status="All paths blocked",WallRejected=4}}
State.CanThrowKnife=function() return true end
State.ExitUndergroundForAttack=function() return true end
State.ExcludedPlayerInShotPath=function() return false end
State.IsPlayerExcluded=function() return false end
State.IsCombatTarget=function() return true end
local ready=function() return true end
local alive=function() return true end
local chooseTarget=function() return nil end
local aimPoint=function() return nil,nil,nil end
local covered={}
local clearPath=function(_,_,char) return not covered[char] end
local targetSideEffectiveLimit=function(value) return value end
local knifeThrowRetrySeconds=function() return .55 end
local knifeCursorFrame=function() return CFrame.new(0,5,-100),false end
local knifeFinalBodyEvidence=function() return true end
local knifeFinalSweepRequired=function() return false end
local knifeLimbReleaseEvidence=function() return true end
local reliableGunPart=function() return true end
local tryFullBodyKnifeRaycast=function() return false end
local screenOnly=false
State.MModeScreenOnly=function() return screenOnly end
State.FollowUp=function() end
local stopTracks=function() end
local playTrack=function() end
local knifeFeedback=function(message)
    State.KnifeFeedback={Message=message,Until=math.huge}
end
local task={
    wait=function() end,
    spawn=function(fn) fn() end,
}
local selected,blocked=true,true
local victim={Name="EligibleVictim",Character={FindFirstChild=function() return nil end}}
local function targetSideKnifeThrow()
    State.LastKnifeTargetSideScan={Status=selected and "Clear route" or "All paths blocked",
        WallRejected=selected and 0 or 4,Selected=selected}
    if not selected then return nil end
    return CFrame.new(15,5,0),CFrame.new(20,5,0),{
        Player=victim,Character=victim.Character,Position=Vector3.new(20,5,0),
    },victim.Name
end
local function knifeProjectilePathClear()
    return not blocked,blocked and "Knife width would hit cover" or nil
end
State_order=order
State.KnifeShotLine=function() return nil end -- no open spot beside anybody until a test says so
State.TrickTarget=function() return nil end
State.SeenTarget=function() return nil end
State.OpenPart=function(char,from)
    for _,name in ipairs({"UpperTorso","Torso","Head","LowerTorso","LeftUpperArm","RightUpperArm","Left Arm","Right Arm"}) do
        local part=char:FindFirstChild(name)
        if part and clearPath(from,part.Position,char) then return part end
    end
end
-- INSERT_THROW_CONTACT
-- INSERT_START_THROW
local ok=startThrow(record,victim,true)
check(ok and #shots==0 and State.Stats.SkippedKnifeThrows==1,
    "wall at release cancels an automatic experimental knife without sending any remote")
check(State.KnifeFeedback.Message:find("cover",1,true),
    "release cancellation communicates the wall to the player")
record.LastThrow,record.ThrowRetryAt=-math.huge,0
check(startThrow(record) and #shots==1 and State.Stats.SkippedKnifeThrows==1
    and State.LastRequest.OriginMode=="KnifeHandle" and (shots[1].Target.Position-Vector3.new(0,5,-100)).Magnitude<.001,
    "a throw made by hand leaves the hand instead and goes where you point")
table.remove(shots); State.Stats.KnifeRequests=0; record.LastThrow=-math.huge
blocked=false
selected=false
record.LastThrow=-math.huge
ok=startThrow(record,victim,true)
check(ok and #shots==0 and State.Stats.SkippedKnifeThrows==2,
    "an automatic throw without a clear candidate cancels rather than firing at the cursor or a wall")
record.ThrowRetryAt=0
selected=true
record.LastThrow=-math.huge
ok=startThrow(record)
check(ok and #shots==1 and State.Stats.KnifeRequests==1,
    "clear experimental trajectory sends exactly one knife request")
check(State.LastRequest.OriginMode=="KnifeTargetSideExperimental"
    and (shots[1].Origin.Position-Vector3.new(15,5,0)).Magnitude<.001,
    "clear experimental shot records its actual selected origin")
selected=false
record.LastThrow=-math.huge
check(startThrow(record) and #shots==2 and (shots[2].Target.Position-Vector3.new(0,5,-100)).Magnitude<.001,
    "a throw by hand without a candidate follows the cursor")
table.remove(shots)
selected=true
State.Config.KnifeAim=false
record.LastThrow=-math.huge
ok=startThrow(record)
check(not ok and #shots==1,
    "turning off prediction cannot accidentally send a blind experimental knife")
-- Magic throw goes straight at its target; without it a wall in front of the knife still counts.
State.Config.KnifeAim=true
local lane=true
State.KnifeShotLine=function(_,_,target)
    return lane and {Frame=CFrame.new(18,5,3),Origin=Vector3.new(18,5,3),Point=Vector3.new(20,5,0),Coverage=.97,Studs=4,
        Solution={Player=target,Character=target.Character,Position=Vector3.new(20,5,0)}} or nil
end
State.IsCombatTarget=function() return true end
local before=#shots
record.LastThrow=-math.huge
check(startThrow(record,victim,true,nil,true) and #shots==before+1
    and (shots[#shots].Origin.Position-Vector3.new(18,5,3)).Magnitude<.001,
    "magic throw reaches a chosen player the knife in your hand has no clear way to")
State.NearestOpponent=function(kind) return kind=="Knife" and victim or nil end
record.LastThrow=-math.huge
check(startThrow(record) and #shots==before+2
    and (shots[#shots].Origin.Position-Vector3.new(18,5,3)).Magnitude<.001,
    "a click with magic throw on goes straight for the nearest opponent")
lane=false
record.LastThrow,record.ThrowRetryAt=-math.huge,0
check(startThrow(record,victim,true,nil,true) and #shots==before+2,"with no open spot beside them nothing is thrown")
lane=true
State.Config.KnifeTargetSideShot=false
record.LastThrow,record.ThrowRetryAt=-math.huge,0
check(not startThrow(record,victim,true,nil,true) and #shots==before+2,
    "with magic throw off nobody behind a wall is thrown at")

-- Contact throws: the hit leaves with the throw, whatever the target does next.
local function body(name,parts)
    local char={Name=name}
    function char:FindFirstChild(key) return parts[key] end
    return {Name=name,Character=char}
end
local runner=body("Runner",{UpperTorso={Name="UpperTorso",Position=Vector3.new(60,5,0)}})
local function reset() record.LastThrow,record.ThrowRetryAt=-math.huge,0; table.clear(contacts); table.clear(order); table.clear(covered) end
local predicted=true
aimPoint=function(_,wanted)
    if not predicted then return nil,nil,nil end
    local target=wanted or runner
    return CFrame.new(60,5,0),target.Name,{Player=target,Character=target.Character,Position=Vector3.new(60,5,0)}
end
chooseTarget=function() return {Player=runner} end
State.Config.KnifeTargetSideShot=false
reset(); before=#shots
check(startThrow(record) and #contacts==1 and #shots==before+1,"an ordinary throw sends one contact and one blade")
check(order[1]=="contact" and order[2]=="throw","the contact leaves before the blade, while the knife is still in the hand")
check(contacts[1].Name=="UpperTorso" and State.LastStabContact.Source=="Throw","the contact names a body part of the target")
-- To the server this has to look like one contact of the kill aura: the knife still in the hand, nothing sent before it.
do
    local wait,parent=task.wait,nil
    local fire=touched.FireServer
    touched.FireServer=function(self,part) parent=item.Parent; fire(self,part) end
    task.wait=function(seconds) table.insert(order,"wait") end
    reset(); startThrow(record)
    check(table.concat(order," ")=="wait contact throw","nothing is sent during the charge, and no pause separates the contact from the blade")
    check(parent==player.Character,"the knife is in the hand when the contact leaves")
    task.wait=wait; touched.FireServer=fire
end
reset(); covered[runner.Character]=true
startThrow(record)
check(#contacts==0,"without magic throw nobody behind a wall is touched")
reset(); covered[runner.Character]=true
State.Config.KnifeTargetSideShot=true; State.NearestOpponent=function() return runner end
startThrow(record)
check(#contacts==1,"magic throw reaches through the wall")
State.Config.KnifeTargetSideShot=false
-- Nobody can predict this one, so there is no blade solution at all.
reset(); predicted=false; State.TrickTarget=function(kind,magic,onScreen) return kind=="Knife" and not magic and onScreen==screenOnly and runner or nil end
startThrow(record)
check(#contacts==1,"a target whose path cannot be predicted is still hit")
reset(); screenOnly=true
startThrow(record)
check(#contacts==1,"and is only looked for on screen when the aim is limited to the screen")
screenOnly=false
reset(); before=#shots
startThrow(record)
check(#shots==before+1 and (shots[#shots].Origin.Position-Vector3.new(18,5,3)).Magnitude<.001
    and State.LastRequest.Target==runner.Name and not State.LastRequest.ManualFallback,
    "a throw by hand goes at whoever is in plain view, not at the cursor")
reset(); lane=false
startThrow(record)
check(#contacts==1 and State.LastRequest.ManualFallback,"without a spot beside them the blade follows the cursor and the contact still goes out")
lane=true
reset(); local choose=chooseTarget; chooseTarget=function() return nil end
startThrow(record,nil,true)
check(#contacts==0,"an automatic throw without a target of its own touches nobody")
local asked
State.SeenTarget=function(kind,wanted,onScreen) asked={kind,wanted,onScreen}; return runner end
reset(); before=#shots
check(startThrow(record,nil,true) and #shots==before+1 and #contacts==1 and State.LastRequest.Target==runner.Name,
    "an automatic throw takes somebody in plain view when the knife has no clean line")
check(asked[1]=="Knife" and asked[2]==nil and asked[3]==true,"and looks for them on your screen")
reset(); lane=false; before=#shots
startThrow(record,nil,true)
check(#shots==before and #contacts==0,"but is cancelled when there is no spot beside them")
lane=true; State.SeenTarget=function() return nil end
chooseTarget=choose
predicted=true
reset(); State.Config.MaxRange=50
startThrow(record)
check(#contacts==0,"nobody beyond your maximum range is touched")
State.Config.UnlimitedCombatRange=true; reset()
startThrow(record)
check(#contacts==1,"unless the range is unlimited")
State.Config.MaxRange,State.Config.UnlimitedCombatRange=1000,false
-- The knife leaves as soon as the charge is over, however unsure the line is.
reset(); covered[runner.Character]=true; local waits=0; before=#shots
task.wait=function() waits+=1 end
local line=State.KnifeShotLine
State.KnifeShotLine=function(...) local plan=line(...); if plan then plan.Coverage=.2 end; return plan end
startThrow(record)
check(waits==1 and #shots==before+1,"a throw is never held back after its charge")
State.KnifeShotLine=line; task.wait=function() end
reset(); State.IsPlayerExcluded=function(p) return p==runner end
startThrow(record)
check(#contacts==0,"a protected player is never touched")
State.IsPlayerExcluded=function() return false end
State.IsCombatTarget=function() return true end
reset(); State.IsCombatTarget=function() return false end
startThrow(record)
check(#contacts==0,"somebody who is no opponent in this mode is never touched")
State.IsCombatTarget=function() return true end
reset(); State.Config.KnifeAim=false
startThrow(record)
check(#contacts==0,"with knife aim off the throw is only a blade")
State.Config.KnifeAim=true
reset()
startThrow(record,runner,true,function() return false end)
check(#contacts==0,"a stopped automatic throw touches nobody")
reset(); ready=function() return #contacts>0 end
check(not startThrow(record) and #contacts==0,"no contact with a knife that is not ready")
print(passed.." wall-safe knife send assertions passed")
