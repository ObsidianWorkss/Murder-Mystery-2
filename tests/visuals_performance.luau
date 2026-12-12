-- Test the production visual-refresh scheduler without creating Roblox instances.
local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
local time=10
local os={clock=function() return time end}
local counts={PlayerESP=0,ThreatWarning=0,GunESP=0}
local State={GetBackgroundInterval=function(n) return n end}
State.FeatureGuard={Run=function(name,callback) callback() end}
local function updateESP() counts.PlayerESP+=1 end
local function updateThreat() counts.ThreatWarning+=1 end
local function updateGunESP() counts.GunESP+=1 end
-- INSERT_VISUAL_REFRESH
State.RefreshVisuals()
check(counts.PlayerESP==1 and counts.GunESP==1 and counts.ThreatWarning==1,
    "initial full refresh still updates every visual")
for _=1,4 do
    time+=.1
    State.RefreshVisuals(true)
end
check(counts.PlayerESP==1 and counts.GunESP==1 and counts.ThreatWarning==5,
    "periodic updates avoid four repeated body/weapon scans")
time+=.11
State.RefreshVisuals(true)
check(counts.PlayerESP==2 and counts.GunESP==1 and counts.ThreatWarning==6,
    "periodic ESP and gun geometry are staggered instead of sharing one frame")
time+=.21
State.RefreshVisuals(true)
check(counts.PlayerESP==2 and counts.GunESP==2 and counts.ThreatWarning==7,
    "deferred gun geometry runs on the next heartbeat without losing updates")
State.RefreshVisuals()
check(counts.PlayerESP==3 and counts.GunESP==3,
    "explicit menu changes still refresh immediately")
print(passed.." visual performance assertions passed")
