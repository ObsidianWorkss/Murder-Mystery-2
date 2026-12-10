-- Source-extracted production knife intercept, including resized-body edge
-- recovery and earliest valid time-of-flight. No Roblox remote calls.
local mt={}
local function v(x,y,z)
    return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,Kind="Vector3"},mt)
end
mt.__add=function(a,b) return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
mt.__sub=function(a,b) return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
mt.__div=function(a,b) return v(a.X/b,a.Y/b,a.Z/b) end
mt.__mul=function(a,b)
    if type(a)=="number" then a,b=b,a end
    if type(b)=="number" then return v(a.X*b,a.Y*b,a.Z*b) end
    return v(a.X*b.X,a.Y*b.Y,a.Z*b.Z)
end
mt.__index=function(a,k)
    if k=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
    if k=="Dot" then return function(_,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end end
end
local function typeof(x) return getmetatable(x)==mt and "Vector3" or type(x) end
local State={}
-- INSERT_PRODUCTION_KNIFE_SAMPLE_INTERCEPT
local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
local origin=v()
local center=function() return v(20.5,0,0) end
check(solveIntercept(center,origin,20,0,1)==nil,
    "wide torso center exceeds the configured maximum flight time")
local inwardOffset=v(-.77,0,0)
local point,lead=State.KnifeSampleIntercept(center,inwardOffset,origin,20,0,nil,1)
check(point and math.abs(point.X-19.73)<.001 and math.abs(lead-.9865)<.001,
    "actual inward hitbox sample remains reachable when the center is not")
check(math.abs(point.Magnitude-20*lead)<.002,
    "size-aware rescued body point solves the actual knife flight distance")
check(State.KnifeSampleIntercept(center,v(.77,0,0),origin,20,0,nil,1)==nil,
    "outward body edge is not invented as a reachable intercept")
local stationary=function() return v(8,0,0) end
local directLead=solveIntercept(stationary,origin,20,.05,1)
local direct,actualLead=State.KnifeSampleIntercept(stationary,v(),origin,20,.05,directLead,1)
check(direct and math.abs(direct.X-8)<.001 and math.abs(actualLead-.45)<.001,
    "ordinary center intercept preserves network delay and fast refinement")
local corrected=function(t)
    return (t>=.33 and t<.55) and v(8,0,0) or v(18,0,0)
end
local firstPoint,firstLead=refineKnifeIntercept(corrected,v(),origin,20,0,.9,2)
check(firstPoint and firstLead<.55 and math.abs(firstLead-.4)<.002,
    "earlier valid intercept wins over a later fixed-point crossing after a sharp turn")
local crossingTwice=function(t) return v(12-200*t,0,0) end
local centerCrossing=solveIntercept(crossingTwice,origin,40,0,1)
local earliestPoint,earliestLead=State.KnifeSampleIntercept(
    crossingTwice,v(-4,0,0),origin,40,0,centerCrossing,1)
check(earliestPoint and math.abs(earliestLead-1/30)<.0002,
    "short linear offset interception selects 33 ms crossing over 50 ms crossing")
local turningAcross=function(t) return v(20-20*t,20.2*t,0) end
check(solveIntercept(turningAcross,origin,20,0,1)==nil,
    "a laterally changing torso center stays just out of one-second projectile range")
local farOffset=v(0,-.5,0)
check((turningAcross(0)+farOffset-origin).Magnitude
    >(turningAcross(0)-origin).Magnitude,
    "inward-at-impact body sample may be farther than the center at acquisition")
local turningPoint,turningLead=State.KnifeSampleIntercept(
    turningAcross,farOffset,origin,20,0,nil,1)
check(turningPoint and turningLead<1
    and math.abs(turningPoint.Magnitude-20*turningLead)<.03,
    "a truly reachable later body point is recovered despite being farther initially")
local evals=0
local impossible=function()
    evals+=1
    return v(60,0,0)
end
check(State.KnifeSampleIntercept(impossible,v(),origin,20,0,.5,1)==nil
    and evals<100,
    "failed offset solve is not redundantly repeated after bounded fallback")
evals=0
check(State.KnifeSampleIntercept(impossible,v(),origin,20,0,.5,1,os.clock()-1)==nil
    and evals==0,
    "expired per-body deadline prevents a slow speculative sample scan")
check(State.KnifeSampleIntercept(nil,v(),origin,20,0,nil,1)==nil,
    "missing motion history fails closed without a fabricated trajectory")
print(("Knife hitbox sample intercept passed: %d"):format(passed))
