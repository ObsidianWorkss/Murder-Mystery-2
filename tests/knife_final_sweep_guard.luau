-- Assisted torso and limb throws must prove the last blade-width route.
local State={Config={KnifeFullBodyRaycast=true},Stats={SkippedKnifeThrows=0}}
local function reliableGunPart(name) return name=="UpperTorso" or name=="Head" end
-- INSERT_KNIFE_FINAL_SWEEP_POLICY
local solution={Character={},AimPart="UpperTorso"}
local usingAlternate=false
local blocked=true
local probes=0
local lastCancel
local originFrame={Position={}}
local targetFrame={Position={}}
local function knifeProjectilePathClear()
    probes+=1
    return not blocked,blocked and "simulated near-cover blade collision" or nil
end
local function cancel(message) lastCancel=message end
local strict=true
local function throwByHand(reason)
    if not strict then return true end
    State.Stats.SkippedKnifeThrows+=1; cancel("Throw cancelled: "..reason); return false
end
local function lastSweep()
    -- INSERT_KNIFE_FINAL_SWEEP_GUARD
    return true
end
local passed=0
local function check(ok,description)
    assert(ok,description)
    passed+=1
    print("PASS: "..description)
end
check(lastSweep()==nil and probes==1 and State.Stats.SkippedKnifeThrows==1
    and lastCancel:find("blade clearance",1,true),
    "blocked blade-width sweep rejects a torso shot despite a clear center ray")
blocked=false
check(lastSweep()==true and probes==2,
    "clear torso swept path is retained")
State.Config.KnifeFullBodyRaycast=false
blocked=true
check(lastSweep()==true and probes==2,
    "disabled full-body refinement preserves original normal torso policy")
solution.AimPart="LeftUpperArm"
check(lastSweep()==nil and probes==3,
    "narrow limb shots still require a swept blade check when full-body is off")
usingAlternate=true
check(lastSweep()==true and probes==3,
    "alternate origin keeps its separate later swept-trajectory check")
usingAlternate,strict=false,false
check(lastSweep()==true and State.Stats.SkippedKnifeThrows==2,
    "a throw made by hand is not cancelled by a tight blade route")
print(("Knife final sweep policy passed: %d"):format(passed))
