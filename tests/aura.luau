-- Kill aura, Kill all and the contact sender, extracted from main.lua. Every remote here is a local mock.
local passed=0
local function check(ok,message) assert(ok,message); passed+=1; print("PASS: "..message) end
local vectorMeta={}
local function vec(x) return setmetatable({X=x},vectorMeta) end
vectorMeta.__sub=function(a,b) return vec(a.X-b.X) end
vectorMeta.__index=function(v,k) if k=="Magnitude" then return math.abs(v.X) end end
-- INSERT_AURA

local function fixture()
    local f={Now=10,Callbacks={},Contacts={},Swings=0,EquipCount=0}
    local os={clock=function() return f.Now end}
    local function node(name,class,parent)
        local n={Name=name,ClassName=class,Parent=parent}
        function n:IsA(kind) return self.ClassName==kind end
        function n:FindFirstChild(key) return self[key] end
        function n:FindFirstChildOfClass(kind) return kind=="Humanoid" and self.Humanoid or nil end
        function n:GetAttribute(key) return self[key] end
        return n
    end
    function f.Character(x)
        local char=node("Character","Model")
        char.Humanoid={Health=100}
        for _,name in ipairs({"HumanoidRootPart","UpperTorso"}) do
            char[name]=node(name,"BasePart",char); char[name].Position=vec(x)
        end
        return char
    end
    function f.Add(name,id,x,role)
        local p={Name=name,UserId=id,Character=f.Character(x),Role=role or "Innocent",Alive=true}
        table.insert(f.Players,p); return p
    end
    f.Players={}
    local player=f.Add("Own",1,0,"Murderer")
    local knife=node("Knife","Tool",player.Character); knife.Enabled=true; knife.ThrowSpeed=1
    knife.Events=node("Events","Folder",knife)
    knife.Events.HandleTouched=node("HandleTouched","RemoteEvent",knife.Events)
    function knife.Events.HandleTouched:FireServer(part)
        if f.FailPart==part then error("send failed") end
        table.insert(f.Contacts,part)
    end
    knife.Events.KnifeStabbed=node("KnifeStabbed","RemoteEvent",knife.Events)
    function knife.Events.KnifeStabbed:FireServer() f.Swings+=1 end
    local record={Item=knife,LastStab=-math.huge,LastThrow=-math.huge,ThrowToken=0}
    local State={Running=true,Config={AuraEquipKnife=true,InvisibleKnife=true,KillAuraRange=1000},WeaponHandlers={[knife]=record},
        Stats={StabRequests=0,StabContactReports=0},IsPlayerExcluded=function(p) return p.Excluded==true end}
    local function ready(r) return r.Item.Parent==player.Character end
    local function stabKnife(r) r.LastStab=f.Now; r.ThrowToken+=1; f.Swings+=1; State.Stats.StabRequests+=1; return true end
    -- INSERT_CONTACT
    local heartbeat={}
    f.RoundEnd={}
    f.Equipped=true
    f.Aura=installKillAura({State=State,Player=player,Players={GetPlayers=function() return f.Players end},
        RunService={Heartbeat=heartbeat},RoundEnd=f.RoundEnd,Clock=function() return f.Now end,
        Connect=function(signal,callback) f.Callbacks[signal]=callback end,
        IsAlive=function(p) return p.Alive and p.Character~=nil and p.Character.Humanoid.Health>0 end,
        EquippedWeapon=function() if f.Equipped then return knife,"Knife" end end,
        CanUseWeapon=function() return player.Role=="Murderer" end,
        IsTarget=function(_,p) return p.Role~=player.Role end,
        TeamRound=function() return f.Teams==true end,Notify=function(message) f.Notice=message end,
        IsEliminated=function(p) return p.ServerDead==true end,
        EquipKnife=function() f.EquipCount+=1; if not f.EquipFail then f.Equipped=true; knife.Parent=player.Character end end,
        Contact=auraContact})
    function f.Step(dt) f.Now+=dt or .11; f.Callbacks[heartbeat](dt or .11) end
    f.Player,f.Knife,f.Record,f.State=player,knife,record,State
    return f
end

do
    local f=fixture()
    local near,far,other=f.Add("Near",2,5),f.Add("Far",3,661),f.Add("Mate",4,8,"Murderer")
    f.Step(); check(#f.Contacts==0,"nothing happens while the aura is off")
    check(f.State.SetKillAura(true) and f.Aura.Enabled and f.State.Config.KillAura,"the aura can be switched on")
    local place=f.Player.Character.HumanoidRootPart.Position
    f.Step()
    check(#f.Contacts==2 and f.Contacts[1]==near.Character.UpperTorso and f.Contacts[2]==far.Character.UpperTorso,
        "everyone in range is stabbed in the same moment, nearest first")
    check(f.Player.Character.HumanoidRootPart.Position==place,"you stay where you are")
    check(f.Swings==1 and f.State.Stats.StabContactReports==2,"one swing goes along with all contacts")
    f.Step(); check(#f.Contacts==2,"nobody is reported again before the server could answer")
    f.Step(.4); check(#f.Contacts==4 and f.Swings==1,"survivors are stabbed again without waiting for the swing cooldown")
    near.Character.Humanoid.Health=0; f.Step(.4)
    check(f.Aura.Kills==1 and #f.Contacts==5,"a player the server took out counts as a kill and is left alone")
    far.ServerDead=true; f.Step()
    check(f.Aura.Kills==2 and f.Aura.Status=="Nobody in range","with nobody left the aura waits")
    local before=#f.Contacts; f.Step(1)
    check(#f.Contacts==before and other.Character.Humanoid.Health==100,"other murderers are never targets")
    check(f.State.StopKillAura() and not f.Aura.Enabled and not f.State.Config.KillAura,"the aura can be switched off")
end
do
    local f=fixture(); local target=f.Add("Runner",2,20); f.State.SetKillAura(true)
    for i=1,8 do target.Character.HumanoidRootPart.Position=vec(20+i*37%90); f.Step(.41) end
    check(#f.Contacts>=6,"moving does not protect a target")
    local before=#f.Contacts; for _=1,4 do f.Step(.41) end
    check(#f.Contacts-before<=1,"somebody the server keeps alive is asked about less often")
    target.Character=f.Character(30); f.Step(.41)
    check(f.Contacts[#f.Contacts]==target.Character.UpperTorso,"a new character is a new target at once")
end
do
    local f=fixture(); local near,far=f.Add("Near",2,5),f.Add("Far",3,200); f.State.SetKillAura(true)
    check(f.State.SetKillAuraRange(50),"the range can be set"); f.Step()
    check(#f.Contacts==1 and f.Contacts[1]==near.Character.UpperTorso,"players outside the chosen range are left alone")
    check(not f.State.SetKillAuraRange(0) and not f.State.SetKillAuraRange(1001) and not f.State.SetKillAuraRange("x"),"impossible ranges are refused")
    f.State.SetKillAuraRange(1000); f.State.PlayerActions={SelectedId=3}
    check(f.State.SetKillAuraTargetMode("Selected player only"),"the aura can be limited to one player"); f.Step(.5)
    check(#f.Contacts==2 and f.Contacts[2]==far.Character.UpperTorso,"only the selected player is stabbed")
    f.State.PlayerActions.SelectedId=nil; f.Step(.5)
    check(#f.Contacts==2,"with nobody selected nobody else is attacked instead")
    check(not f.State.SetKillAuraTargetMode("Everybody"),"an unknown target mode is refused")
    f.State.SetKillAuraTargetMode("All eligible"); near.Excluded=true; far.Alive=false; f.Step(.5)
    check(#f.Contacts==2,"protected and dead players are skipped")
end
do
    local f=fixture(); f.Add("Target",2,5); f.State.SetKillAura(true)
    f.Player.Role="Innocent"; f.Step()
    check(#f.Contacts==0 and f.Aura.Enabled and f.Aura.Status:find("knife",1,true),"the aura waits through rounds without a knife")
    f.Player.Role="Murderer"; f.Player.Alive=false; f.Step(); check(#f.Contacts==0,"and while you are dead")
    f.Player.Alive=true; f.State.Fling={Active=true}; f.Step(); check(#f.Contacts==0,"and while you fling")
    f.State.Fling=nil; f.State.Invis={Active=true}; f.State.Config.InvisibleKnife=false; f.Step()
    check(#f.Contacts==0,"and while invisible if the knife is off there")
    f.State.Config.InvisibleKnife=true; f.Step(); check(#f.Contacts==1,"it works while invisible")
end
do
    local f=fixture(); f.Add("Target",2,5); f.Equipped=false; f.EquipFail=true; f.State.SetKillAura(true)
    f.Step(); f.Step(); check(f.EquipCount==1 and #f.Contacts==0,"a failed equip is not repeated every frame")
    f.EquipFail=false; f.Step(.5); check(f.EquipCount==2 and #f.Contacts==1,"the knife is taken out by itself")
    f.Equipped=false; f.State.Config.AuraEquipKnife=false; f.Step(1); check(f.EquipCount==2,"unless that is switched off")
end
do
    local f=fixture(); f.Add("Target",2,5); f.State.SetKillAura(true)
    f.Record.Charging=true; f.Step(); check(#f.Contacts==1 and f.Swings==0 and f.Record.ThrowToken==0,"a throw you are charging is not cancelled")
    f.Record.Charging=false; f.Record.LastThrow=f.Now; f.Step(.5); check(#f.Contacts==2 and f.Swings==0,"no swing during the throw cooldown")
    f=fixture(); f.Add("Target",2,5); f.State.WeaponHandlers[f.Knife]=nil; f.State.SetKillAura(true)
    f.Step(); f.Step(.45); check(#f.Contacts==2 and f.Swings==1,"it works with the game's own knife script too")
    f=fixture(); f.Add("A",2,5); local b=f.Add("B",3,6); f.Add("C",4,7); f.FailPart=b.Character.UpperTorso; f.State.SetKillAura(true); f.Step()
    check(#f.Contacts==1 and f.Aura.Status:find("send failed",1,true) and f.Aura.Enabled,"a failed contact is reported")
end
do
    local f=fixture(); f.State.SetKillAuraRange(20)
    check(not f.State.StartKillAll(),"Kill all needs somebody to kill")
    local a,b=f.Add("A",2,5),f.Add("B",3,900)
    check(f.State.StartKillAll() and f.State.KillAll.Active and f.State.KillAll.Total==2,"Kill all starts without the aura")
    check(select(1,f.State.StartKillAll()),"pressing it twice is harmless"); f.Step()
    check(#f.Contacts==2,"it ignores the aura range")
    a.ServerDead,b.ServerDead=true,true; f.Step()
    check(not f.State.KillAll.Active and f.State.KillAll.Status=="Kill all: 2 of 2 killed","it ends when everyone is out")
    local before=#f.Contacts; f.Add("Late",4,5); f.Step(1); check(#f.Contacts==before,"and attacks nobody afterwards")
    f=fixture(); f.Add("Shielded",2,5); f.State.StartKillAll(); for _=1,20 do f.Step(.5) end
    check(not f.State.KillAll.Active and f.State.KillAll.Status=="Kill all: 0 of 1 killed","it gives up after 8 seconds and says so")
    f.State.StartKillAll(); f.Player.Role="Innocent"; f.Step(); check(not f.State.KillAll.Active,"it stops when you lose the knife")
    check(not f.State.StartKillAll(),"it refuses without the knife")
    f=fixture(); f.Add("Target",2,5); f.State.StartKillAll(); f.Callbacks[f.RoundEnd](); check(not f.State.KillAll.Active,"it stops at the end of the round")
    f=fixture(); f.Add("Target",2,5); f.State.SetKillAura(true); f.State.StartKillAll(); f.State.StopKillAura("Emergency stop"); f.Step()
    check(#f.Contacts==0 and f.State.KillAll.Status=="Emergency stop","stopping the aura stops Kill all")
    check(f.State.GetCombatResults().Text:find("Kill aura: 0 contacts",1,true),"the results page counts contacts and kills")
end
do
    -- The end of the slider is no limit: people thrown far off the map or waiting in a distant lobby are reached too.
    local f=fixture(); local far=f.Add("Far",2,250000); f.State.SetKillAura(true); f.Step()
    check(#f.Contacts==1 and f.Contacts[1]==far.Character.UpperTorso,"the full range has no limit")
    f=fixture(); f.Add("Outside",2,1000); f.State.SetKillAuraRange(999); f.State.SetKillAura(true); f.Step()
    check(#f.Contacts==0,"anything below it is a real limit")
    f=fixture(); f.Teams=true; f.Add("Far",2,250000); f.State.SetKillAura(true); f.Step(); check(#f.Contacts==0,"a team round keeps its short range")
    f.State.SetTeamAuraRange(1000); f.Step(); check(#f.Contacts==1,"until its own slider is at the end")
end
do
    -- Snowball Fight and other team rounds: everybody has a knife, so the aura must not end the round by itself.
    local f=fixture(); f.Player.Role="Murderer"; local near,far=f.Add("Near",2,20),f.Add("Far",3,400)
    f.State.SetKillAura(true); f.Step(); check(#f.Contacts==2,"a normal round keeps the full range")
    f.Step(10); f.Teams=true; local before=#f.Contacts; f.Step()
    check(#f.Contacts==before and not f.Aura.Enabled and f.Notice==f.Aura.Status,"an aura left on goes off when a team round starts, and says so")
    f.Step(1); check(#f.Contacts==before,"and nobody is attacked after that")
    f.State.SetKillAura(true); f.Step()
    check(f.Aura.Enabled and #f.Contacts==before+1 and f.Contacts[#f.Contacts]==near.Character.UpperTorso,"switched on during the round it only reaches people close by")
    for _=1,60 do f.Step(.2) end
    check(f.Aura.Enabled,"and it stays on until you switch it off")
    for i=before+1,#f.Contacts do check(f.Contacts[i]~=far.Character.UpperTorso,"nobody across the map is touched") end
    check(f.State.SetTeamAuraRange(500),"the team range can be set"); f.Step(3)
    check(f.Contacts[#f.Contacts]==far.Character.UpperTorso,"and then reaches further")
    check(not f.State.SetTeamAuraRange(0) and not f.State.SetTeamAuraRange(1001) and f.State.Config.KillAuraRange==1000,"the normal range is separate")
    f.Teams=false; f.Step(20); f.Step(); check(f.Aura.Enabled,"a normal round after it changes nothing")
    f=fixture(); f.Teams=true; f.Add("A",2,20); f.Add("B",3,400); f.Step(); check(#f.Contacts==0,"a team round alone starts nothing")
    f.State.StartKillAll(); f.Step(); check(#f.Contacts==2 and f.State.KillAll.Active,"Kill all still reaches everyone when you press it")
end
print(passed.." aura assertions passed")
