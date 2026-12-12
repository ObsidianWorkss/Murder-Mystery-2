-- Exact production policy functions; no weapon remote requests or fake hits.
local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
local State={Config={TargetSideShot=false,SmartNormalShot=true}}
-- INSERT_P_OFFSCREEN_POLICY
check(State.PModeScreenOnly(true) and State.PModeNeedsGunAimAnchor(),
    "ordinary triggerbot retains viewport and cursor requirements")
check(not State.PModeScreenOnly(false) and State.PModeNeedsGunAimAnchor(),
    "ordinary manual gun shots still require a valid input anchor")
State.Config.TargetSideShot=true
check(not State.PModeScreenOnly(true) and not State.PModeNeedsGunAimAnchor(),
    "P trigger accepts offscreen opponents without requiring a viewport mouse pixel")
check(not State.PModeScreenOnly(false) and not State.PModeNeedsGunAimAnchor(),
    "P manual shots allow a target directly behind the camera")
State.Config.TargetSideShot=false
check(State.ShouldUseSmartNormalGun(false,false),
    "manual F7 gun click retains Smart Normal targeting")
check(not State.ShouldUseSmartNormalGun(true,false),
    "automatic triggerbot uses dedicated on-screen FOV solver rather than slow manual scan")
check(not State.ShouldUseSmartNormalGun(true,true),
    "crosshair or expanded-hitbox trigger also bypasses manual Smart Normal")
check(not State.ShouldUseSmartNormalGun(false,true),
    "a strict manually locked target never switches to another opponent")
State.Config.TargetSideShot=true
check(not State.ShouldUseSmartNormalGun(false,false),
    "P-mode retains independent 360-degree opponent selection")
check(not State.ShouldUseSmartNormalGun(true,false),
    "P trigger remains 360-degree rather than using the viewport-only normal solver")
State.Config.TargetSideShot=false
State.Config.SmartNormalShot=false
check(not State.ShouldUseSmartNormalGun(false,false),
    "disabling Smart Normal restores ordinary non-P manual gun behavior")
print(("%d P offscreen policy assertions passed"):format(passed))
