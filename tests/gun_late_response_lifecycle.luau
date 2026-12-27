local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
local now=100
local os={clock=function() return now end}
local player={Character={}}
local workspace={}
local State={
    PendingGun={},
    ShotLog={},
    GunShotSequence=1,
    Stats={GunReplies=0},
    MatchGunFeedback=function() return 1,"Heuristic" end,
    RecordGunResponseLatency=function() end,
    ClassifyGunServerHit=function() return "NoReportedHit" end,
    ShotTimingText=function() return "" end,
}
local gunFired={OnClientEvent={}}
function gunFired:IsA(kind) return kind=="RemoteEvent" end
local weaponService={FindFirstChild=function(_,name)
    return name=="GunFired" and gunFired or nil
end}
local RS={ClientServices={FindFirstChild=function(_,name)
    return name=="WeaponService" and weaponService or nil
end}}
local response
local function connect(signal,callback)
    assert(signal==gunFired.OnClientEvent)
    response=callback
end
local function typeof(value) return type(value) end
-- INSERT_GUN_RESPONSE

local record={Tracks=nil}
local pending={ShotId=1,Record=record,OriginMode="CharacterMuzzle",SentAt=99.96,
    Origin=nil,OwnCharacter=player.Character,Target=nil}
table.insert(State.PendingGun,pending)
local ok,err=pcall(response,nil,nil,nil,nil)
check(ok and #State.PendingGun==0 and State.Stats.GunReplies==1
    and #State.ShotLog==1 and State.ShotLog[1].ShotId==1,
    "late correlated reply is logged even when its weapon tracks were destroyed")
check(State.LastGunFeedback and State.LastGunFeedback.Message=="Server shot received",
    "late reply still updates the feedback message and outcome")

State.GunShotSequence=2
local plays=0
record={Tracks={Shoot={Play=function() plays+=1 end}}}
pending={ShotId=2,Record=record,OriginMode="TargetSideExperimental",
    SentAt=99.98,OwnCharacter=player.Character}
table.insert(State.PendingGun,pending)
ok,err=pcall(response,nil,nil,nil,nil)
check(ok and plays==1 and State.Stats.GunReplies==2
    and #State.ShotLog==2 and State.ShotLog[2].OriginMode=="TargetSideExperimental",
    "an intact weapon still plays its server-confirmed animation exactly once")

print(passed.." gun late-response lifecycle assertions passed")
