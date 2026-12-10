-- Successful manual stab must replace any stale trigger-owned contact marker.
-- The real production stab function is extracted here; no live remotes.
local now=24
local os={clock=function() return now end}
local sends=0
local State={Stats={StabRequests=0}}
local ready=function() return true end
local stopTracks=function() end
local playTrack=function() end
local remote={IsA=function(_,name) return name=="RemoteEvent" end,
    FireServer=function() sends+=1 end}
local events={FindFirstChild=function(_,name)
    return name=="KnifeStabbed" and remote or nil
end}
local handle={CFrame={}}
local item={
    GetAttribute=function(_,name) return name=="ThrowSpeed" and 1 or nil end,
    FindFirstChild=function(_,name)
        return name=="Events" and events or name=="Handle" and handle or nil
    end,
}
local record={Item=item,ThrowToken=0,Charging=false,
    LastStab=-math.huge,LastThrow=-math.huge,
    TriggerbotStab=true,TriggerbotStabCancelled=true,Tracks={}}
-- INSERT_PRODUCTION_MANUAL_STAB

local checked=0
local function check(ok,desc)
    assert(ok,desc)
    checked+=1
    print("PASS: "..desc)
end
check(stabKnife(record,nil)==true and sends==1,
    "new manual stab sends one valid local request")
check(record.TriggerbotStab==false and record.TriggerbotStabCancelled==false,
    "new manual stab resets both stale automatic-contact markers")
check(record.StabbingUntil>now and State.Stats.StabRequests==1,
    "manual stab keeps its normal current-window bookkeeping")
print(("Manual stab marker reset passed: %d"):format(checked))
