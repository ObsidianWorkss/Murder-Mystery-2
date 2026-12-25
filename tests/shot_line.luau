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
-- A target who keeps jumping: the replayed history has to pull the line up.
local history={}
for index=0,90 do
    local at=index/30; local phase=at%.52
    history[#history+1]={At=at,Position=new(0,3+math.max(0,50*phase-G*phase*phase/2),0),Velocity=new(0,phase<.02 and 0 or 50-G*phase,0),Grounded=phase<.02}
end
local function count_added(list,trail,grounded) local before=#list; State.AddShotHabits(list,trail,3,lead,G,new(0,0,0),grounded); return #list-before end
local still=State.ShotHypotheses(function() return here end,here,lead,1,G,true,16)
check(count_added(table.clone(still),{},true)==0,"no history changes nothing")
local jumper=table.clone(still)
check(count_added(jumper,history,true)>=6,"past surprises are added as likely positions")
local up=0; for index=#still+1,#jumper do up=math.max(up,jumper[index].Shift.Y) end
check(up>3,"a habitual jumper is expected in the air")
local calm={} for index=0,90 do calm[#calm+1]={At=index/30,Position=here,Velocity=new(0,0,0),Grounded=true} end
local quiet=table.clone(still); count_added(quiet,calm,true)
local drift=0; for index=#still+1,#quiet do drift=math.max(drift,quiet[index].Shift.Magnitude) end
check(drift<.001,"someone who stands still is expected to stay")
local inside={{Shift=new(0,0,0),Weight=1}}; local boxes=body(here); State.PrepareShotBoxes(boxes,inside)
check(State.ShotLineCoverage(new(0,3.2,0),new(0,3.2,.2),boxes,inside)==0,"a line that starts inside the body is not a hit")
local refused=State.PlanShotLine(body(here),places,{Toward=toward,MaxStuds=10,Clear=function() return false end})
check(refused==nil,"no shot is planned when every line is blocked")
local tested=0
local second=State.PlanShotLine(body(here),places,{Toward=toward,MaxStuds=10,Clear=function() tested+=1; return tested==3 end})
check(second~=nil and tested==3,"a blocked line falls through to the next best one")
print(("Shot line tests passed: %d"):format(count))
