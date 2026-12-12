local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
local now=100
local os={clock=function() return now end}
local State={Config={StabSweep=true},IsPlayerExcluded=function() return false end}
local player={Character=nil}
local opponent={Character={}}
opponent.Character.HumanoidRootPart={Position={X=3,Y=0,Z=0}}
function opponent.Character:FindFirstChild(name) return self[name] end
local roster={player,opponent}
local Players={GetPlayers=function() return roster end}
local function alive() return true end
local function ready() return true end
local handle={Size={X=1,Y=1,Z=1},CFrame={Position={X=0,Y=0,Z=0}}}
function handle:IsA(name) return name=="BasePart" end
local availableHandle=handle
local item={FindFirstChild=function(_,name)
    return name=="Handle" and availableHandle or nil
end}
local record={Kind="Knife",Item=item,StabbingUntil=110,BladeTime=99,
    BladeFrame={Position={X=2,Y=0,Z=0}}}
local workspace={GetPartsInPart=function() return {} end}
local function reportStabContact() error("no contact expected in this test") end
-- INSERT_STAB_SCAN

local ok=pcall(scanStabContacts,record)
check(ok and record.BladeFrame==nil and record.BladeTime==nil,
    "character removal clears old blade sweep state without an exception")

player.Character={FindFirstChild=function() return nil end}
record.BladeFrame,record.BladeTime=handle.CFrame,100
ok=pcall(scanStabContacts,record)
check(ok and record.BladeFrame==nil and record.BladeTime==nil,
    "temporarily missing owner HumanoidRootPart does not crash active sweep")

player.Character={FindFirstChild=function(_,name)
    return name=="HumanoidRootPart" and {Position={X=0,Y=0,Z=0}} or nil
end}
availableHandle=nil
record.BladeFrame,record.BladeTime=handle.CFrame,100
ok=pcall(scanStabContacts,record)
check(ok and record.BladeFrame==nil and record.BladeTime==nil,
    "unequipped handle invalidates stale blade source before later re-equip")

availableHandle=handle
roster={player}
ok=pcall(scanStabContacts,record)
check(ok and record.BladeFrame==handle.CFrame and record.BladeTime==now,
    "re-equipped valid handle records a fresh sweep frame")

State.Config.StabSweep=false
ok=pcall(scanStabContacts,record)
check(ok and record.BladeFrame==nil and record.BladeTime==nil,
    "disabling sweep removes both stale frame and timestamp")

print(passed.." knife stab sweep lifecycle assertions passed")
