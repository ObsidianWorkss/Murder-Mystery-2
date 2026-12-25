-- Runs the production follow-up logic on a clock of its own.
local now,threads=0,{}
local os={clock=function() return now end}
local task={
    spawn=function(run) table.insert(threads,{Thread=coroutine.create(run),At=now}) end,
    wait=function(seconds) coroutine.yield(seconds or 0) end,
}
local function advance(seconds,each)
    local finish=now+seconds
    while now<finish do
        if each then each() end
        for index=#threads,1,-1 do
            local entry=threads[index]
            if entry.At<=now then
                local ok,wait=coroutine.resume(entry.Thread)
                assert(ok,wait)
                if coroutine.status(entry.Thread)=="dead" then table.remove(threads,index) else entry.At=now+wait end
            end
        end
        now+=.01
    end
end
local count=0
local function check(ok,description) assert(ok,description); count+=1; print("PASS: "..description) end
local State,sent,holding,target,clear
local function ready() return holding end
local function alive(p) return p.Alive end
local function sendGun(record,_,strict,screen,direct)
    assert(strict==true and screen==false and direct==State.Config.TargetSideShot,"only magic bullet lets a follow-up through walls")
    if not clear then return false end
    State.Stats.GunRequests+=1; table.insert(sent,now); record.LastGun=now
    return true
end
local function startThrow(record,_,strict,canRelease,direct)
    assert(strict==true and direct==State.Config.KnifeTargetSideShot,"only magic throw lets a follow-up through walls")
    if not clear then return false end
    record.Charging=true
    task.spawn(function()
        task.wait(1)
        record.Charging=false
        if canRelease() then State.Stats.KnifeRequests+=1; table.insert(sent,now) end
    end)
    return true
end
State={GunReload=GUN_WAIT}
-- INSERT_FOLLOW_UP
local magic=false
local function start(kind,on)
    now,threads,sent,holding,clear=0,{},{},true,true
    target={Alive=true,Character={}}
    State.Config={FollowUpShots=on~=false,TargetSideShot=magic,KnifeTargetSideShot=magic}
    State.Stats={GunRequests=1,KnifeRequests=1}
    local item={Enabled=true}
    function item:GetAttribute() return 1 end
    local record={Kind=kind,Item=item,LastGun=0}
    State.FollowUp(record,target)
    return record
end
local record=start("Knife"); advance(15)
check(#sent==2 and record.FollowUp==nil,"a target that keeps dodging gets two more throws and no third")
check(sent[1]>=1.9 and sent[2]-sent[1]>=1.9,"throws stay behind the server's cooldown")
check(sent[1]<=2.3,"and go out as soon as it is over")
start("Gun"); advance(15)
check(#sent==2 and sent[1]>=GUN_WAIT and sent[2]-sent[1]>=GUN_WAIT,"gun follow-ups wait for the reload")
start("Knife"); advance(.3); target.Alive=false; advance(15)
check(#sent==0,"a target that was hit is left alone")
start("Knife"); advance(1.5); target.Alive=false; advance(15)
check(#sent==0,"dying while the knife is raised stops the throw")
start("Knife"); advance(.3); target.Character={}; advance(15)
check(#sent==0,"a respawned target is not chased")
start("Knife"); advance(.3); holding=false; advance(15)
check(#sent==0,"putting the weapon away stops it")
record=start("Knife"); advance(1.5); record.FollowUp=nil; advance(15)
check(#sent==0,"a stab stops it")
start("Knife"); clear=false; advance(15)
check(#sent==0 and #threads==0,"a target behind cover is given up after a moment")
record=start("Knife"); advance(.5); local other={Alive=true,Character={}}
State.FollowUp(record,other); target.Alive=false; advance(15)
check(#sent==2,"a throw at somebody else moves the follow-up to them")
start("Knife",false); advance(15)
check(#sent==0,"switched off, nothing is sent by itself")
magic=true
start("Knife"); advance(15); local knives=#sent
start("Gun"); advance(15)
check(knives==2 and #sent==2,"the same with magic on")
print(("follow-up: %d checks passed"):format(count))
