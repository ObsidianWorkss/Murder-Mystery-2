-- All gun arrival-time rays must hit the intended exact torso; child parts
-- admitted by Include cannot count toward conservative body confidence.
local mt={}
local function vec(x) return setmetatable({X=x or 0},mt) end
mt.__sub=function(a,b) return vec(a.X-b.X) end
mt.__mul=function(a,b)
    if type(a)=="number" then a,b=b,a end
    return vec(a.X*b)
end
mt.__div=function(a,b) return vec(a.X/b) end
mt.__index=function(a,k)
    if k=="Magnitude" then return math.abs(a.X) end
    if k=="Unit" then return vec(math.sign(a.X)) end
end
local part={Name="Torso"}
local child={Parent=part}
local hits=0
local current=child
local workspace={}
function workspace:Raycast()
    hits+=1
    return {Instance=current}
end
local State={Config={ConservativeGun=true}}
local Vector3={new=function(x,y,z) return {X=x,Y=y,Z=z} end}
-- INSERT_SAMPLE_RAY
-- INSERT_TIMING_COVERAGE
local passed=0
local function check(ok,msg)
    assert(ok,msg)
    passed+=1
    print("PASS: "..msg)
end
local shifts={vec(0),vec(0),vec(0),vec(0),vec(0)}
local params={FilterDescendantsInstances={part}}
local coverage,count=gunTimingCoverage(vec(0),vec(10),shifts,params,5,part)
check(coverage==0 and count==0,
    "an included child body part cannot fake five conservative gun body hits")
current=part
coverage,count=gunTimingCoverage(vec(0),vec(10),shifts,params,5,part)
check(coverage==1 and count==5,
    "the intended torso itself validates every arrival-time hypothesis")
current=child
coverage,count=gunTimingCoverage(vec(0),vec(10),shifts,params,3,part)
check(coverage==0 and count==0,
    "moving-target three-of-five timing gate also requires exact body identity")
check(hits>=3,"timing gate checked live collision evidence")
print(("Gun exact-part timing passed: %d"):format(passed))
