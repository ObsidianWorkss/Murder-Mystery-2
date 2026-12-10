-- Extracted final gun-path gate must re-sample bystanders after hybrid scans.
-- This exercises the real sendGun statements without sending a remote call.
local State={}
local snapshots=0
State.CreateGunPathSnapshot=function()
    snapshots+=1
    return {Revision=snapshots,NewBlockedEquipment=true}
end
local checkedRevision
State.GunPathClear=function(snapshot)
    checkedRevision=snapshot.Revision
    return not snapshot.NewBlockedEquipment
end
local snapshot={Revision=0,NewBlockedEquipment=false}
local manual=false
local origin={}
local targetFrame={Position={}}
local targetCharacter={}
local skipped
local function skip(reason) skipped=reason;return false end
local function finalPathGate()
    -- INSERT_GUN_FINAL_PATH
    return true
end

local checked=0
local function check(ok,description)
    assert(ok,description)
    checked+=1
    print("PASS: "..description)
end
check(finalPathGate()==false and snapshots==1
    and checkedRevision==1 and skipped:find("cross",1,true),
    "late avatar/equipment entrant blocks the shot after a fresh final snapshot")
manual=true
checkedRevision=nil
skipped=nil
check(finalPathGate()==true and snapshots==1 and checkedRevision==nil,
    "unassisted manual cursor fire does not acquire new assisted path checks")
manual=false
State.GunPathClear=function(s)
    checkedRevision=s.Revision
    return true
end
check(finalPathGate()==true and snapshots==2 and checkedRevision==2,
    "clear refreshed lane keeps an eligible target request available")
print(("Gun final blocker refresh passed: %d"):format(checked))
