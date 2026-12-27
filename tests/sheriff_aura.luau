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
local State={Running=true,Config={SheriffAura=false,TargetSideShot=false},WeaponHandlers={[gun]=record},GunReload=2.35,
    NearestOpponent=function(kind) return kind=="Gun" and murderer or nil end}
local function sendGun(r,target,strict,screen,direct) table.insert(shots,{Target=target,Strict=strict,Direct=direct,At=now}); r.LastGun=now end
local RunService,connect={},function() end
local function syncWeapons() end
-- INSERT_AURA
local count=0
local function check(ok,description) assert(ok,description); count+=1; print("PASS: "..description) end
local function run(seconds) for _=1,math.floor(seconds*60) do now+=1/60; State.StepSheriffAura() end end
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
hum.Health=100; State.Config.SheriffAura=false; run(3); check(#shots==3 and State.SheriffAura.Status=="Off","the key stops it")
print(("Sheriff aura tests passed: %d"):format(count))
