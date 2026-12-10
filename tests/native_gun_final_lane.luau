-- Native gun interception's post-refinement lane must check fresh blockers
-- and the same hybrid cover corridor as the custom gun controller.
local State={Config={HybridGunRaycast=true,ConservativeGun=false,SmartNormalShot=true}}
local snapshot={Revision=0,Block=false}
local stateBlocked=false
local coverBlocked=false
local sampled=0
local pathRead
State.CreateGunPathSnapshot=function()
    sampled+=1
    return {Revision=sampled,Block=stateBlocked}
end
State.GunPathClear=function(s)
    pathRead=s.Revision
    return not s.Block
end
State.ExcludedPlayerInShotPath=function() return false end
local function clearPath() return true end
local function gunCoverCorridorClear() return not coverBlocked end
local function tryHybridGunRaycast()
    -- Actor/equipment may have entered the firing lane during refinement.
    return true
end
local function typeof(v) return v==nil and "nil" or v.Kind or type(v) end
local solution={Position={Kind="Vector3"},Character={}}
local originFrame={Position={}}
local lastReason
local function noRedirect(reason)
    lastReason=reason
    return false
end
-- INSERT_GUN_FINAL_COVER_POLICY
local function validate()
    -- INSERT_NATIVE_LANE
    return true
end
local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
stateBlocked=true
check(validate()==false and sampled==1 and pathRead==1 and lastReason:find("path blocked",1,true),
    "newly arrived bystander/equipment blocks a native shot using fresh path data")
stateBlocked=false
coverBlocked=true
check(validate()==false and sampled==2 and lastReason:find("grazes map cover",1,true),
    "native hybrid checks the wider cover corridor even with Conservative Gun OFF")
coverBlocked=false
check(validate()==true and sampled==3 and pathRead==3,
    "valid clear native path remains available after fresh validation")
print(("Native hybrid final lane passed: %d"):format(passed))
