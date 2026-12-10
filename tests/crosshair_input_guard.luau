-- Production crosshair selector must refuse a missing viewport/input anchor.
-- Tests stop before any weapon or raycast effects.
-- INSERT_CROSSHAIR_INPUT_SELECTOR
local passed=0
local reads=0
local camera={ViewportSize={X=800,Y=600}}
function camera:ViewportPointToRay()
    reads+=1
    error("crosshair ray must not run without an input anchor")
end
local C={Camera=function() return camera end,AimAnchor=function() return nil end}
local result=selectCrosshairGunTarget(C)
assert(result==nil and reads==0,"missing cursor anchor must never try a shot ray")
passed+=1
print("PASS: missing input anchor fails closed before raycast")
C.Camera=function() return nil end
C.AimAnchor=function() error("anchor should not be consulted without camera") end
assert(selectCrosshairGunTarget(C)==nil and reads==0,
    "missing camera must fail closed before consulting the anchor")
passed+=1
print("PASS: missing camera fails closed")
C.Camera=function() return {ViewportSize={X=0,Y=600}} end
assert(selectCrosshairGunTarget(C)==nil and reads==0,
    "zero-width viewport must fail closed before consulting the anchor")
passed+=1
print("PASS: invalid viewport fails closed")
print(("Crosshair input guard passed: %d"):format(passed))
