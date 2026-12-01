local passed=0
local function check(v,msg) assert(v,msg);passed+=1;print("PASS: "..msg) end
local State={Version="1.0.0-rc.83",Running=true,InstanceToken="session",
    Startup={Phase="Initializing",UIReady=false},InputMode="PC",
    MobileUI={MenuOpen=false,Destroyed=false}}
local token="session"
local player={}
function player:GetAttribute(key)
    return key=="MM2UniversalInstance" and token or nil
end
-- INSERT_STARTUP_DIAGNOSTICS
local before=State.GetStartupDiagnostics()
check(before.Phase=="Initializing" and not before.UIReady
    and not before.MenuAvailable and before.InstanceActive,
    "diagnostics distinguish initialization from an actually ready menu")
local initialHealth=State.GetHealthStatus()
check(initialHealth.Status=="Attention" and initialHealth.IssueCount==1
    and initialHealth.Issues[1]:find("Startup incomplete",1,true),
    "system health accurately identifies a startup that has not completed")
State.Startup.Phase="Menu created"
State.Startup.UIReady=true
State.MobileUI.MenuOpen=true
State.MobileUI.ShowMenu=function() return true end
State.MobileUI.RootGui={Parent={},Enabled=true}
State.MobileUI.MenuHotkeyBound=true
State.Startup.Phase="Ready"
local after=State.GetStartupDiagnostics()
check(after.UIReady and after.MenuAvailable and after.MenuOpen
    and after.InputMode=="PC" and after.Version==State.Version
    and after.MenuGuiPresent and after.MenuGuiEnabled and after.MenuHotkeyBound,
    "diagnostics report successful menu initialization and available recovery")
local healthy=State.GetHealthStatus()
check(healthy.Status=="Healthy" and healthy.IssueCount==0
    and State.GetHealthSummary():find("Healthy",1,true),
    "healthy state is not mistaken for a conflict when the menu is working")
State.MobileUI.MenuOpen=false
check(State.GetHealthStatus().Status=="Healthy",
    "intentionally closing the menu does not produce a false health warning")
State.MobileUI.RootGui.Enabled=false
check(State.GetHealthStatus().Status=="Attention"
    and State.GetHealthSummary():find("ScreenGui",1,true),
    "disabled UI is diagnosed separately from ordinary closed-menu state")
State.MobileUI.RootGui.Enabled=true
State.MobileUI.RootGui.Parent=nil
check(State.GetHealthStatus().Status=="Attention",
    "detached menu ScreenGui is detected even if the UI object still exists")
State.MobileUI.RootGui.Parent={}
State.MobileUI.MenuHotkeyBound=false
check(State.GetHealthStatus().Status=="Attention"
    and State.GetHealthSummary():find("hotkey",1,true),
    "lost PC menu shortcut is reported as a recoverable UI issue")
State.MobileUI.MenuHotkeyBound=true
State.FeatureGuard={Snapshot=function()
    return {Weapons={Consecutive=4},GunPickup={Consecutive=2},
        PlayerESP={Consecutive=6},ThreatWarning={Consecutive=0}}
end}
local failing=State.GetHealthStatus()
check(failing.Status=="Attention" and #failing.FailingFeatures==2
    and failing.FailingFeatures[1]=="PlayerESP"
    and failing.FailingFeatures[2]=="Weapons",
    "health check reports only repeatedly failing features in deterministic order")
State.FeatureGuard=nil
token="different session"
local outdated=State.GetHealthStatus()
check(outdated.Status=="Stopped" and not outdated.RecoveryAvailable
    and outdated.Issues[1]:find("replaced this copy",1,true),
    "superseded MM2 instances are identified and cannot present as healthy")
token="session"
State.MobileUI.Destroyed=true
check(State.GetStartupDiagnostics().MenuDestroyed,
    "diagnostics detect a destroyed menu instead of reporting a healthy UI")
State.Startup.Phase="Menu failed"
check(State.GetStartupDiagnostics().Phase=="Menu failed",
    "diagnostics surface a failed UI startup phase")
print(passed.." startup diagnostics assertions passed")
