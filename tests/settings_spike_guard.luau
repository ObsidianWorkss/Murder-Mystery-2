-- Source-extracted settings regression: executor file writes cannot run inside a live round.
local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
-- INSERT_SETTINGS

local now=10
local playing=true
local spectating=false
local writes={}
local State={Config={Aim=true,Triggerbot=false,MenuTheme="Midnight"},Performance={}}
local player={}
-- INSERT_PHASE_GUARD
State.BehaviorRecorder={Phase="Playing"}
check(State.IsCombatOrSpectating(),
    "active match blocks disk persistence")
State.BehaviorRecorder.Phase="Spectating"
check(State.IsCombatOrSpectating(),
    "spectator camera remains protected against synchronous saves")
State.Config.BehaviorRecording=false
check(not State.IsCombatOrSpectating(),
    "stopped recorder cannot leave a stale spectating guard forever")
State.GameContext={InRound=function() return true end}
check(State.IsCombatOrSpectating(),
    "disabled recorder still prevents disk writes for active game combat")
State.GameContext.InRound=function() return false end
State.Config.BehaviorRecording=true
State.BehaviorRecorder.Phase="Idle"
check(not State.IsCombatOrSpectating(),
    "true lobby idle permits deferred settings and learning saves")
State.BehaviorRecorder=nil
check(not State.IsCombatOrSpectating(),
    "startup before recorder initialization uses the existing fallback")
local C={
    State=State,
    Clock=function() return now end,
    InLiveRound=function() return playing or spectating end,
    Http={
        JSONEncode=function(_,data)
            local config=data.Config
            return tostring(config.Aim)..":"..tostring(config.Triggerbot)..":"..config.MenuTheme
        end,
    },
    ReadFile=function() return nil end,
    IsFile=function() return false end,
    WriteFile=function(path,body) writes[#writes+1]={Path=path,Body=body} end,
    MakeFolder=function() end,
    IsFolder=function() return true end,
}
installSettings(C)
check(State.SaveSettings() and #writes==0 and State.Settings.Pending,
    "initial automatic save queues instead of blocking active combat")
State.Config.Aim=false
State.Config.Triggerbot=true
check(State.SaveSettings() and #writes==0,
    "several changes in a match coalesce without disk I/O")
playing=false
spectating=true
now+=.5
State.SaveSettings()
check(#writes==0,"spectating after death still buffers changed settings")
spectating=false
State.SaveSettings()
check(#writes==0,"short intermission still debounces pending writes")
now+=.5
check(State.SaveSettings() and #writes==1 and writes[1].Body=="false:true:Midnight",
    "intermission flushes the newest settings exactly once")
check(not State.Settings.Pending and State.Settings.LastWriteMs>=0
    and State.Performance.SettingsPeakWriteMs>=0,
    "save telemetry records disk cost and clears queued flag")
State.SaveSettings()
check(#writes==1,"unchanged settings do not rewrite files")
now+=1
State.Config.MenuTheme="Light"
State.SaveSettings()
check(#writes==1 and State.Settings.Pending,
    "automatic writes are spaced apart even if a toggle changes")
now+=6
State.SaveSettings()
check(#writes==1,"a second automatic write waits for its minimum spacing")
now+=2
check(State.SaveSettings() and #writes==2 and writes[2].Body=="false:true:Light",
    "latest changed settings are eventually persisted between rounds")
playing=true
State.Config.Aim=true
State.SaveSettings()
check(#writes==2,"returning to combat defers the pending save")
check(State.SaveSettings(true) and #writes==3 and not State.Settings.Pending,
    "explicit save-now overrides the combat guard and saves immediately")
print(passed.." settings spike guard assertions passed")
