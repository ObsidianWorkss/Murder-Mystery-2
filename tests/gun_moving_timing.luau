-- Verify conservative manual gun timing uses target motion without relaxing
-- body, map, bystander, and identity checks elsewhere in the firing path.
local State={Config={ConservativeGun=true}}
local vectorMeta={}
local function vec(x,y,z)
    return setmetatable({Kind="Vector3",X=x or 0,Y=y or 0,Z=z or 0},vectorMeta)
end
vectorMeta.__index=function(self,key)
    if key=="Magnitude" then
        return math.sqrt(self.X*self.X+self.Y*self.Y+self.Z*self.Z)
    end
end
vectorMeta.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vectorMeta.__div=function(a,b) return vec(a.X/b,a.Y/b,a.Z/b) end
local function typeof(x)
    return type(x)=="table" and x.Kind or type(x)
end
local hits=0
local function sampleRayHitsBody(origin,point)
    local x=point.X
    local good=x>=-2 and x<=2
    if good then hits+=1 end
    return good
end

-- INSERT_GUN_MOVING_TIMING

local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end

local stationary={AssemblyLinearVelocity=vec(0,0,0)}
local runner={AssemblyLinearVelocity=vec(16,0,0)}
local sprinter={AssemblyLinearVelocity=vec(-38,0,0)}
local jumper={AssemblyLinearVelocity=vec(0,38,0)}
local untrusted={AssemblyLinearVelocity=vec(600,0,0)}
check(State.GunRequiredTimingPasses(stationary,false)==5,
    "stationary targets retain all five manual timing checks")
check(State.GunRequiredTimingPasses(runner,false)==3,
    "running opponents use three timing checks")
check(State.GunRequiredTimingPasses(sprinter,false)==3,
    "reversing or sprinting opponents use the same movement-aware threshold")
check(State.GunRequiredTimingPasses(jumper,false)==3,
    "airborne targets are treated as moving")
check(State.GunRequiredTimingPasses(untrusted,false)==5,
    "implausible observed motion does not relax timing checks")
check(State.GunRequiredTimingPasses(nil,false)==5,
    "missing target roots remain conservative")
check(State.GunRequiredTimingPasses(stationary,true)==3,
    "trigger mode keeps its existing three-check threshold")
check(State.GunRequiredTimingPasses({AssemblyLinearVelocity=vec(0,0,0)},false)==5,
    "a stopped opponent returns to normal timing requirements")

local shifts={vec(-4),vec(-1),vec(0),vec(1),vec(4)}
local stationaryCoverage,stationaryPassed=gunTimingCoverage(vec(0),vec(0),shifts,nil,
    State.GunRequiredTimingPasses(stationary,false))
check(stationaryCoverage==0 and stationaryPassed<5,
    "an uncertain stationary shot is still withheld")
local movingCoverage,movingPassed=gunTimingCoverage(vec(0),vec(0),shifts,nil,
    State.GunRequiredTimingPasses(runner,false))
check(movingPassed==3 and movingCoverage>=.6,
    "a nominally verified moving shot with three supported timing rays can proceed")
local edgeShifts={vec(-1),vec(-4),vec(0),vec(4),vec(1)}
local edgeCoverage,edgePassed=gunTimingCoverage(vec(0),vec(0),edgeShifts,nil,
    State.GunRequiredTimingPasses(runner,false))
check(edgeCoverage==0 and edgePassed==3,
    "two distant timing edges cannot substitute for a missing central body ray")
check(gunTimingCoverage(vec(0),vec(0),shifts,nil,
    State.GunRequiredTimingPasses(untrusted,false))==0,
    "untrusted target velocity cannot bypass the stationary timing gate")

print(("Gun moving timing checks passed: %d"):format(passed))
