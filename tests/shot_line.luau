local Vector3={} ; local V={}
local function new(x,y,z) return setmetatable({X=x,Y=y,Z=z},V) end
V.__add=function(a,b) return new(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
V.__sub=function(a,b) return new(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
V.__unm=function(a) return new(-a.X,-a.Y,-a.Z) end
V.__mul=function(a,b) if type(b)=="number" then return new(a.X*b,a.Y*b,a.Z*b) end return new(a*b.X,a*b.Y,a*b.Z) end
V.__div=function(a,b) return new(a.X/b,a.Y/b,a.Z/b) end
V.__index=function(a,k) if k=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) elseif k=="Unit" then return a/a.Magnitude elseif k=="Dot" then return function(p,q) return p.X*q.X+p.Y*q.Y+p.Z*q.Z end end end
Vector3.new=new
local function frame(pos,yaw)
    local c,s=math.cos(yaw),math.sin(yaw); local r,u,l=new(c,0,-s),new(0,1,0),new(-s,0,-c)
    local f={Position=pos,RightVector=r,UpVector=u,LookVector=l}
    function f:VectorToObjectSpace(v) return new(v:Dot(r),v.Y,-v:Dot(l)) end
    function f:PointToObjectSpace(p) return self:VectorToObjectSpace(p-pos) end
    return f
end
local State={}
-- INSERT_SHOT_LINE
local count=0
local function check(ok,description) assert(ok,description); count+=1; print("PASS: "..description) end
local G=196.2
local function body(position)
    local function box(offset,half,core) return {Core=core,Half=half,Frame=frame(position+offset,0)} end
    return {box(new(0,.2,0),new(1,.8,.5),true),box(new(0,-.8,0),new(1,.2,.5),true),box(new(0,1.6,0),new(.6,.6,.6),true),
        box(new(-.5,-2,0),new(.5,1,.5),false),box(new(.5,-2,0),new(.5,1,.5),false)}
end
local function hits(plan,position)
    local boxes,place=body(position),{{Shift=new(0,0,0),Weight=1}}
    State.PrepareShotBoxes(boxes,place)
    return State.ShotLineCoverage(plan.Origin,plan.Finish,boxes,place)>0
end
local here,lead=new(0,3,0),.2
local function runner(t) return new(16*t,3,0) end
local toward=new(0,0,1)
local places=State.ShotHypotheses(runner,here,lead,1,G,true,16)
local plan=State.PlanShotLine(body(here),places,{Toward=toward,MaxStuds=10})
check(plan and hits(plan,runner(lead)),"a runner is hit where the delay takes them")
check(hits(plan,runner(.1)) and hits(plan,runner(.3)),"arriving early or late is still a hit")
check(hits(plan,here) and hits(plan,new(-1.6,3,0)),"stopping or turning straight back is still a hit")
check(plan.Timed==5,"every arrival time along the path is on the line")
check((plan.Origin-plan.Point).Magnitude<=10.01,"the start point respects the offset limit")
local side={Origin=runner(lead)-toward*10,Finish=runner(lead)+toward*3}
check(not hits(side,here) and not hits(side,new(-1.6,3,0)),"the old sideways line missed both of those")
-- Replay a target's last five seconds and check where they are expected next.
local function watch(step)
    local list,position,velocity,seconds={},new(0,3,0),new(0,0,0),0
    for index=0,150 do
        seconds=index/30
        velocity=step(seconds,velocity,position)
        position=position+velocity*(1/30)
        if position.Y<3 then position=new(position.X,3,position.Z) end
        list[#list+1]={At=seconds,Position=position,Velocity=velocity,Grounded=position.Y<=3.001 and velocity.Y<=0}
    end
    return list
end
local function futures(trail,now,velocity,grounded)
    local list=State.ShotHypotheses(function(t) return here+velocity*t end,here,lead,1,G,true,16)
    local known=#list
    local ready=State.ShotFutures(list,trail,now,lead,1,G,velocity,grounded)
    return ready,list,known
end
local short={} for index=1,10 do short[index]={At=index/30,Position=here,Velocity=new(0,0,0),Grounded=true} end
check(futures(short,.4,new(0,0,0),true)==false,"too little history changes nothing")
local ready,list,known=futures(watch(function() return new(0,0,0) end),5.02,new(0,0,0),true)
local far=0; for index=known+1,#list do if list[index].Shift.Magnitude>1 then far+=1 end end
check(ready and far<=4,"someone who stands still is expected to stay")
local function jumping(seconds,velocity,position)
    if position.Y<=3.001 and velocity.Y<=0 then return new(0,50,0) end
    return new(0,velocity.Y-G/30,0)
end
ready,list,known=futures(watch(jumping),5.02,new(0,0,0),true)
local up=0; for index=known+1,#list do if list[index].Shift.Y>2 then up+=1 end end
check(ready and up>(#list-known)*.6,"a habitual jumper is expected in the air")
-- Turns every .4 seconds: just after a turn they are committed, just before the next one they are not.
local function turning(seconds) return new(math.floor(seconds/.4+1e-6)%2==0 and 16 or -16,0,0) end
local function reversals(now)
    local trail={} for _,entry in ipairs(watch(turning)) do if entry.At<=now then trail[#trail+1]=entry end end
    local velocity=trail[#trail].Velocity
    local _,places,first=futures(trail,now,velocity,true)
    local count=0
    for index=first+1,#places do if places[index].Shift:Dot(velocity.Unit)<16*lead*.7 then count+=1 end end
    return count/(#places-first)
end
local fresh,due=reversals(4.45),reversals(4.75)
check(fresh<.25 and due>.75,("right after a turn a target is committed (%.2f), before the next one not (%.2f)"):format(fresh,due))
local rec={}
State.Config={SureShot=true}
check(State.HoldForSureShot(rec,.96)==false and rec.HoldSince==nil,"a sure shot is not delayed")
check(State.HoldForSureShot(rec,.7)==true,"an unsure shot waits")
rec.HoldSince=os.clock()-.6
check(State.HoldForSureShot(rec,.7)==false and rec.HoldSince==nil,"the wait ends after half a second")
rec={}
check(State.HoldForSureShot(rec,.96,.1)==true,"over a short delay a bullet waits for an almost certain line")
check(State.HoldForSureShot({},.99,.1)==false,"an almost certain bullet leaves at once")
check(State.HoldForSureShot({},.96,.17)==false,"over a long delay a good line is enough")
rec.HoldSince=os.clock()-.8
check(State.HoldForSureShot(rec,.7,.2)==true,"a bullet waits longer than half a second")
rec.HoldSince=os.clock()-1.1
check(State.HoldForSureShot(rec,.7,.2)==false and rec.HoldSince==nil,"and fires after a second")
rec.HoldSince=os.clock()-2
check(State.HoldForSureShot(rec,.7,.2)==true and os.clock()-rec.HoldSince<.1,"an old wait does not count for a new shot")
State.Config.SureShot=false
check(State.HoldForSureShot({},.1)==false,"turning the option off never delays a shot")
local inside={{Shift=new(0,0,0),Weight=1}}; local boxes=body(here); State.PrepareShotBoxes(boxes,inside)
check(State.ShotLineCoverage(new(0,3.2,0),new(0,3.2,.2),boxes,inside)==0,"a line that starts inside the body is not a hit")
local refused=State.PlanShotLine(body(here),places,{Toward=toward,MaxStuds=10,Clear=function() return false end})
check(refused==nil,"no shot is planned when every line is blocked")
local tested=0
local second=State.PlanShotLine(body(here),places,{Toward=toward,MaxStuds=10,Clear=function() tested+=1; return tested==3 end})
check(second~=nil and tested==3,"a blocked line falls through to the next best one")
print(("Shot line tests passed: %d"):format(count))
-- A thrown blade is checked in steps, one per frame, while they keep running.
local function thrown(line,phase)
    local direction,step=(line.Finish-line.Origin).Unit,96/60
    for index=0,20 do
        local from=line.Origin+direction*(step*index)
        if hits({Origin=from,Finish=from+direction*step},runner(lead-4/96+phase+(index+.5)/60)) then return true end
    end
    return false
end
local function throwAt(drift)
    local line=State.PlanShotLine(body(here),places,{Toward=toward,MaxStuds=12,Gap=2.5,Drift=drift,DriftAt=4})
    local hit=0
    for index=-20,20 do if thrown(line,index/1000) then hit+=1 end end
    return line,hit
end
local chase,hit=throwAt(new(16/96,0,0))
check(hit==41,("a thrown knife hits a runner whenever it arrives (%d of 41)"):format(hit))
check((chase.Finish-chase.Origin).Unit.X>0,"it flies the way they run, so they cannot step over it")
local missed=0
for index=-20,20 do if not thrown({Origin=new(8+index/20,3.2,0),Finish=new(0,3.2,0)},0) then missed+=1 end end
check(missed>0,("a throw from the front can be stepped over (%d of 41)"):format(missed))
