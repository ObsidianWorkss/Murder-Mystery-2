-- Probe the current intercept solver with reproducible 3D trajectories.
local mt={}
local function v(x,y,z)
    return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},mt)
end
mt.__add=function(a,b) return v(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
mt.__sub=function(a,b) return v(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
mt.__div=function(a,b) return v(a.X/b,a.Y/b,a.Z/b) end
mt.__mul=function(a,b)
    if type(a)=="number" then return v(a*b.X,a*b.Y,a*b.Z) end
    return v(a.X*b,a.Y*b,a.Z*b)
end
mt.__index=function(a,key)
    if key=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
    if key=="Dot" then return function(_,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end end
end
local Vector3={new=v}
local passed=0
local function check(value,message)
    assert(value,message)
    passed+=1
    print("PASS: "..message)
end

-- INSERT_KNIFE_INTERCEPT_SOLVER

local narrow=function(t) return v(24*(t-.005),0,.05) end
local lead=solveIntercept(narrow,v(0,0,0),20,0,8)
check(lead and math.abs(lead-.003258452)<.0001,
    "earliest narrow moving-target intersection survives an eight-second horizon")
check(math.abs(narrow(lead).Magnitude-20*lead)<.001,
    "narrow analytic intercept satisfies the actual distance equation")

local stationary=function() return v(0,0,96) end
local delayed=solveIntercept(stationary,v(0,0,0),96,.1,8)
check(delayed and math.abs(delayed-1.1)<.00001,
    "stationary distance and network delay are distinct flight components")

local crossing=function(t) return v(16*t,0,24) end
local crossingLead=solveIntercept(crossing,v(0,0,0),96,.025,8)
check(crossingLead and crossingLead>.025,
    "sideways runner produces an intercept after the observation delay")
check(math.abs((crossing(crossingLead)-v(0,0,0)).Magnitude
    -96*(crossingLead-.025))<.001,
    "crossing runner's analytic trajectory closes at impact")

local extreme=function(t) return v(22+470*t,0,35) end
local extremeLead=solveIntercept(extreme,v(0,0,0),800,.03,2)
check(extremeLead and extremeLead>.03 and extremeLead<2,
    "fast 470-stud/s opponent retains a reachable analytic knife intercept")
check(math.abs(extreme(extremeLead).Magnitude-800*(extremeLead-.03))<.015,
    "extreme-speed knife lead closes the projectile distance equation")
local impossible=function(t) return v(22+900*t,0,0) end
check(solveIntercept(impossible,v(0,0,0),800,0,2)==nil,
    "moving-away target faster than the projectile is not falsely marked hittable")

local unreachable=function(t) return v(20+40*t,0,0) end
check(solveIntercept(unreachable,v(0,0,0),20,0,8)==nil,
    "an outbound target faster than the projectile is not falsely marked reachable")

local curved=function(t) return v(t*16,0,12+30*t*t) end
local curvedLead=solveIntercept(curved,v(0,0,0),96,.015,2)
check(curvedLead and curvedLead>.015
    and math.abs(curved(curvedLead).Magnitude-96*(curvedLead-.015))<.04,
    "nonlinear motion falls back to a verified bounded intercept")

print(("Knife intercept regression checks passed: %d"):format(passed))
