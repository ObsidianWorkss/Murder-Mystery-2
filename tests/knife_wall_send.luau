-- Source-extracted throw tests: every remote is a local mock, not a real weapon.
local passed=0
local function check(value,label)
    assert(value,label)
    passed+=1
end
local shots={}
local player={Character={}}
local handle={Position=Vector3.new(0,5,0),CFrame=CFrame.new(0,5,0)}
function handle:IsA(kind) return kind=="BasePart" end
function handle:FindFirstChild() return nil end
local remote={}
function remote:IsA(kind) return kind=="RemoteEvent" end
function remote:FireServer(origin,target)
    table.insert(shots,{Origin=origin,Target=target})
end
local events={}
function events:FindFirstChild(key) return key=="KnifeThrown" and remote or nil end
local item={Enabled=true,Parent=player.Character}
function item:GetAttribute(name) return name=="ThrowSpeed" and .1 or nil end
function item:FindFirstChild(name)
    if name=="Handle" then return handle end
    if name=="Events" then return events end
    return nil
end
local record={Kind="Knife",Item=item,LastStab=-math.huge,LastThrow=-math.huge,
    ThrowToken=0,Active=true,Charging=false}
local State={Config={KnifeAim=true,KnifeTargetSideShot=true},
    Stats={SkippedKnifeThrows=0,KnifeRequests=0,KnifeReleaseRescans=0},
    LastKnifeTargetSideScan={Status="All paths blocked",WallRejected=4}}
State.CanThrowKnife=function() return true end
State.ExitUndergroundForAttack=function() return true end
State.ExcludedPlayerInShotPath=function() return false end
State.IsPlayerExcluded=function() return false end
local ready=function() return true end
local alive=function() return true end
local chooseTarget=function() return nil end
local aimPoint=function() return nil,nil,nil end
local clearPath=function() return true end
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
local victim={Name="EligibleVictim",Character={}}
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
-- INSERT_START_THROW
local ok=startThrow(record)
check(ok and #shots==0 and State.Stats.SkippedKnifeThrows==1,
    "wall at release cancels experimental knife without sending any remote")
check(State.KnifeFeedback.Message:find("cover",1,true),
    "release cancellation communicates the wall to the player")
blocked=false
selected=false
record.LastThrow=-math.huge
ok=startThrow(record)
check(ok and #shots==0 and State.Stats.SkippedKnifeThrows==2,
    "no clear candidate cancels rather than firing at the cursor or a wall")
selected=true
record.LastThrow=-math.huge
ok=startThrow(record)
check(ok and #shots==1 and State.Stats.KnifeRequests==1,
    "clear experimental trajectory sends exactly one knife request")
check(State.LastRequest.OriginMode=="KnifeTargetSideExperimental"
    and (shots[1].Origin.Position-Vector3.new(15,5,0)).Magnitude<.001,
    "clear experimental shot records its actual selected origin")
State.Config.KnifeAim=false
record.LastThrow=-math.huge
ok=startThrow(record)
check(not ok and #shots==1,
    "turning off prediction cannot accidentally send a blind experimental knife")
-- Magic throw goes straight at its target; without it a wall in front of the knife still counts.
State.Config.KnifeAim,State.Config.SureShot=true,true
State.HoldForSureShot=function() return false end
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
print(passed.." wall-safe knife send assertions passed")
