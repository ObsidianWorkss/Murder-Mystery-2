-- The production contact reporter must not send a delayed automated touch
-- after triggerbot is disabled or focus/input is lost. No real remotes.
local meta={}
local function vec(x) return setmetatable({X=x},meta) end
meta.__sub=function(a,b) return vec(a.X-b.X) end
meta.__index=function(a,key)
    if key=="Magnitude" then return math.abs(a.X) end
end
local allowed=false
local sends=0
local State={Stats={StabContactReports=0},Triggerbot={}}
State.Triggerbot.CanContact=function() return allowed end
State.IsPlayerExcluded=function() return false end
State.IsCombatTarget=function() return true end
local ownRoot={Position=vec(0)}
local char={}
local targetRoot={Position=vec(5)}
function char:FindFirstChild(name)
    return name=="HumanoidRootPart" and targetRoot or nil
end
local hit={Name="UpperTorso",Parent=char,Transparency=0,Position=vec(5)}
function hit:IsA(name) return name=="BasePart" end
function hit:IsDescendantOf(owner) return owner==char end
local target={Name="Target",Character=char}
local player={Name="Local",Character={FindFirstChild=function(_,name)
    return name=="HumanoidRootPart" and ownRoot or nil
end}}
local Players={GetPlayers=function() return {target} end}
local ready=function() return true end
local alive=function() return true end
local clearPath=function() return true end
local bodyPartSet={UpperTorso=true}
local os={clock=function() return 12 end}
local remote={FireServer=function(_,part)
    assert(part==hit)
    sends+=1
end}
local events={FindFirstChild=function(_,name)
    return name=="HandleTouched" and remote or nil
end}
local item={FindFirstChild=function(_,name)
    return name=="Events" and events or nil
end}
local record={TriggerbotStab=true,Item=item,StabbingUntil=13,
    StabContacts={},StabContactFailures={},AuraStab=false}
-- INSERT_REPORT_STAB_CONTACT

local passed=0
local function check(value,message)
    assert(value,message)
    passed+=1
    print("PASS: "..message)
end
reportStabContact(record,hit,"Triggerbot")
check(sends==0,"turned-off trigger never reports a delayed blade contact")
allowed=true
record.TriggerbotStabCancelled=false
reportStabContact(record,hit,"Triggerbot")
check(sends==1 and State.Stats.StabContactReports==1,
    "active trigger swing retains its normal one-contact policy")
record.StabContacts={}
allowed=false
reportStabContact(record,hit,"NativeTouch")
check(sends==1 and record.TriggerbotStabCancelled==true,
    "focus loss permanently cancels the current trigger swing's contact window")
allowed=true
reportStabContact(record,hit,"NativeTouch")
check(sends==1,
    "regaining focus cannot revive the cancelled old trigger swing")
State.Triggerbot.CanContact=function() error("focus state unavailable") end
record.StabContacts={}
record.TriggerbotStabCancelled=false
reportStabContact(record,hit,"Triggerbot")
check(sends==1 and record.TriggerbotStabCancelled==true,
    "failed trigger-state read permanently cancels the old swing")
record.TriggerbotStab=false
reportStabContact(record,hit,"BladeSweep")
check(sends==2,"ordinary manual swing remains independent of the trigger toggle")
print(("Trigger contact opt-out passed: %d"):format(passed))
