-- Exact-source knife charge and cancellation policy, without live remotes.
local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
local State={
    Config={KnifeTargetSideShot=true,KnifeAim=true},
    IsPlayerExcluded=function(p) return p.Excluded==true end,
    IsCombatTarget=function(_,p) return p.Opponent==true end,
}
local handle={Position={}}
local record={Item={}}
local calls=0
local function chooseTarget()
    calls+=1
    return {Player={Name="OldTarget"}}
end
local function alive(p) return p and p.Alive end
local function evaluate(strict,preferred)
    -- INSERT_CHARGE_PRESELECTION
    return deferred,chosen
end
local target={Alive=true,Opponent=true,Excluded=false}
local deferred,chosen=evaluate(true,target)
check(deferred and not chosen and calls==0,
    "M-mode locked charge defers its first expensive aim solve until actual knife release")
State.Config.KnifeTargetSideShot=false
deferred,chosen=evaluate(true,target)
check(not deferred and chosen~=nil and calls==1,
    "ordinary locked knife charge retains its existing early clear-target check")
State.Config.KnifeTargetSideShot=true
target.Excluded=true
deferred,chosen=evaluate(true,target)
check(not deferred and calls==2,
    "excluded targets cannot use the deferred charge exception")
target.Excluded=false
deferred,chosen=evaluate(false,target)
check(not deferred and not chosen and calls==2,
    "manual knife input never starts an extra target scan")

-- INSERT_THROW_RETRY_POLICY
check(knifeThrowRetrySeconds("Throw cancelled: locked target moved during release")==.18,
    "a moving target can be reevaluated after bounded short backoff")
check(knifeThrowRetrySeconds("Throw cancelled: final predicted ray no longer intersects target body")==.18,
    "a changed predicted body ray receives a prompt fresh retry instead of a long idle pause")
check(knifeThrowRetrySeconds("Throw cancelled: no safe target from real knife handle")==.18,
    "a temporarily blocked assisted target is eligible for a prompt fresh retry")
check(knifeThrowRetrySeconds("Throw cancelled: target excluded")==.55
    and knifeThrowRetrySeconds("Throw cancelled: role / mode changed")==.55
    and knifeThrowRetrySeconds("Throw failed: local error")==.55,
    "eligibility changes and unexpected errors retain the conservative retry backoff")
check(knifeThrowRetrySeconds(nil)==.55,
    "missing cancellation reason never bypasses the conservative retry policy")
local os={clock=function() return 10 end}
local function stopTracks() end
local lastFeedback
local function knifeFeedback(message) lastFeedback=message end
local function cancelFixture(reason, strict, staleToken, sent)
    local record={ThrowToken=1,Charging=true,LastThrow=10}
    local token=staleToken and 0 or 1
    local magicScan={Status="Selected"}
    -- INSERT_REAL_CANCEL
    cancel(reason)
    return record,magicScan
end
local movingRecord,movingScan=cancelFixture(
    "Throw cancelled: locked target moved during release",true,false,false)
check(not movingRecord.Charging and math.abs(movingRecord.ThrowRetryAt-10.18)<.001
    and movingScan.DispatchStatus=="Cancelled before dispatch"
    and State.LastKnifeThrowCancel.RetrySeconds==.18,
    "real throw cancellation releases charge and schedules bounded motion retry")
local blockedRecord=cancelFixture("Throw cancelled: target excluded",true,false,false)
check(math.abs(blockedRecord.ThrowRetryAt-10.55)<.001,
    "real cancellation keeps longer backoff for newly excluded targets")
local manualRecord=cancelFixture("Throw cancelled: target no longer clear",false,false,false)
check(not manualRecord.ThrowRetryAt,
    "ordinary manual knife cancellation does not inherit an automatic retry gate")
local staleRecord=cancelFixture("Throw cancelled: locked target moved during release",true,true,false)
check(staleRecord.Charging and not staleRecord.ThrowRetryAt,
    "expired throw generation cannot change a replacement charge")
local sentRecord=cancelFixture("Throw request sent; local effects failed",true,false,true)
check(sentRecord.LastThrow==10 and not sentRecord.ThrowRetryAt,
    "post-dispatch local effects failure cannot reset native throw cooldown")
print(("Knife throw recovery passed: %d"):format(passed))
