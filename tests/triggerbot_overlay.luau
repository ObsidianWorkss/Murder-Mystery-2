-- Source-extracted on-screen trigger FOV indicator policy, without any remotes.
local State={Running=true,Config={Triggerbot=true,ShowGunTriggerFOV=true,
    GunTriggerMode="Center FOV",TriggerbotFOV=75,TargetSideShot=false}}
State.GunAimAnchor=function() return {X=320,Y=200} end
local mobile={}
local gunCircle={Visible=false}
local workspace={CurrentCamera={}}
local UDim2={fromOffset=function(x,y) return {X=x,Y=y} end}
-- INSERT_TRIGGER_OVERLAY_POLICY
local checked=0
local function check(ok,description)
    assert(ok,description)
    checked+=1
    print("PASS: "..description)
end
check(mobile.UpdateGunTriggerOverlay()==true and gunCircle.Visible
    and gunCircle.Size.X==150 and gunCircle.Position.X==320,
    "normal Center FOV trigger shows the selected reticle radius")
State.Config.TargetSideShot=true
check(not mobile.UpdateGunTriggerOverlay() and not gunCircle.Visible,
    "P-mode hides the circle because its acquisition ignores the normal radius")
State.Config.TargetSideShot=false
State.Config.GunTriggerMode="Full screen"
check(not mobile.UpdateGunTriggerOverlay(),
    "full-screen gun trigger does not advertise a false radius")
State.Config.GunTriggerMode="Center FOV"
State.Config.TriggerbotFOV=0
check(not mobile.UpdateGunTriggerOverlay(),
    "a zero-radius trigger cannot display a misleading ring")
State.Config.TriggerbotFOV=75
State.Config.ShowGunTriggerFOV=false
check(not mobile.UpdateGunTriggerOverlay(),
    "visibility preference immediately hides the circle")
print(("Gun trigger overlay passed: %d"):format(checked))
