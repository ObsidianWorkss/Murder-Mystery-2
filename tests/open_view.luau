-- Who counts as "in plain view", with the real path check and a small world of boxes.
local passed=0
local function check(ok,message) assert(ok,message); passed+=1; print("PASS: "..message) end
local V={} V.__index=function(a,k)
    if k=="Magnitude" then return math.sqrt(a.X^2+a.Y^2+a.Z^2) end
    if k=="Unit" then return a/a.Magnitude end
    if k=="Dot" then return function(self,b) return self.X*b.X+self.Y*b.Y+self.Z*b.Z end end
end
local function vec(x,y,z) return setmetatable({X=x,Y=y,Z=z},V) end
V.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
V.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
V.__mul=function(a,b) if type(a)=="number" then a,b=b,a end return vec(a.X*b,a.Y*b,a.Z*b) end
V.__div=function(a,b) return vec(a.X/b,a.Y/b,a.Z/b) end
local Vector3={new=vec}
local function typeof(value) return getmetatable(value)==V and "Vector3" or type(value)=="table" and value.ClassName and "Instance" or type(value) end
local all={}
local workspace={ClassName="Workspace"}
local Instance_={}
Instance_.__index=Instance_
function Instance_:IsA(name) return self.ClassName==name or name=="BasePart" and self.ClassName=="Part" end
function Instance_:IsDescendantOf(other) local node=self.Parent while node do if node==other then return true end node=node.Parent end return false end
function Instance_:FindFirstChild(name) for _,item in ipairs(all) do if item.Parent==self and item.Name==name then return item end end end
function Instance_:FindFirstChildOfClass(name) for _,item in ipairs(all) do if item.Parent==self and item.ClassName==name then return item end end end
local function make(class,name,parent,fields)
    local item=setmetatable({ClassName=class,Name=name,Parent=parent or workspace},Instance_)
    for key,value in pairs(fields or {}) do item[key]=value end
    table.insert(all,item)
    return item
end
local function part(name,parent,position,size,fields)
    local item=make("Part",name,parent,{Position=position,Size=size,Transparency=0,CanCollide=true,CanQuery=true})
    item.CFrame={Position=position,PointToObjectSpace=function(_,point) return point-position end}
    for key,value in pairs(fields or {}) do item[key]=value end
    return item
end
local function cast(origin,direction,item)
    local near,far=0,1
    for _,axis in ipairs({"X","Y","Z"}) do
        local start,move,half=origin[axis]-item.Position[axis],direction[axis],item.Size[axis]/2
        if math.abs(move)<1e-9 then if math.abs(start)>half then return nil end
        else
            local a,b=(-half-start)/move,(half-start)/move
            if a>b then a,b=b,a end
            near,far=math.max(near,a),math.min(far,b)
            if near>far then return nil end
        end
    end
    return near>0 and near or nil
end
function workspace:Raycast(origin,direction,params)
    local best,at
    for _,item in ipairs(all) do
        if item.ClassName=="Part" and item.CanQuery and item.Parent then
            local skip=false
            for _,hidden in ipairs(params.FilterDescendantsInstances) do if item==hidden or item:IsDescendantOf(hidden) then skip=true end end
            local t=not skip and cast(origin,direction,item)
            if t and (not at or t<at) then best,at=item,t end
        end
    end
    return best and {Instance=best} or nil
end
local RaycastParams={new=function() return {} end}
local Enum={RaycastFilterType={Exclude=1}}
local none={Connect=function() end}
local CollectionService={GetTagged=function() return {} end,GetInstanceAddedSignal=function() return none end,GetInstanceRemovedSignal=function() return none end}
local function connect() end
local people={}
local Players={GetPlayers=function() return people end,GetPlayerFromCharacter=function(_,model) for _,p in ipairs(people) do if p.Character==model then return p end end end}
local excluded={}
local State={ServerBlockers={},Stats={StabContactReports=0},Config={UnlimitedCombatRange=true,MaxRange=1000},
    IsPlayerExcluded=function(p) return excluded[p]==true end,IsCombatTarget=function() return true end}
local function alive(p) return p.Character~=nil end
local function person(name,at)
    local model=make("Model",name)
    make("Humanoid","Humanoid",model)
    part("HumanoidRootPart",model,at,vec(2,2,1),{Transparency=1})
    part("UpperTorso",model,at+vec(0,.4,0),vec(2,1.6,1))
    part("LowerTorso",model,at+vec(0,-.8,0),vec(2,.8,1))
    part("Head",model,at+vec(0,1.8,0),vec(1.2,1.2,1.2))
    local p={Name=name,Character=model}
    table.insert(people,p)
    return p
end
local player=person("Me",vec(0,3,0))
workspace.CurrentCamera={CFrame={Position=vec(0,5,8),LookVector=vec(0,0,-1)},
    WorldToViewportPoint=function(_,point) return point,point.Z<8 end}
-- INSERT_PATH
-- INSERT_THROW_TARGET
local target=person("Target",vec(0,3,-40))
local hand=vec(1.5,3.5,-1)
local torso=target.Character:FindFirstChild("UpperTorso")
local extra
local function put(item) extra=item return item end
local function clear() if extra then extra.Parent=nil extra=nil end end
local sent={}
local function record()
    local touched={IsA=function() return true end,FireServer=function(_,hit) table.insert(sent,hit) end}
    return {Item={FindFirstChild=function() return {FindFirstChild=function() return touched end} end}}
end
local function contact(magic) sent={} return State.ThrowContact(record(),{Position=hand},target,magic),sent[1] end
check(State.TrickTarget("Knife",false,true)==target and contact(false),"somebody standing in the open is a target")
-- Their own hat and hair.
local hat=make("Accessory","Hair",target.Character)
local hair=part("Handle",hat,vec(0,3.5,-38.5),vec(6,7,1))
check(clearPath(hand,torso.Position,target.Character),"their own hair does not protect them from a throw")
check(State.TrickTarget("Knife",false,true)==target and contact(false),"somebody with big hair is still a target")
hair.Parent=nil hat.Parent=nil
-- Another player, a body on the floor and a held weapon in between.
local other=person("Other",vec(0,3,-20))
part("Shield",other.Character,vec(0,3,-20),vec(8,8,1))
excluded[other]=true
check(State.TrickTarget("Knife",false,true)==target and contact(false),"another player in between does not hide the target")
check(not clearPath(hand,torso.Position,target.Character,true,true),"a bullet still may not go through that player")
table.remove(people) other.Character.Parent=nil
for _,item in ipairs(all) do if item.Parent==other.Character then item.Parent=nil end end
-- A crate up to the chest hides the middle of the body only.
put(part("Crate",nil,vec(0,1.6,-37),vec(10,4.2,1)))
check(State.TrickTarget("Knife",false,true)==target and contact(false),"somebody behind a low crate is a target as long as you see them")
clear()
-- An invisible map border.
put(part("Border",nil,vec(0,3,-20),vec(4,20,1),{Transparency=1}))
check(State.TrickTarget("Knife",false,true)==target and contact(false),"an invisible part does not hide the target")
check(clearPath(hand,torso.Position,target.Character,true,true) and not State.BulletLineClean(hand,torso.Position,target.Character),
    "but a bullet would stop at it, so another line is better")
check(State.BulletLineClean(vec(0,3.4,-30),torso.Position,target.Character),"a start point behind it is clean")
clear()
-- A coin: invisible and not solid, but the server's bullet stops at it.
local coin=put(part("Coin_Server",nil,vec(1,3.5,-20),vec(2,2,1),{Transparency=1,CanCollide=false}))
check(not clearPath(hand,torso.Position,target.Character,true,true),"a bullet is not fired into a coin")
check(clearPath(hand,torso.Position+vec(-4,0,0),target.Character,true,true),"a line past the coin is fine")
check(State.TrickTarget("Knife",false,true)==target,"a coin does not hide the target")
clear()
-- Walls keep counting without the magic modes.
put(part("Wall",nil,vec(0,3,-20),vec(60,60,1)))
check(State.TrickTarget("Knife",false,true)==nil and not contact(false) and #sent==0,"a wall protects without magic throw")
check(contact(true),"magic throw reaches through it")
excluded[target]=true
check(not contact(true) and #sent==0,"a protected player is never touched")
excluded[target]=nil
clear()
put(part("Glass",nil,vec(0,3,-20),vec(60,60,1),{Transparency=.5}))
check(State.TrickTarget("Knife",false,true)==nil,"see-through walls are walls")
clear()
check(State.ShotStopText(vec(0,0,0),vec(0,0,-10),vec(0,0,-4))==", 6.0 studs before them","an obstacle in front of the target is reported as one")
check(State.ShotStopText(vec(0,0,0),vec(0,0,-10),vec(0,0,-30))==", 20.0 studs past their position","a bullet that passed them is not blamed on the wall behind")
check(State.ShotStopText(vec(0,0,0),vec(0,0,-10),nil)=="","without an end point nothing is claimed")
do
    local part={ClassName="Part",Name="UpperTorso"}
    local shot={LeadTime=.079,Origin=vec(86,0,0),BodyPoint=vec(40.2,0,0),Velocity=vec(17,0,0)}
    local text=State.ShotTimingText(shot,vec(45.3,0,0),part,true,.063)
    check(text:find("aimed 0.079 s ahead",1,true) and text:find("real delay",1,true),"a hit on somebody running along the bullet shows the real delay: "..text)
    check(not State.ShotTimingText(shot,vec(20,0,0),part,false,.063):find("real delay",1,true),"a miss never claims a real delay")
    shot.Velocity=vec(0,0,17)
    check(not State.ShotTimingText(shot,vec(40.7,0,0),part,true,.063):find("real delay",1,true),"a sideways runner does not show a delay")
    check(State.ShotTimingText({},vec(1,0,0),part,true,.063)=="","without a lead nothing is written")
end
print(("Plain view checks passed: %d"):format(passed))
