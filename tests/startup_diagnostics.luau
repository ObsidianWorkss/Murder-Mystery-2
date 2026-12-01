local passed=0
local function check(v,msg) assert(v,msg);passed+=1;print("PASS: "..msg) end
local State={Version="1.0.0-rc.82",Running=true,InstanceToken="session",
    Startup={Phase="Initializing",UIReady=false},InputMode="PC",
    MobileUI={MenuOpen=false,Destroyed=false}}
local player={}
function player:GetAttribute(key)
    return key=="MM2UniversalInstance" and "session" or nil
end
-- INSERT_STARTUP_DIAGNOSTICS
local before=State.GetStartupDiagnostics()
check(before.Phase=="Initializing" and not before.UIReady
    and not before.MenuAvailable and before.InstanceActive,
    "diagnostics distinguish initialization from an actually ready menu")
State.Startup.Phase="Menu created"
State.Startup.UIReady=true
State.MobileUI.MenuOpen=true
State.MobileUI.ShowMenu=function() return true end
local after=State.GetStartupDiagnostics()
check(after.UIReady and after.MenuAvailable and after.MenuOpen
    and after.InputMode=="PC" and after.Version==State.Version,
    "diagnostics report successful menu initialization and available recovery")
State.MobileUI.Destroyed=true
check(State.GetStartupDiagnostics().MenuDestroyed,
    "diagnostics detect a destroyed menu instead of reporting a healthy UI")
State.Startup.Phase="Menu failed"
check(State.GetStartupDiagnostics().Phase=="Menu failed",
    "diagnostics surface a failed UI startup phase")
print(passed.." startup diagnostics assertions passed")
