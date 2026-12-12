local passed=0
local function check(label,condition)
    assert(condition,label)
    passed+=1
    print("PASS: "..label)
end
local State={Performance={}}
-- INSERT_SLOW_FRAME_BACKPRESSURE
check("normal frames run background work",not State.ShouldDeferSlowFrameWork(1/60,10))
check("first major stall defers nonessential callbacks",
    State.ShouldDeferSlowFrameWork(.25,11)
        and State.Performance.SlowFrameWorkDeadline==11.75)
check("rapid repeated slow frames remain throttled",
    State.ShouldDeferSlowFrameWork(.08,11.3))
check("persistent slow FPS still permits periodic state synchronization",
    not State.ShouldDeferSlowFrameWork(.08,11.8))
check("sustained pressure limits updates to once per recovery interval",
    State.ShouldDeferSlowFrameWork(.08,12.0)
        and not State.ShouldDeferSlowFrameWork(.08,12.56))
check("recovered framerate restores normal background cadence",
    not State.ShouldDeferSlowFrameWork(1/60,12.6)
        and State.Performance.SlowFrameWorkDeadline==nil)
check("a new stall receives a fresh backpressure window",
    State.ShouldDeferSlowFrameWork(.12,13)
        and State.Performance.SlowFrameWorkDeadline==13.75)
print(("%d slow-frame backpressure assertions passed"):format(passed))
