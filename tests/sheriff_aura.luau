local now=10
local os={clock=function() return now end}
local shots={}
local gun={Name="Gun",Enabled=true}
local bag={}
local char,hum={},{Health=100}
local held
function hum:EquipTool(item) item.Parent=char; held=item end
function char:FindFirstChildOfClass() return hum end
function char:FindFirstChild(name) return gun.Parent==char and name=="Gun" and gun or nil end
function bag:FindFirstChild(name) return gun.Parent==bag and name=="Gun" and gun or nil end
local player={Character=char,FindFirstChildOfClass=function() return bag end}
local record={LastGun=0}
local murderer={Name="Murderer"}
local State={Running=true,Stats={GunTargetHits=0,GunMisses=0},Config={SheriffAura=false,TargetSideShot=false},WeaponHandlers={[gun]=record},GunReload=2.35,
    NearestOpponent=function(kind) return kind=="Gun" and murderer or nil end}
-- The stub server answers a shot after .2 s, unless the fight has not started or its own reload is running.
local opens,accepted,broken=0,{},false
local answerAt={}
local function sendGun(r,target,strict,screen,direct)
    if broken then error("aim failed") end
    if not gun.Enabled and State.EarlyGun~=r then return false end
    if now-r.LastGun<State.GunReload then return false end
    table.insert(shots,{Target=target,Strict=strict,Direct=direct,At=now}); r.LastGun=now
    if now>=opens and now-(accepted[#accepted] or -math.huge)>=2.3 then table.insert(accepted,now); table.insert(answerAt,now+.2) end
    return true
end
local RunService,connect={},function() end
local function syncWeapons() end
-- INSERT_AURA
local count=0
local function check(ok,description) assert(ok,description); count+=1; print("PASS: "..description) end
local function run(seconds) for _=1,math.floor(seconds*60) do
    now+=1/60
    if answerAt[1] and now>=answerAt[1] then table.remove(answerAt,1); State.Stats.GunMisses+=1 end
    State.StepSheriffAura()
end end
gun.Parent=bag; run(1)
check(#shots==0 and held==nil,"switched off nothing is drawn or fired")
State.Config.SheriffAura=true; local start=now; run(.3)
check(held==gun and #shots==1 and shots[1].Target==murderer and shots[1].At-start<.1,"it draws the gun and shoots the murderer at once")
check(shots[1].Strict and shots[1].Direct==true and State.Config.TargetSideShot,"magic bullet comes on with it")
run(2); check(#shots==1,"it never fires into the reload")
run(.5); check(#shots==2,"it fires again as soon as the gun is ready")
State.Config.TargetSideShot=false; run(2.5)
check(#shots==3 and shots[3].Direct==false,"with P off again walls count")
murderer=nil; run(3); check(#shots==3,"without a target it does not fire")
murderer={Name="Murderer"}; gun.Parent=nil; run(1); check(#shots==3 and State.SheriffAura.Status=="On, waiting for a gun","without a gun it waits")
gun.Parent=char; hum.Health=0; run(1); check(#shots==3,"dead players do not fire")
hum.Health=100
local function round(unlock)
    gun={Name="Gun",Enabled=true,Parent=char}; record={LastGun=-math.huge}; State.WeaponHandlers[gun]=record
    table.clear(shots); table.clear(accepted); opens=now+unlock
    return now
end
local begun=round(12); run(16)
check(accepted[1]-begun-12<.45,("the first shot the server accepts leaves %.2f s after the fight starts"):format(accepted[1]-begun-12))
check(#accepted==2 and accepted[2]-accepted[1]<2.45 and shots[#shots].At==accepted[2],"after an answer it goes back to the normal reload")
begun=round(1); gun.Enabled=false; run(3)
check(#accepted==1 and State.EarlyGun==nil,"a gun the game still shows as locked is tried too, by the aura only")
gun.Enabled=true; begun=round(1e9); run(40)
check(#shots>=48 and #shots<=62,("a server that never answers gets %d shots in 40 s, not a flood"):format(#shots))
round(0); broken=true
local failed=pcall(run,.2)
check(not failed and State.EarlyGun==nil and State.Config.SheriffAura==false and State.SheriffAura.Status:find("aim failed",1,true)~=nil,
    "an error stops it and shows why")
broken=false; State.Config.SheriffAura=true; round(0); run(.1); check(#shots==1,"and it can be switched on again")
table.clear(shots); for _=1,3 do table.insert(shots,{}) end
State.Config.SheriffAura=false; run(3); check(#shots==3 and State.SheriffAura.Status=="Off","the key stops it")
print(("Sheriff aura tests passed: %d"):format(count))
