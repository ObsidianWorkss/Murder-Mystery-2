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
local inside={{Shift=new(0,0,0),Weight=1}}; local boxes=body(here); State.PrepareShotBoxes(boxes,inside)
check(State.ShotLineCoverage(new(0,3.2,0),new(0,3.2,.2),boxes,inside)==0,"a line that starts inside the body is not a hit")
local refused=State.PlanShotLine(body(here),places,{Toward=toward,MaxStuds=10,Clear=function() return false end})
check(refused==nil,"no shot is planned when every line is blocked")
local tested=0
local second=State.PlanShotLine(body(here),places,{Toward=toward,MaxStuds=10,Clear=function() tested+=1; return tested==3 end})
check(second~=nil and tested==3,"a blocked line falls through to the next best one")
-- The best lines all come from one side. With a wall there, the other sides must still be looked at.
local first=State.PlanShotLine(body(here),places,{Toward=toward,MaxStuds=10})
local blockedSide=(first.Finish-first.Origin).Unit
local whole=body(here); State.PrepareShotBoxes(whole,places)
for _,open in ipairs({.6,.2,-.2,-.6}) do
    local other=State.PlanShotLine(body(here),places,{Toward=toward,MaxStuds=10,Clear=function(line)
        return (line.Finish-line.Origin).Unit:Dot(blockedSide)<open end})
    check(other~=nil and hits(other,runner(lead)),("cover on the best side, open only past %.1f: another side is used"):format(open))
    check(other~=nil and other.Coverage>=State.ShotLineCoverage(other.Origin,other.Finish,whole,places)-.001,
        ("open only past %.1f: that side is scored in full"):format(open))
end
-- Seen in a live server: 14 lines tried, all from nearly the same side and all blocked, with other sides wide open.
local cases,found=0,0
for _,speed in ipairs({7,16,23}) do for _,shortLead in ipairs({.08,.176}) do
    local function fast(t) return new(speed*t,3,0) end
    local spots=State.ShotHypotheses(fast,here,shortLead,1,G,true,16)
    for turn=0,7 do
        local from=new(math.cos(turn*math.pi/4),0,math.sin(turn*math.pi/4))
        local best=State.PlanShotLine(body(here),spots,{Toward=from,MaxStuds=10})
        local side=(best.Finish-best.Origin).Unit
        cases+=1
        if State.PlanShotLine(body(here),spots,{Toward=from,MaxStuds=10,Clear=function(line)
            return (line.Finish-line.Origin).Unit:Dot(side)<.5 end}) then found+=1 end
    end
end end
check(found==cases,("runners with cover on the best side still get a line (%d of %d)"):format(found,cases))
local asked=0
State.PlanShotLine(body(here),places,{Toward=toward,MaxStuds=10,Clear=function() asked+=1; return false end})
check(asked>14 and asked<=40,("a target behind cover on every side costs a limited number of checks (%d)"):format(asked))
-- The server can judge a gun shot much later than expected. Somebody running straight must still be on the line.
for _,shortLead in ipairs({.08,.12,.176}) do
    local late=State.PlanShotLine(body(here),State.ShotHypotheses(runner,here,shortLead,1,G,true,16,{.14,.19}),{Toward=toward,MaxStuds=10})
    local kept=0
    for _,extra in ipairs({0,.05,.1,.14,.19}) do if hits(late,runner(shortLead+extra)) then kept+=1 end end
    check(kept==5,("aimed %.3f s ahead, a straight runner is hit up to .19 s later (%d of 5)"):format(shortLead,kept))
end
-- Somebody in a tight room, and somebody inside a solid block. As in the game, a ray never hits a part it starts in.
do
    local function crosses(from,to,low,high)
        local enter,leave,inside=0,1,true
        for _,axis in ipairs({"X","Y","Z"}) do
            local a,d=from[axis],to[axis]-from[axis]
            if a<low[axis] or a>high[axis] then inside=false end
            if math.abs(d)<1e-9 then if a<low[axis] or a>high[axis] then return false,inside end
            else
                local one,two=(low[axis]-a)/d,(high[axis]-a)/d
                enter,leave=math.max(enter,math.min(one,two)),math.min(leave,math.max(one,two))
            end
        end
        return enter<=leave,inside
    end
    local function world(blocks,enclosed)
        return function(line)
            for _,b in ipairs(blocks) do
                local hit,inside=crosses(line.Origin,line.Point,b[1],b[2])
                if inside and not enclosed or hit and not inside then return false end
            end
            return true
        end
    end
    local spot={{Shift=new(0,0,0),Weight=1}}
    local far=60
    local room={{new(1.3,-far,-far),new(far,far,far)},{new(-far,-far,-far),new(-1.3,far,far)},{new(-far,-far,1.3),new(far,far,far)},
        {new(-far,-far,-far),new(far,far,-1.3)},{new(-far,5.3,-far),new(far,far,far)},{new(-far,-far,-far),new(far,1,far)}}
    local solid={{new(-far,-far,-far),new(far,far,far)}}
    for name,blocks in pairs({["a tight room"]=room,["a solid block"]=solid}) do
        local open=State.PlanShotLine(body(here),spot,{Toward=toward,MaxStuds=12,Gap=4,Clear=world(blocks,false)})
        local near=State.PlanShotLine(body(here),spot,{Toward=toward,MaxStuds=12,Gap=1.2,Clear=world(blocks,true)})
        check(not open and near and hits(near,here),"somebody in "..name.." has no open start point, but is hit from right beside them")
    end
end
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
