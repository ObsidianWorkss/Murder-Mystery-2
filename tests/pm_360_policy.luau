-- Mode-scoped 360-degree acquisition policy. Normal F7/knife controls unchanged.
local State={Config={TargetSideShot=false,KnifeTargetSideShot=false,
    KnifeAllDirections=false,SheriffPScreenOnly=true}}

-- INSERT_PM_SCREEN_POLICY

local passed=0
local function check(ok,why)
    assert(ok,why)
    passed+=1
    print("PASS: "..why)
end
check(State.PModeScreenOnly(true)==true,
    "normal gun trigger retains its on-screen restriction when P is off")
check(State.PModeScreenOnly(false)==false,
    "normal manual gun shot stays manual when P is off")
State.Config.TargetSideShot=true
check(State.PModeScreenOnly(true)==false,
    "P-mode trigger can select an opponent outside the camera frame")
check(State.PModeScreenOnly(false)==false,
    "manual P-mode can select an opponent behind the camera")
check(State.Config.SheriffPScreenOnly==true and State.PModeScreenOnly(true)==false,
    "outdated saved Sheriff P screen-only preference cannot defeat P's 360-degree behavior")
State.Config.TargetSideShot=false
check(State.PModeScreenOnly(true)==true,
    "turning P off immediately restores the normal trigger viewport rule")
check(State.MModeScreenOnly(false)==true,
    "normal manual knife throw still uses its configured visible-screen policy")
State.Config.KnifeTargetSideShot=true
check(State.MModeScreenOnly(false)==false,
    "M-mode allows off-screen knife prediction even when normal all-direction aim is off")
check(State.MModeScreenOnly(true)==false,
    "strict locked M-mode remains independent of camera direction")
State.Config.KnifeTargetSideShot=false
check(State.MModeScreenOnly(false)==true,
    "turning M off restores normal knife direction rules")
State.Config.KnifeAllDirections=true
check(State.MModeScreenOnly(false)==false,
    "normal knife all-directions option continues to work independently")
print(("P/M direction-policy tests passed: %d"):format(passed))
