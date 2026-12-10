-- Production final hybrid cover-margin policy; no gun remotes.
local State={Config={ConservativeGun=false,HybridGunRaycast=true}}
-- INSERT_GUN_FINAL_CORRIDOR_POLICY

local passed=0
local function check(ok,description)
    assert(ok,description)
    passed+=1
    print("PASS: "..description)
end
check(State.GunFinalCoverRequired(false,nil),
    "hybrid gun requires final cover-margin validation with Conservative Gun OFF")
check(not State.GunFinalCoverRequired(true,nil),
    "unassisted manual cursor shots preserve their original cover policy")
check(not State.GunFinalCoverRequired(false,{}),
    "experimental P alternate origins keep separate origin checks")
State.Config.HybridGunRaycast=false
check(not State.GunFinalCoverRequired(false,nil),
    "ordinary gun with hybrid and conservative both OFF keeps normal path")
State.Config.ConservativeGun=true
check(State.GunFinalCoverRequired(false,nil),
    "conservative gun retains its full margin check with hybrid OFF")
print(("Gun final cover policy passed: %d"):format(passed))
