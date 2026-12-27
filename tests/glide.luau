local V={}
local function new(x,y,z) return setmetatable({X=x,Y=y,Z=z},V) end
V.__sub=function(a,b) return new(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
V.__div=function(a,b) return new(a.X/b,a.Y/b,a.Z/b) end
V.__index=function(a,k) if k=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end end
local Vector3={new=new}
local now=100
local os={clock=function() return now end}
local target,State={},{ShotTrails={}}
local Players={GetPlayerFromCharacter=function(_,character) return character and character.Owner end}
-- INSERT_GLIDE
local count=0
local function check(ok,description) assert(ok,description); count+=1; print("PASS: "..description) end
-- `place(t)` is where they are at time t. The trail holds one entry every 1/30 s, like the script's own.
local function seen(place,reported)
    local root={Parent={Owner=target},AssemblyLinearVelocity=reported or new(0,0,0),Position=place(now)}
    local trail={Root=root}
    for index=30,1,-1 do table.insert(trail,{At=now-index/30,Position=place(now-index/30)}) end
    State.ShotTrails[target]=trail
    return State.GlideVelocity(root),root
end
-- Moves 20 studs/s in pulses: fast for half of every .1 s, still for the other half.
local function pulses(t) local step=math.floor(t/.1); return new(step*2+math.min(1,(t/.1-step)*2)*2,3,0) end
for offset=0,9 do
    now=100+offset*.013
    local velocity=seen(pulses)
    check(velocity and math.abs(velocity.X-20)<6 and math.abs(velocity.Z)<.01,
        ("a body gliding in pulses gets its real speed (%.1f of 20)"):format(velocity and velocity.X or 0))
end
now=100
check(seen(pulses,new(16,0,0))==nil,"a reported speed is left to the normal prediction")
check(seen(function() return new(0,3,0) end)==nil,"somebody standing still stays standing still")
check(seen(function(t) return new(math.min(t,99.85)*20,3,0) end)==nil,"somebody who just stopped is not led")
check(seen(function(t) return new(t>99.9 and 500 or 0,3,0) end)==nil,"a teleport is not a speed")
local fast=seen(function(t) return new(t*90,3,0) end)
check(fast and math.abs(fast.X-90)<1,"steady flight at 90 studs/s is led")
check(seen(function(t) return new(math.floor(t/.15)*14,3,0) end)==nil,"hops of 14 studs are not led, aim stays on the body")
local still=seen(function() return new(0,3,0) end,new(5000,0,0))
check(still and still.Magnitude==0,"a faked speed on a still body counts as standing")
local walker=seen(function(t) return new(t*16,3,0) end,new(0,0,900))
check(walker and math.abs(walker.X-16)<.5 and math.abs(walker.Z)<.01,"a faked speed is replaced by the real travel")
check(seen(function(t) return new(t*16,3,0) end,new(0,-120,0))==nil,"a fast fall is not a faked speed")
local up=seen(function(t) return new(t*10,t*12,0) end)
check(up and math.abs(up.Y-12)<.5,"gliding upwards counts too")
local _,root=seen(pulses); State.ShotTrails[target].Root={}
check(State.GlideVelocity(root)==nil,"an old body's trail is never used")
State.ShotTrails[target]=nil
check(State.GlideVelocity(root)==nil,"without a trail nothing is guessed")
print(("Glide tests passed: %d"):format(count))
