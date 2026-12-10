-- M-mode future origin must use its original forecast torso pose, not a later pose.
local mt={}
local function vec(x) return setmetatable({X=x,Kind="Vector3"},mt) end
mt.__sub=function(a,b) return vec(a.X-b.X) end
mt.__index=function(a,key)
    if key=="Magnitude" then return math.abs(a.X) end
end
local Vector3={zero=vec(0)}
local function typeof(x) return getmetatable(x)==mt and "Vector3" or type(x) end
-- INSERT_KNIFE_FORECAST_SHIFT
local passed=0
local function check(ok,description)
    assert(ok,description)
    passed+=1
    print("PASS: "..description)
end
check(knifeForecastShift({},vec(15))==Vector3.zero,
    "real-time candidate requires no forecast displacement")
local candidate={PredictedTorso=vec(20),ForecastBaseTorso=vec(10)}
check(knifeForecastShift(candidate,vec(10)).X==10,
    "future origin uses the torso pose saved when its candidate was created")
check(knifeForecastShift(candidate,vec(11)).X==10,
    "minor target movement during scanning does not add or subtract lead twice")
check(knifeForecastShift(candidate,vec(12))==nil,
    "stale future origin is rejected rather than shifted from a new torso pose")
candidate.ForecastBaseTorso=nil
check(knifeForecastShift(candidate,vec(10))==nil,
    "future candidate without an origin snapshot cannot be treated as reliable")
print(("Knife forecast pose passed: %d"):format(passed))
