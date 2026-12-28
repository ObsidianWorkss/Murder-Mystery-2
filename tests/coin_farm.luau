local V={}
local function new(x,y,z) return setmetatable({X=x,Y=y,Z=z},V) end
V.__add=function(a,b) return new(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
V.__sub=function(a,b) return new(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
V.__mul=function(a,b) return new(a.X*b,a.Y*b,a.Z*b) end
V.__unm=function(a) return new(-a.X,-a.Y,-a.Z) end
V.__div=function(a,b) return new(a.X/b,a.Y/b,a.Z/b) end
V.__index=function(a,k) if k=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end end
local Vector3={new=new,zero=new(0,0,0)}
local Enum={HumanoidStateType={GettingUp="GettingUp"}}
-- INSERT_FARM
local count=0
local function check(ok,description) assert(ok,description); count+=1; print("PASS: "..description) end
local PACE=27
-- Floors are 1 thick; you stand 3 above one and a coin lies 2 above it.
local function setup(places,options)
    options=options or {}
    local f={Now=0,Threats={},Touch={},Answer={}}
    local floors=options.Floors or {{Y=0,From=-500,To=500}}
    local folder={Parent={}}
    local list={}
    for index,place in ipairs(places) do
        local marks={CoinID="SnowToken"}
        list[index]={Name="Coin_Server",Parent=folder,Position=place,Size=new(2,2,1),Marks=marks,GetAttribute=function(_,k) return marks[k] end}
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
    local State={Running=true,Config={CoinFarm=true,FarmHop=options.Hop==true,FarmRest=options.Rest or 2,FarmPace=options.Pace or PACE,FarmUnder=options.Under~=false,FarmKeepAway=options.Keep or 30}}
    installCoinFarm({State=State,Player=player,Workspace=world,Clock=function() return f.Now end,RunService={},Connect=function() end,
        Standable=function(p) return not (options.Wall and options.Wall(p)) end,
        Ground=function(p)
            local top
            for _,floor in ipairs(floors) do
                if floor.Y<=p.Y and p.Y-floor.Y<=60 and p.X>=floor.From and p.X<=floor.To and (not top or floor.Y>top) then top=floor.Y end
            end
            return top and new(p.X,top+3,p.Z)
        end,
        Lay=function(part,position,flat) part.CFrame=position; f.Flat=flat==true end,
        Threats=function() return f.Threats end})
    f.State,f.Farm,f.Root,f.Humanoid,f.Arm,f.Coins,f.Marks,f.Bag,f.Top,f.Seen,f.Frames,f.Closest,f.Fast,f.Jump=State,State.CoinFarm,root,hum,arm,list,marks,0,0,0,0,math.huge,0,0
    f.Hops,f.Drift={},0
    function f.Step(dt)
        local before=root.CFrame
        f.Farm.Step(dt)
        local way=root.CFrame-before
        f.Top=math.max(f.Top,way.Magnitude/dt)
        f.Fast=math.max(f.Fast,math.sqrt(way.X*way.X+way.Z*way.Z)/dt)
        f.Jump=math.max(f.Jump,math.abs(way.Y))
        local along=math.sqrt(way.X*way.X+way.Z*way.Z)
        if along>5 then table.insert(f.Hops,f.Now) else f.Drift=math.max(f.Drift,along) end
    end
    function f.Run(seconds,each)
        for _=1,math.floor(seconds*60+.5) do
            f.Now+=1/60
            arm.CanCollide=true
            f.Farm.StepGhost()
            if each then each(1/60) end
            f.Step(1/60)
            if hum.PlatformStand then
                f.Frames+=1
                if root.CFrame.Y>-1.5 then f.Seen+=1 end
            end
            for _,threat in ipairs(f.Threats) do f.Closest=math.min(f.Closest,(threat-root.CFrame).Magnitude) end
            for _,coin in ipairs(list) do
                local away=coin.Position-root.CFrame
                if not coin.Marks.Collected and not options.Dead and math.abs(away.X)<1.5 and math.abs(away.Z)<1.5 and math.abs(away.Y)<(options.Deep and .5 or 1.4) then
                    f.Touch[coin]=(f.Touch[coin] or 0)+1/60
                    if f.Touch[coin]>=(options.Stay or 0) and not f.Answer[coin] then f.Answer[coin]=f.Now+(options.Delay or 0) end
                elseif not f.Answer[coin] then f.Touch[coin]=nil end
                if f.Answer[coin] and f.Now>=f.Answer[coin] and not coin.Marks.Collected then
                    coin.Marks.Collected=true; f.Bag+=1; f.LastAt=f.Now
                    f.Farm.OnCollected("SnowToken",f.Bag,options.Limit or 40)
                end
            end
        end
    end
    return f
end
local f=setup({new(20,2,0),new(20,2,20),new(-10,2,5)})
f.Run(8)
check(f.Bag==3 and f.Farm.Collected==3,"every coin is fetched")
check(f.Farm.Status=="On, waiting for coins" and f.Humanoid.PlatformStand==false and f.Root.CFrame.Y==3 and not f.Flat,"without coins you stand on the floor again")
f=setup({new(60,2,0),new(60,2,60),new(0,2,60)}); f.Run(9)
check(f.Bag==3 and f.Seen/f.Frames<.1,("it is under the floor for %.0f%% of the way"):format(100-100*f.Seen/f.Frames))
f=setup({new(60,2,0),new(60,2,60),new(0,2,60)}); f.Run(7)
check(f.Fast<=PACE+.5 and f.Jump<=4.6,("along the way never faster than chosen (%.1f), and no jump above %.1f studs"):format(f.Fast,f.Jump))
f=setup({new(200,2,0)},{Pace=5000}); f.Run(3)
check(f.Fast<=40.5,("no setting goes past 40 (%.1f)"):format(f.Fast))
f=setup({new(60,2,0)}); f.Run(1)
check(f.Humanoid.PlatformStand and f.Flat and f.Farm.Status:find("Collecting",1,true)==1 and f.Arm.CanCollide==false,"while it slides the body lies flat and passes through walls")
local at=f.Root.CFrame.X
f.State.Config.CoinFarm=false; f.Step(1/60)
check(f.Humanoid.PlatformStand==false and f.Arm.CanCollide and f.Farm.Status=="Off" and f.Root.CFrame.Y==3 and math.abs(f.Root.CFrame.X-at)<3.5,"the key puts you on the floor right above at once")
at=f.Root.CFrame.X; f.Run(1)
check(f.Root.CFrame.X==at,"switched off it does not move you")
f.State.Config.CoinFarm=true; f.Run(4)
check(f.Bag==1,"the key switches it on again")
f=setup({new(60,2,0)},{Floors={{Y=0,From=-50,To=10}}}); f.Run(1.8); at=f.Root.CFrame.X; f.Top=0
f.State.Config.CoinFarm=false; f.Run(3)
check(at>40 and f.Root.CFrame.X<=10 and f.Root.CFrame.Y==3 and not f.Humanoid.PlatformStand and f.Farm.Status=="Off","with no floor above it goes back to the last one")
check(f.Top<=8*60,"and never jumps there")
f=setup({new(60,2,0)},{Wall=function(p) return p.X>5 end}); f.Run(1); f.State.StopCoinFarm()
check(f.State.Config.CoinFarm==false and f.Root.CFrame.X<=5 and f.Root.CFrame.Y==3,"stopped inside a wall you return to the last free place")
f=setup({new(30,2,0),new(40,17,0)},{Floors={{Y=0,From=-500,To=500},{Y=15,From=35,To=90}}}); f.Run(6)
check(f.Bag==2 and f.Root.CFrame.Y==18,"a coin upstairs is fetched and you end up upstairs")
f=setup({new(10,2,0)},{Deep=true}); f.Run(3)
check(f.Bag==1,"a coin that needs a deeper touch is still taken")
f=setup({new(10,2,0),new(20,2,0),new(30,2,0)},{Limit=2}); f.Run(6)
check(f.Bag==2 and f.Farm.Status=="Bag full" and not f.Humanoid.PlatformStand,"a full bag stops the farm")
f=setup({new(3,2,0),new(6,2,0),new(9,2,0),new(12,2,0),new(15,2,0)},{Dead=true}); f.Run(12)
check(f.Farm.Status:find("no longer count",1,true) and not f.Humanoid.PlatformStand,"coins that do not count are given up")
f=setup({new(60,2,0)}); f.Run(.5); f.Root.CFrame=new(900,300,900); f.Marks.Alive=false; f.Farm.Step(1/60); f.Run(1)
check(not f.Humanoid.PlatformStand and f.Root.CFrame.X==900 and f.Farm.Status=="On, waiting for a round","moved to the lobby you are not pulled back")
f=setup({new(60,2,0)}); f.Run(.5); f.State.Fling={Active=true}; f.Farm.Step(1/60)
check(not f.Humanoid.PlatformStand and f.Root.CFrame.Y==3 and f.Farm.Status=="Paused while you fling","it makes room for a fling, above the floor")
f=setup({new(60,2,0)}); f.Run(.5); f.NoMap=true; f.Run(3)
check(not f.Humanoid.PlatformStand and f.Farm.Status=="On, waiting for coins","when the map leaves the body is free")
f=setup({new(60,2,0)}); f.Run(.5); f.State.Config.FarmPace="x"; f.Farm.Step(1/60)
check(f.State.Config.CoinFarm==false and f.Farm.Status:find("Autofarm stopped",1,true)==1 and not f.Humanoid.PlatformStand and f.Root.CFrame.Y==3,"an error stops it, says why and puts you on the floor")
f=setup({new(60,2,0)},{Under=false}); f.Run(1)
check(f.Root.CFrame.Y>1.9 and not f.Flat,"with the switch off it stays above the floor")
local row={}
for i=1,10 do row[i]=new(i*20,2,0) end
f=setup(row,{Delay=.2}); f.Run(12)
check(f.Bag==10 and f.LastAt<9.2,("ten coins 20 apart take %.1f s, it does not wait for the server at each"):format(f.LastAt))
f=setup(row,{Stay=.3}); f.Run(22)
check(f.Bag==10 and f.LastAt<20,("a server that wants you to stay a moment still counts every coin (%.1f s)"):format(f.LastAt))
f=setup({new(120,2,0)}); f.Run(.4); table.insert(f.Coins,{Name="Coin_Server",Parent=f.Coins[1].Parent,Position=new(20,2,15),Size=new(2,2,1),Marks={},GetAttribute=function(self,k) return self.Marks[k] end}); f.Run(1)
check(f.Coins[2].Marks.Collected and not f.Coins[1].Marks.Collected,"a coin that appears closer is taken first")
-- Opponents
f=setup({new(20,2,0),new(-40,2,0)}); f.Threats={new(25,3,0)}; f.Run(4)
check(f.Bag==1 and f.Coins[2].Marks.Collected and not f.Coins[1].Marks.Collected and f.Closest>=24,"a coin beside the murderer is left alone")
f.Threats={new(300,3,0)}; f.Run(4)
check(f.Bag==2,"and fetched once they are gone")
f=setup({new(80,2,0),new(0,2,100)},{Keep=30}); f.Threats={new(40,3,0)}; f.Run(6)
check(f.Coins[2].Marks.Collected and f.Closest>=17,"no way leads past the murderer")
f=setup({new(60,2,0)}); f.Run(.6); local chaser=new(-20,3,0); f.Threats={chaser}; f.Closest=math.huge
f.Coins[1].Parent=nil
f.Run(6,function(dt)
    local way=f.Root.CFrame-chaser; chaser=chaser+way/way.Magnitude*16*dt; f.Threats={chaser}
end)
check(f.Closest>=20 and f.Farm.Status=="Keeping away from an opponent" and f.Root.CFrame.Y<-2,("somebody chasing at 16 never gets closer than %.0f studs"):format(f.Closest))
f=setup({new(12,2,0)},{Floors={{Y=0,From=-20,To=20}}}); f.Threats={new(-6,3,0)}; f.Run(.2); f.Coins[1].Parent=nil
f.Farm.Step(1/60); f.State.Config.FarmKeepAway=60; f.Run(5)
check(f.Root.CFrame.X<=21 and f.Root.CFrame.X>=-21,"running away never leaves the map")
f=setup({new(20,2,0)},{Keep=0}); f.Threats={new(20,3,0)}; f.Run(3)
check(f.Bag==1,"with the distance at 0 opponents are ignored")
-- Teleporting
local function shortest(times)
    local least=math.huge
    for i=2,#times do least=math.min(least,times[i]-times[i-1]) end
    return least
end
f=setup(row,{Hop=true,Delay=.2}); f.Run(19)
check(f.Bag==10 and #f.Hops==10,("teleporting takes ten coins in %.1f s, one teleport each"):format(f.LastAt))
check(shortest(f.Hops)>=1.98 and f.Drift==0,("never two teleports within %.2f s, and it stands still in between"):format(shortest(f.Hops)))
check(f.Seen/f.Frames<.2,("it waits below the floor for %.0f%% of the time"):format(100-100*f.Seen/f.Frames))
f.Run(3)
check(f.Root.CFrame.Y==3 and f.Root.CFrame.X==200 and not f.Humanoid.PlatformStand and not f.Flat,"after the last coin you stand on the floor there")
f=setup(row,{Hop=true,Rest=0}); f.Run(9)
check(shortest(f.Hops)>=1.98,"no setting teleports more often than every two seconds")
f=setup(row,{Hop=true,Stay=.5}); f.Run(21)
check(f.Bag==10,"it stays at a coin until the server counts it")
f=setup({new(60,2,0)},{Hop=true,Deep=true}); f.Run(2)
check(f.Bag==1,"and goes deeper when the first touch does not count")
f=setup(row,{Hop=true}); f.Run(.5)
for _=1,8 do f.State.Config.CoinFarm=false; f.Run(.1); f.State.Config.CoinFarm=true; f.Run(.1) end
check(#f.Hops<=2 and (shortest(f.Hops)>=1.98),"pressing the key again and again does not teleport faster")
f=setup({new(60,2,0),new(120,2,0)},{Hop=true}); f.Run(1); f.State.Config.CoinFarm=false; f.Step(1/60)
check(f.Root.CFrame.X==60 and f.Root.CFrame.Y==3 and not f.Humanoid.PlatformStand and f.Farm.Status=="Off","the key puts you on the floor at once")
f=setup({new(60,2,0)},{Hop=true,Wall=function(p) return p.X>5 end}); f.Run(1); f.State.StopCoinFarm(); f.Run(1)
check(f.Root.CFrame.X==60 and f.Root.CFrame.Y==3 and not f.Humanoid.PlatformStand and #f.Hops==1,"stopped right after a teleport you stand up at the coin, it never jumps back")
f=setup({new(30,2,0),new(40,17,0)},{Hop=true,Floors={{Y=0,From=-500,To=500},{Y=15,From=35,To=90}}}); f.Run(6)
check(f.Bag==2 and f.Root.CFrame.Y==18,"teleporting upstairs you end up upstairs")
f=setup(row,{Hop=true}); f.Threats={new(100,3,0)}; f.Run(16)
check(f.Bag==7 and f.Closest>=30,("it never teleports closer than %.0f studs to the murderer"):format(f.Closest))
f=setup({new(60,2,0),new(400,2,0)},{Hop=true}); f.Run(.5); chaser=new(95,3,0)
f.Closest=math.huge; f.Threats={chaser}; f.Coins[2].Parent=nil
f.Run(6,function(dt) local way=f.Root.CFrame-chaser; chaser=chaser+way/way.Magnitude*16*dt; f.Threats={chaser} end)
check(f.Closest>=20,("somebody chasing the waiting body stays %.0f studs away"):format(f.Closest))
f=setup({new(60,2,0)},{Hop=true}); f.Run(.3); f.Root.CFrame=new(900,300,900); f.Marks.Alive=false; f.Run(3)
check(f.Root.CFrame.X==900 and not f.Humanoid.PlatformStand,"and in the lobby you are left alone")
f=setup(row,{Hop=true}); f.Marks.Alive=false; f.Root.CFrame=new(900,300,900); f.Run(1)
f.Root.CFrame=new(0,3,0); f.Marks.Alive=true; local put=f.Now; f.Run(4)
check(f.Hops[1]-put>=1.98,("put on the map by the server it waits %.1f s before the first teleport"):format(f.Hops[1]-put))
f=setup(row,{Hop=true}); f.Run(2.5); f.Root.CFrame=new(-90,3,0); put=f.Now; local before=#f.Hops; f.Run(3)
check(#f.Hops>before and f.Hops[before+1]-put>=1.98,"moved by another feature it waits as well")
-- REFEREE: a server that looks once a second at where you are. The limits are measured in MM2: 27 studs a second lasted,
-- 100 was kicked after 19 s, jumping without a rest after 10 s, one jump every 2 s with standing still lasted.
local function referee(pullsBack)
    local r = { Strikes = 0, Jumps = 0, Pulled = 0, Fastest = 0 }
    local clock, last, since, way, jumped, still = 0, nil, 0, 0, false, 0
    -- Gives the place it puts you back to, or nil.
    function r.Look(place, dt)
        clock += dt
        since += dt
        local back
        if last then
            local step = math.sqrt((place.X - last.X) ^ 2 + (place.Z - last.Z) ^ 2)
            if step > 20 then
                jumped = true
                r.Jumps += 1
                if pullsBack then
                    r.Pulled += 1
                    back = last
                end
            else
                way += step
                if step < .05 then still += dt end
            end
        end
        last = back or place
        if since >= 1 then
            local pace = way / since
            r.Fastest = math.max(r.Fastest, pace)
            if jumped then r.Strikes += 1
            elseif pace > 45 then r.Strikes += math.min(1, pace / 190)
            elseif still > since * .8 then r.Strikes = math.max(0, r.Strikes - 1) end
            if r.Strikes >= 9.5 and not r.Kicked then r.Kicked = clock end
            since, way, jumped, still = 0, 0, false, 0
        end
        return back
    end
    return r
end
-- Ten minutes at every setting, on a big map where coins come back. The judge kicks where the real server did.
local function judged(options,pulls)
    local places={}
    for i=1,24 do places[i]=new((i*137)%400-200,2,(i*211)%400-200) end
    options.Limit=1e9
    local g=setup(places,options)
    local judge=referee(pulls)
    local taken=0
    for _=1,600 do
        g.Run(1,function(dt)
            local back=judge.Look(g.Root.CFrame,dt)
            if back then g.Root.CFrame=back end
        end)
        for _,coin in ipairs(g.Coins) do
            if coin.Marks.Collected and g.Now-(g.Answer[coin] or 0)>10 then coin.Marks.Collected=nil; g.Answer[coin],g.Touch[coin]=nil,nil; taken+=1 end
        end
        if judge.Kicked then break end
    end
    return judge.Kicked,taken,judge
end
do
    local broken={}
    for _,rest in ipairs({0,2,6}) do
        local kicked,taken=judged({Hop=true,Rest=rest})
        print(("  teleporting every %d s: %s, %d coins"):format(rest,kicked and ("kicked after %.0f s"):format(kicked) or "10 minutes without a kick",taken))
        if kicked then table.insert(broken,"rest "..rest) end
    end
    for _,pace in ipairs({16,27,200}) do
        local kicked,taken=judged({Pace=pace})
        print(("  sliding at %d: %s, %d coins"):format(pace,kicked and ("kicked after %.0f s"):format(kicked) or "10 minutes without a kick",taken))
        if kicked then table.insert(broken,"pace "..pace) end
    end
    -- A server that undoes teleports: the pause gets longer instead of trying the same thing again and again.
    local kicked,_,judge=judged({Hop=true},true)
    print(("  a server that undoes every teleport: %s, %d tries"):format(kicked and ("kicked after %.0f s"):format(kicked) or "10 minutes without a kick",judge.Pulled))
    if kicked then table.insert(broken,"put back") end
    check(#broken==0,"no setting gets kicked in ten minutes "..table.concat(broken,", "))
end
local far={}
for i=1,12 do far[i]=new(i*60,2,0) end
f=setup(far,{Hop=true}); f.Run(.5); local home=new(0,3,0)
check(#f.Hops==1 and f.Farm.PutBack==nil,"its own teleport is not taken for the server's")
f.Root.CFrame=home; f.Run(6)
check(f.Farm.PutBack==1 and f.Hops[2]-f.Hops[1]>=2.45 and f.Hops[3]-f.Hops[2]>=2.45,("put back once it waits %.1f s instead of 2"):format(f.Hops[3]-f.Hops[2]))
f=setup(far,{Hop=true}); f.Run(.5); f.Root.CFrame=new(5000,3,0); f.Run(1)
check(f.Farm.PutBack==nil,"a place where you never were is a new round, not a punishment")
f=setup(far); f.Run(2); local spot=f.Root.CFrame; f.Run(1); f.Root.CFrame=spot; f.Run(.2); f.Fast=0; f.Run(1)
check(f.Farm.PutBack==1 and math.abs(f.Fast-PACE*.8)<.5,("sliding it goes on with %.0f instead of 27"):format(f.Fast))
for _=1,12 do local was=f.Root.CFrame; f.Run(.6); f.Root.CFrame=was; f.Run(.1) end; f.Fast=0; f.Run(1)
check(f.Fast>=PACE*.4-.5 and f.Fast<PACE*.45,("and never slower than %.0f"):format(PACE*.4))
print(("Coin autofarm tests passed: %d"):format(count))
