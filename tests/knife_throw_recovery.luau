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
local unavailable=false
local function chooseTarget()
    calls+=1
    if not unavailable then return {Player={Name="OldTarget"}} end
end
local function alive(p) return p and p.Alive end
local function evaluate(strict,preferred)
    -- INSERT_CHARGE_PRESELECTION
    return deferred,chosen
end
local target={Alive=true,Opponent=true,Excluded=false}
local deferred,chosen=evaluate(true,target)
check(deferred and chosen~=nil and calls==1,
    "M-mode selected-player charge restores initial target sampling from the previous release")
State.Config.KnifeTargetSideShot=false
deferred,chosen=evaluate(true,target)
check(not deferred and chosen~=nil and calls==2,
    "ordinary locked knife charge retains its existing early clear-target check")
State.Config.KnifeTargetSideShot=true
target.Excluded=true
deferred,chosen=evaluate(true,target)
check(not deferred and calls==3,
    "excluded targets cannot use the deferred charge exception")
target.Excluded=false
deferred,chosen=evaluate(false,target)
check(not deferred and not chosen and calls==3,
    "manual knife input never starts an extra target scan")
unavailable=true
deferred,chosen=evaluate(true,target)
check(deferred and not chosen and calls==4,
    "deferred M charge already existed before the failed retry experiment; initial sampling was not a required success gate")
unavailable=false

-- INSERT_THROW_RETRY_POLICY
check(knifeThrowRetrySeconds("Throw cancelled: locked target moved during release")==.55,
    "a failed moving target attempt restores the conservative retry interval")
check(knifeThrowRetrySeconds("Throw cancelled: final predicted ray no longer intersects target body")==.55,
    "uncertain body evidence does not start another charge immediately")
check(knifeThrowRetrySeconds("Throw cancelled: no safe target from real knife handle")==.55,
    "persistent cover does not cause rapid repeated charge animation")
check(knifeThrowRetrySeconds("Throw cancelled: target excluded")==.55
    and knifeThrowRetrySeconds("Throw cancelled: role / mode changed")==.55
    and knifeThrowRetrySeconds("Throw failed: local error")==.55,
    "eligibility changes and unexpected errors retain the conservative retry backoff")
check(knifeThrowRetrySeconds(nil)==.55,
    "missing cancellation reason never bypasses the conservative retry policy")
local currentClock=10
local os={clock=function() return currentClock end}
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
check(not movingRecord.Charging and math.abs(movingRecord.ThrowRetryAt-10.55)<.001
    and movingScan.DispatchStatus=="Cancelled before dispatch"
    and State.LastKnifeThrowCancel.RetrySeconds==.55,
    "actual cancellation releases charge and restores the original 550ms backoff")
local function canRetry(record,strict)
    -- INSERT_REAL_RETRY_GUARD
    return true
end
currentClock=10.18
check(not canRetry(movingRecord,true),
    "180ms after rejection is too soon to start another target-locked knife charge")
check(canRetry(movingRecord,false),
    "manual knife input is not blocked by an automatic retry at the earlier 180ms mark")
currentClock=10.54
check(not canRetry(movingRecord,true),
    "the original guard prevents repeated charges just before 550ms")
currentClock=10.55
check(canRetry(movingRecord,true),
    "normal retry resumes at the original 550ms boundary")
check(canRetry(movingRecord,false),
    "ordinary manual knife input does not inherit the target-locked cooldown gate")
currentClock=10
local blockedRecord=cancelFixture("Throw cancelled: target excluded",true,false,false)
check(math.abs(blockedRecord.ThrowRetryAt-10.55)<.001,
    "real cancellation keeps longer backoff for newly excluded targets")
local manualRecord=cancelFixture("Throw cancelled: target no longer clear",false,false,false)
check(not manualRecord.ThrowRetryAt,
    "ordinary manual knife cancellation does not inherit an automatic retry gate")
local staleRecord=cancelFixture("Throw cancelled: locked target moved during release",true,true,false)
check(staleRecord.Charging and not staleRecord.ThrowRetryAt,
    "expired throw generation cannot change a replacement charge")
local sentRecord,sentScan=cancelFixture("Throw request sent; local effects failed",true,false,true)
check(sentRecord.LastThrow==10 and not sentRecord.ThrowRetryAt,
    "post-dispatch local effects failure cannot reset native throw cooldown")
check(sentScan.DispatchStatus=="Request sent; local effects failed",
    "post-dispatch local animation or sound failure is not misreported as a cancelled shot")
check(State.LastKnifeThrowCancel.Reason~="Throw request sent; local effects failed",
    "a request that already left the client is not counted as a cancelled throw")
print(("Knife throw recovery passed: %d"):format(passed))
