-- Source-extracted __namecall wrapper: only successful, eligible native
-- pass-through shots update the shared cooldown. No real network calls.
local now=42
local os={clock=function() return now end}
local State={Config={SmartNormalShot=false}}
local hook={Enabled=true,Remotes={},OwnerState=State}
local remote={}
hook.Remotes[remote]=true
local calls=0
local originalNamecall=function()
    calls+=1
    return "sent"
end
local caller=false
local getnamecallmethod=function() return "FireServer" end
local checkcaller=function() return caller end
local function typeof(value)
    return type(value)=="table" and value.Kind or type(value)
end
-- INSERT_NATIVE_PASSTHROUGH_WRAPPER

local passed=0
local function check(value,description)
    assert(value,description)
    passed+=1
    print("PASS: "..description)
end
check(intercepted(remote,"native-source","native-target")=="sent"
    and calls==1 and State.LastGunSentAt==now,
    "native manual pass-through keeps a global successful gun send timestamp")
State.LastGunSentAt=nil
hook.Remotes[remote]=nil
check(intercepted(remote,"other","remote")=="sent"
    and calls==2 and State.LastGunSentAt==nil,
    "unrelated remotes cannot alter gun cooldown")
hook.Remotes[remote]=true
caller=true
check(intercepted(remote,"executor","request")=="sent"
    and calls==3 and State.LastGunSentAt==nil,
    "script-owned namecalls do not acquire a false native cooldown")
caller=false
hook.Resolve=function() return false end
local frame={Kind="CFrame"}
check(intercepted(remote,frame,frame)==nil
    and calls==3 and State.LastGunSentAt==nil and hook.Held==1,
    "an intentionally held native shot never starts the gun cooldown")
hook.Resolve=nil
originalNamecall=function() error("transport failed") end
local ok=pcall(intercepted,remote,"native-source","native-target")
check(not ok and State.LastGunSentAt==nil,
    "failed native pass-through does not advance the cooldown or hide the error")
print(("Native pass-through cooldown passed: %d"):format(passed))
