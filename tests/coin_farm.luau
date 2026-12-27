local V={}
local function new(x,y,z) return setmetatable({X=x,Y=y,Z=z},V) end
V.__add=function(a,b) return new(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
V.__sub=function(a,b) return new(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
V.__mul=function(a,b) return new(a.X*b,a.Y*b,a.Z*b) end
V.__div=function(a,b) return new(a.X/b,a.Y/b,a.Z/b) end
V.__index=function(a,k) if k=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end end
local Vector3={new=new,zero=new(0,0,0)}
local Enum={HumanoidStateType={GettingUp="GettingUp"}}
-- INSERT_FARM
local count=0
local function check(ok,description) assert(ok,description); count+=1; print("PASS: "..description) end
local function setup(places,options)
    options=options or {}
    local f={Now=0,Solid=options.Solid}
    local folder={Parent={}}
    local list={}
    for index,place in ipairs(places) do
        local marks={CoinID="SnowToken"}
        list[index]={Name="Coin_Server",Parent=folder,Position=place,Marks=marks,GetAttribute=function(_,k) return marks[k] end}
    end
    function folder:GetChildren() return list end
    local map={FindFirstChild=function(_,name) return name=="CoinContainer" and folder or nil end}
    local world={GetChildren=function() return f.NoMap and {} or {map} end}
    local arm={CanCollide=true,IsA=function() return true end}
    local root=setmetatable({Parent={}},{__index=function(t,k) if k=="Position" then return rawget(t,"CFrame") end end})
    root.CFrame=new(0,3,0)
    local hum={Health=100,PlatformStand=false,ChangeState=function(_,s) f.Changed=s end}
    local char={FindFirstChildOfClass=function() return hum end,FindFirstChild=function() return root end,GetDescendants=function() return {arm} end}
    local marks={Alive=true}
    local player={Character=char,GetAttribute=function(_,k) return marks[k] end}
    local State={Running=true,Config={CoinFarm=true,FarmSpeed=options.Speed or 22}}
    installCoinFarm({State=State,Player=player,Workspace=world,Clock=function() return f.Now end,RunService={},Connect=function() end,
        Standable=function(p) return not (f.Solid and f.Solid(p)) end})
    f.State,f.Farm,f.Root,f.Humanoid,f.Arm,f.Coins,f.Marks,f.Bag,f.Top=State,State.CoinFarm,root,hum,arm,list,marks,0,0
    function f.Run(seconds)
        for _=1,math.floor(seconds*60+.5) do
            f.Now+=1/60
            arm.CanCollide=true
            f.Farm.StepGhost()
            local before=root.CFrame
            f.Farm.Step(1/60)
            f.Top=math.max(f.Top,(root.CFrame-before).Magnitude*60)
            for _,coin in ipairs(list) do
                if not coin.Marks.Collected and not options.Dead and (coin.Position-root.CFrame).Magnitude<1.5 then
                    coin.Marks.Collected=true; f.Bag+=1
                    f.Farm.OnCollected("SnowToken",f.Bag,options.Limit or 40)
                end
            end
        end
    end
    return f
end
local f=setup({new(20,3,0),new(20,3,20),new(-10,8,5)})
f.Run(6)
check(f.Bag==3 and f.Farm.Collected==3,"every coin is fetched")
check(f.Top<=22.5,("it never moves faster than the chosen speed (%.1f)"):format(f.Top))
check(f.Farm.Status=="On, waiting for coins" and f.Humanoid.PlatformStand==false,"without coins you can walk again")
f=setup({new(60,3,0),new(60,3,60),new(0,3,60)},{Speed=100}); f.Run(2)
check(f.Bag==3 and f.Top>95 and f.Top<=101,("at 100 it fetches the same coins much faster and stops on each one (%.0f)"):format(f.Top))
f=setup({new(400,3,0)},{Speed=5000}); f.Run(1)
check(f.Top<=201,("no setting goes past 200 (%.0f)"):format(f.Top))
f=setup({new(60,3,0)}); f.Run(1)
check(f.Humanoid.PlatformStand==true and f.Farm.Status:find("Collecting",1,true)==1 and f.Arm.CanCollide==false,"while gliding the body passes through walls")
f.State.Config.CoinFarm=false; f.Farm.Step(1/60)
local at=f.Root.CFrame.X
check(f.Humanoid.PlatformStand==false and f.Arm.CanCollide==true and f.Farm.Status=="Off","the key switches it off at once and gives the body back")
f.Run(1)
check(f.Root.CFrame.X==at,"switched off it does not move you")
f.State.Config.CoinFarm=true; f.Run(4)
check(f.Bag==1,"the key switches it on again")
f=setup({new(60,3,0)},{Solid=function(p) return p.X>5 end}); f.Run(1); f.State.StopCoinFarm()
check(f.State.Config.CoinFarm==false and f.Root.CFrame.X<=5,"stopped inside a wall you return to the last free spot")
f=setup({new(10,3,0),new(20,3,0),new(30,3,0)},{Limit=2}); f.Run(5)
check(f.Bag==2 and f.Farm.Status=="Bag full" and f.Humanoid.PlatformStand==false,"a full bag stops the farm")
f=setup({new(3,3,0),new(6,3,0),new(9,3,0),new(12,3,0),new(15,3,0)},{Dead=true}); f.Run(8)
check(f.Farm.Status:find("no longer count",1,true) and f.Humanoid.PlatformStand==false,"coins that do not count are given up")
f=setup({new(60,3,0)}); f.Run(.5); f.Marks.Alive=false; f.Farm.Step(1/60); at=f.Root.CFrame.X; f.Run(1)
check(f.Humanoid.PlatformStand==false and f.Root.CFrame.X==at and f.Farm.Status=="On, waiting for a round","outside a round nothing moves")
f=setup({new(60,3,0)}); f.Run(.5); f.State.Fling={Active=true}; f.Farm.Step(1/60)
check(f.Humanoid.PlatformStand==false and f.Farm.Status=="Paused while you fling","it makes room for a fling")
f=setup({new(60,3,0)}); f.Run(.5); f.NoMap=true; f.Run(1.2)
check(f.Humanoid.PlatformStand==false and f.Farm.Status=="On, waiting for coins","when the map leaves the body is free")
f=setup({new(60,3,0)}); f.Run(.5); f.State.Config.FarmSpeed="x"; f.Farm.Step(1/60)
check(f.State.Config.CoinFarm==false and f.Farm.Status:find("Autofarm stopped",1,true)==1 and f.Humanoid.PlatformStand==false,"an error stops it and says why")
print(("Coin autofarm tests passed: %d"):format(count))
