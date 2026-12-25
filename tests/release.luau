local passed=0
local function check(value,message)
    assert(value,message); passed+=1; print("PASS: "..message)
end
do
    local State={Version="1.0.0-rc.1",Build="test",ReleaseChannel="Release candidate",Running=true,
        Config={Aim=true,ExcludedPlayers={SecretPlayer=true}},Stats={GunRequests=2,StabSweepErrors=4,WeaponRestoreFailures=2,SecretKey="do not include"},
        WeaponHandlers={[{}]={}},Connections={{Connected=true},{Connected=false},{}},PendingGun={{}},
        Performance={Selections=5,TargetName="do not include"},Target="PrivatePlayer"}
    local Players={GetPlayers=function() return {{},{}} end}
    local encoded
    local game={PlaceId=142823291,PlaceVersion=1,GetService=function()
        return {JSONEncode=function(_,value) encoded=value; return "encoded-report" end}
    end}
    local setclipboard,toclipboard,firetouchinterest,readfile,isfile,writefile,makefolder,isfolder
    -- INSERT_SUPPORT
    local report=State.GetSupportSnapshot()
    check(report.Version==State.Version and report.Players==2,"support report identifies version and counts")
    check(report.WeaponHandlers==1 and report.Connections==2 and report.PendingShots==1,"support resource counts are accurate")
    check(report.Settings.Aim and not report.Settings.KillAura,"support settings are explicit booleans")
    check(report.Target==nil and report.Settings.ExcludedPlayers==nil and report.Stats.SecretKey==nil
        and report.Performance.TargetName==nil,"support report excludes identity and arbitrary secret fields")
    check(report.Stats.StabSweepErrors==4,"support reports aggregate blade-scan failures without raw error data")
    check(report.Stats.WeaponRestoreFailures==2,
        "support report counts dead-tool restore failures without exposing weapon or player identifiers")
    check(not report.Capabilities.Clipboard and not report.Capabilities.FileWrite,"missing optional capabilities are reported")
    toclipboard=function() end; readfile=function() end; isfile=function() end
    report=State.GetSupportSnapshot()
    check(report.Capabilities.Clipboard and report.Capabilities.FileRead,"fallback clipboard and file capabilities are detected")
    check(State.GetSupportReport()=="encoded-report" and encoded.Version==State.Version,"support report serializes the bounded snapshot")
    State.KillAll={Active=true,Targets={"PrivatePlayer"}}
    report=State.GetSupportSnapshot()
    check(report.Settings.KillAll==true and report.KillAll==nil,"support reports Kill all activity without leaking its target queue")
    State.Triggerbot={Status="PrivatePlayer injected internal error",AimChecks=27,KnifeChecks=10,
        SkippedGunChecks=180,SkippedKnifeChecks=42,NilGunChecks=5,Shots=3,Stabs=2,
        VirtualHitboxAcquisitions=2,
        LastAimCheck={Sent=false,Message="PrivatePlayer"}}
    State.Config.Triggerbot=true
    report=State.GetSupportSnapshot()
    check(report.Triggerbot and report.Triggerbot.GunChecks==27 and report.Triggerbot.KnifeChecks==10
        and report.Triggerbot.GunChecksAvoided==180 and report.Triggerbot.KnifeChecksAvoided==42
        and report.Triggerbot.GunRequests==3 and report.Triggerbot.KnifeStabRequests==2
        and report.Triggerbot.GunNoDecisionChecks==5
        and report.Triggerbot.VirtualHitboxAcquisitions==2
        and report.Triggerbot.GunEnabled and not report.Triggerbot.KnifeEnabled,
        "support report provides bounded triggerbot diagnostics for rejected and sent checks")
    check(report.Triggerbot.Status==nil and report.Triggerbot.LastAimCheck==nil,
        "triggerbot report omits user names and raw internal errors")
end
do
    local mode,executions="success",0
    local game={HttpGet=function()
        if mode=="network" then error("mock network failure") end
        return mode=="html" and "<html>error</html>" or "local createLibrary = function() end"
    end}
    local loadstring=function(source,name)
        assert(name=="@MM2Universal" and type(source)=="string")
        if mode=="syntax" then return nil,"mock syntax error" end
        return function()
            executions+=1
            if mode=="startup" then error("mock startup error") end
            if mode=="no-key" then return nil end
            return "loaded"
        end
    end
    local function boot()
        -- INSERT_LOADER
    end
    check(boot()=="loaded" and executions==1,"loader executes a successful download once")
    for _,case in ipairs({{"network","download failed"},{"html","not the expected script"},
        {"syntax","compilation failed"},{"startup","startup failed"},
        {"no-key","access-key dialog may have been closed"}}) do
        mode=case[1]
        local ok,message=pcall(boot)
        check(not ok and tostring(message):find(case[2],1,true)~=nil,"loader reports "..case[1].." failure")
    end
    check(executions==3,"network, invalid response and syntax failures never execute the script")
    loadstring=nil
    local ok,message=pcall(boot)
    check(not ok and tostring(message):find("does not provide loadstring",1,true)~=nil,"loader reports unsupported environment")
end
do
    -- Role reveal: a fake Send records messages, so nothing reaches a real chat.
    local now=100
    local me,killer,cop,hero,lobbyKiller={Name="Me"},{Name="Killer"},{Name="Cop"},{Name="Hero"},{Name="OldKiller"}
    -- roles holds the round data role; RoleFor folds it the way the script's roleFor does.
    local roles={[me]="Innocent",[killer]="Murderer",[cop]="Sheriff",[hero]="Innocent",[lobbyKiller]="Murderer"}
    local inRound={[me]=true,[killer]=true,[cop]=true,[hero]=true,[lobbyKiller]=false}
    local guns,excluded,sent,sendResult={},{},{},{true}
    local State={IsPlayerExcluded=function(p) return excluded[p]==true end}
    local C={State=State,Player=me,Clock=function() return now end,
        Players={GetPlayers=function() return {me,lobbyKiller,cop,hero,killer} end},
        RawRole=function(p) return roles[p] end,HasGun=function(p) return guns[p]==true end,
        RoleFor=function(p)
            local role=roles[p]
            if role=="Murderer" then return "Murderer" end
            if guns[p] or role=="Sheriff" or role=="Hero" then return "Sheriff" end
            return role or "Unknown"
        end,
        InRound=function(p) return inRound[p]==true end,
        ViewerInRound=function() return false end,
        Send=function(message) table.insert(sent,message); return table.unpack(sendResult) end}
    -- INSERT_REVEAL
    installRoleReveal(C)
    local both="🔪 Murderer: @Killer • 🔫 Sheriff: @Cop"
    check(State.GetRoleReveal()==both,"reveal names the round murderer and sheriff")
    inRound[cop]=false
    check(State.GetRoleReveal()=="🔪 Murderer: @Killer • 💀 Sheriff: dead","reveal reports a dead sheriff")
    roles[hero],guns[hero]="Hero",true
    check(State.GetRoleReveal()=="🔪 Murderer: @Killer • 💀 Sheriff: dead • 🦸 Hero: @Hero","reveal names the hero after the sheriff dies")
    roles[hero]="Innocent"
    check(State.GetRoleReveal()=="🔪 Murderer: @Killer • 💀 Sheriff: dead • 🦸 Hero: @Hero","a gun holder counts as hero before round data updates")
    excluded[hero]=true
    check(State.GetRoleReveal()=="🔪 Murderer: @Killer • 💀 Sheriff: dead","reveal omits a protected hero")
    excluded[hero],guns[hero],roles[hero]=nil,nil,"Innocent"
    roles[me],guns[me]="Hero",true
    check(State.GetRoleReveal()=="🔪 Murderer: @Killer • 💀 Sheriff: dead","reveal never names you as hero")
    roles[me],guns[me]="Innocent",nil
    inRound[cop],roles[cop],guns[cop]=true,nil,true
    check(State.GetRoleReveal()==both,"without round data the gun holder counts as sheriff")
    roles[cop],guns[cop]="Innocent",nil; roles[me]="Sheriff"
    check(State.GetRoleReveal()=="🔪 Murderer: @Killer","reveal never names you as sheriff")
    roles[me],roles[killer]="Murderer","Innocent"
    local message,reason=State.GetRoleReveal()
    check(message==nil and reason=="You are the murderer","reveal refuses when you are the murderer")
    roles[me],roles[killer],roles[cop]="Innocent","Murderer","Sheriff"
    excluded[killer]=true
    message,reason=State.GetRoleReveal()
    check(message==nil and reason=="The murderer is protected","reveal skips a protected murderer")
    excluded[killer],excluded[cop]=nil,true
    check(State.GetRoleReveal()=="🔪 Murderer: @Killer","reveal omits a protected sheriff")
    excluded[cop]=nil; inRound[killer]=false
    message,reason=State.GetRoleReveal()
    check(message==nil and reason=="Murderer not known yet","lobby leftovers are not revealed as murderer")
    inRound[killer],inRound[me]=true,false
    message,reason=State.GetRoleReveal()
    check(message==nil and reason=="Available during a round","reveal waits for a round")
    inRound[me]=true
    check(#sent==0,"previews never send a chat message")
    local ok,result=State.RevealRolesInChat()
    check(ok and #sent==1 and sent[1]==both and result:find("Sent",1,true),"reveal sends one message")
    now+=1
    ok,result=State.RevealRolesInChat()
    check(not ok and #sent==1 and result=="Wait 3 s","reveal cooldown blocks repeat messages")
    now+=4; sendResult={false,"Chat send failed: mock"}
    ok,result=State.RevealRolesInChat()
    check(not ok and result=="Chat send failed: mock" and State.RoleReveal.Sent==1,"failed send is reported and not counted")
    sendResult={true}
    ok=State.RevealRolesInChat()
    check(ok and #sent==3 and State.RoleReveal.Sent==2,"a failed send does not start the cooldown")
    C.Mode=function() return "Infection" end
    C.Groups=function() return "Zombie","Survivor" end
    roles[me],roles[killer],roles[cop],roles[hero]="Survivor","Zombie","Survivor","Survivor"
    check(State.GetRoleReveal()=="Zombie: @Killer • Survivor: @Cop, @Hero","event role preview uses team labels and omits the local player")
    excluded[killer]=true
    check(State.GetRoleReveal()=="Survivor: @Cop, @Hero","event role preview omits protected accounts")
    check(#sent==3,"event role previews do not post chat")
    C.Groups=function() return nil end
    check(State.GetRoleReveal()==nil,"unsupported mode does not post guessed roles")
end
do
    -- Movement: a fake character and signals; nothing here touches a real game.
    local now=0
    local vector
    local vectorMeta={__add=function(a,b) return vector(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end,
        __sub=function(a,b) return vector(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end,
        __mul=function(a,k) return vector(a.X*k,a.Y*k,a.Z*k) end,
        __index=function(a,key) if key=="Unit" then return vector(a.X/a.Magnitude,a.Y/a.Magnitude,a.Z/a.Magnitude) end return nil end}
    function vector(x,y,z) return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},vectorMeta) end
    local Vector3={new=vector,zero=vector(0,0,0),yAxis=vector(0,1,0)}
    local CFrame={lookAt=function(position) return {Position=position,LookVector=vector(0,0,-1)} end}
    local Enum={KeyCode={Space="Space",LeftControl="LeftControl",W="W",A="A",S="S",D="D",E="E",Q="Q"},Material={Air="Air",Grass="Grass"},
        HumanoidStateType={Jumping="Jumping"}}
    local workspace={Gravity=196.2}
    local created={}
    local Instance={new=function(class)
        local object={ClassName=class,Parent=nil}
        function object:Destroy() self.Parent=nil; self.Destroyed=true end
        table.insert(created,object)
        return object
    end}
    local function part(collide) return {CanCollide=collide,Parent=true,IsA=function(_,class) return class=="BasePart" end} end
    local head,torso,leg=part(true),part(true),part(false)
    local root=part(true); root.Position=vector(0,5,0); root.CFrame={LookVector=vector(0,0,-1),RightVector=vector(1,0,0),UpVector=vector(0,1,0)}
    local states={}
    local hum={Health=100,Parent=true,WalkSpeed=16,JumpPower=50,JumpHeight=7.2,UseJumpPower=true,PlatformStand=false,
        FloorMaterial="Grass",MoveDirection=vector(0,0,0)}
    function hum:ChangeState(state) table.insert(states,state) end
    local char={hum=hum}
    function char:FindFirstChildOfClass(class) return class=="Humanoid" and hum or nil end
    local knifeInHand=nil
    function char:FindFirstChild(name) return name=="HumanoidRootPart" and root or name=="Knife" and knifeInHand or nil end
    function char:GetChildren() return {head,torso,leg,root} end
    root.Parent=char
    local player={Character=char}
    local keys={}
    local UIS={GetFocusedTextBox=function() return nil end,IsKeyDown=function(_,key) return keys[key]==true end,JumpRequest={}}
    local State={Running=true,Config={WalkSpeed=24,JumpPower=80,FlySpeed=50,SpeedBoost=true,Noclip=true}}
    local connections={}
    local C={State=State,Player=player,UIS=UIS,Clock=function() return now end,
        RunService={Stepped="Stepped",Heartbeat="Heartbeat"},Connect=function(signal,callback) connections[signal]=callback end}
    -- INSERT_MOVEMENT
    installMovement(C)
    local move,cfg=State.Movement,State.Config
    check(not cfg.SpeedBoost and not cfg.Noclip,"movement toggles start off after a reload")
    check(connections.Stepped and connections.Heartbeat and connections[UIS.JumpRequest],"movement hooks physics and jump input")
    cfg.SpeedBoost=true; move.Step()
    check(hum.WalkSpeed==24,"speed boost sets walk speed")
    hum.WalkSpeed=17; move.Step()
    check(hum.WalkSpeed==24,"speed boost holds after the game changes speed")
    cfg.SpeedBoost=false; move.Step()
    check(hum.WalkSpeed==17,"switching speed off restores the game's latest speed")
    hum.WalkSpeed=0; cfg.SpeedBoost=true; move.Step()
    check(hum.WalkSpeed==0,"speed boost never unfreezes a frozen player")
    hum.WalkSpeed=16; move.Step(); cfg.SpeedBoost=false; move.Step()
    cfg.JumpBoost=true; move.Step()
    check(hum.JumpPower==80,"jump boost sets jump power")
    cfg.JumpBoost=false; move.Step()
    check(hum.JumpPower==50,"jump boost restores jump power")
    hum.UseJumpPower=false; cfg.JumpBoost=true; move.Step()
    check(math.abs(hum.JumpHeight-80^2/(2*196.2))<1e-6,"jump boost converts power to height for height-based rigs")
    cfg.JumpBoost=false; move.Step()
    check(hum.JumpHeight==7.2,"jump height is restored")
    cfg.Noclip=true; move.StepNoclip()
    check(not head.CanCollide and not torso.CanCollide and not root.CanCollide,"noclip disables body collisions")
    State.Fling={Active=true}; move.StepNoclip()
    check(head.CanCollide and torso.CanCollide and not leg.CanCollide,"noclip pauses for fling and restores only original collisions")
    State.Fling=nil; move.StepNoclip(); cfg.Noclip=false; move.StepNoclip()
    check(head.CanCollide and root.CanCollide and not leg.CanCollide,"switching noclip off restores collisions")
    cfg.InfiniteJump=true; move.JumpRequested()
    check(#states==0,"infinite jump leaves ground jumps to the game")
    hum.FloorMaterial="Air"; move.JumpRequested(); move.JumpRequested()
    check(#states==1,"infinite jump fires once per press in mid-air")
    now+=.3; move.JumpRequested()
    check(#states==2,"infinite jump repeats after the hold delay")
    cfg.Fly=true; move.Step()
    check(#created==2 and created[1].Parent==root and hum.PlatformStand,"fly attaches movers and stands the humanoid")
    keys.Space=true; move.Step()
    check(created[1].Velocity.Y==50 and created[1].Velocity.X==0 and not move.Status:find("stopped"),"fly climbs at fly speed while Space is held")
    keys.Space=nil; move.Vertical=-1; move.Step()
    check(created[1].Velocity.Y==-50,"fly sinks while the mobile Down button is held")
    move.Vertical=0; hum.Jump=true; move.Step()
    check(created[1].Velocity.Y==50,"holding the jump button rises while flying")
    hum.Jump=false
    local function flown(...)
        for _,name in ipairs({...}) do keys[name]=true end
        move.Step()
        for _,name in ipairs({...}) do keys[name]=nil end
        local v=created[1].Velocity
        return math.round(v.X),math.round(v.Y),math.round(v.Z)
    end
    local function flies(x,y,z,...) local a,b,c=flown(...); return a==x and b==y and c==z end
    check(flies(0,10,-50,"W") and flies(0,-10,50,"S"),"W and S fly along the camera with a slight lift, as in Infinite Yield")
    check(flies(50,0,0,"D") and flies(-50,0,0,"A") and flies(50,10,-50,"W","D"),"strafing is full speed and diagonals add up")
    check(flies(0,20,0,"E") and flies(0,-20,0,"Q"),"E lifts and Q sinks")
    knifeInHand={}
    check(flies(0,0,0,"E"),"E never lifts while a knife is in hand, since it throws")
    knifeInHand=nil
    check(flies(0,0,0),"letting go stops at once")
    check(created[2].CFrame==root.CFrame,"the body points exactly where the camera looks")
    UIS.GetFocusedTextBox=function() return {} end
    check(flies(0,0,0,"W"),"typing never moves you")
    UIS.GetFocusedTextBox=function() return nil end
    move.Vertical=1
    now+=1; move.JumpRequested()
    check(#states==2,"infinite jump stays off while flying")
    State.ReleaseFly()
    check(created[1].Destroyed and created[2].Destroyed and not hum.PlatformStand,"teleports and invisibility can release fly's hold")
    move.Step()
    check(#created==4 and created[3].Parent==root and hum.PlatformStand,"fly resumes on the next frame")
    cfg.SpeedBoost,cfg.Noclip=true,true; move.Step(); move.StepNoclip()
    State.StopMovement()
    check(created[1].Destroyed and created[2].Destroyed and not hum.PlatformStand and move.Vertical==0,
        "stopping movement removes fly movers and releases the Up/Down hold")
    check(not (cfg.SpeedBoost or cfg.JumpBoost or cfg.InfiniteJump or cfg.Noclip or cfg.Fly) and hum.WalkSpeed==16 and head.CanCollide,
        "stopping movement turns every assist off and restores the character")
end
do
    -- X-ray: a fake workspace tree; nothing here touches a real game.
    local now=0
    local function node(class,name,parent,props)
        local n={ClassName=class,Name=name,Parent=parent,Children={}}
        for key,value in pairs(props or {}) do n[key]=value end
        function n:IsA(kind) return self.ClassName==kind or (kind=="BasePart" and (self.ClassName=="Part" or self.ClassName=="MeshPart")) end
        function n:FindFirstChildOfClass(kind) for _,child in ipairs(self.Children) do if child.ClassName==kind then return child end end return nil end
        if parent then table.insert(parent.Children,n) end
        return n
    end
    local function part(name,parent,props)
        local p=node("Part",name,parent,props)
        p.Transparency=p.Transparency or 0
        p.LocalTransparencyModifier=p.LocalTransparencyModifier or 0
        return p
    end
    local world=node("Workspace","Workspace",nil)
    function world:GetDescendants()
        local list={}
        local function walk(n) for _,child in ipairs(n.Children) do table.insert(list,child); walk(child) end end
        walk(self)
        return list
    end
    local map=node("Model","Bank",world)
    local wall,floor=part("Wall",map),part("Floor",map)
    local tinted=part("Window",map,{LocalTransparencyModifier=.2})
    local hidden=part("Barrier",map,{Transparency=1})
    local hero=node("Model","Player1",world); node("Humanoid","Humanoid",hero)
    local body=part("Torso",hero)
    local tool=node("Tool","Knife",hero); local blade=part("Handle",tool)
    local gun=part("GunDrop",world)
    local coins=node("Model","CoinContainer",map); local coin=part("Coin_Server",coins)
    local ours=node("Folder","MM2AssistVisuals",world); local marker=part("Marker",ours)
    local State={Running=true,Config={XRay=false,XRayAmount=60}}
    local connections={}
    local C={State=State,Workspace=world,Clock=function() return now end,Batch=3,
        RunService={Heartbeat="Heartbeat"},Connect=function(signal,callback) connections[signal]=callback end}
    world.DescendantAdded="DescendantAdded"
    -- INSERT_XRAY
    installXRay(C)
    local xray=State.XRay
    check(connections.Heartbeat and connections.DescendantAdded,"x-ray hooks frames and new parts")
    xray.Step()
    check(wall.LocalTransparencyModifier==0 and not xray.Active,"x-ray stays off until switched on")
    State.Config.XRay=true
    xray.Step()
    check(xray.Active and xray.Count()<4,"x-ray spreads a big map across frames")
    for _=1,10 do xray.Step() end
    check(wall.LocalTransparencyModifier==.6 and floor.LocalTransparencyModifier==.6 and tinted.LocalTransparencyModifier==.6,
        "x-ray makes map parts see-through")
    check(hidden.LocalTransparencyModifier==0 and body.LocalTransparencyModifier==0 and blade.LocalTransparencyModifier==0,
        "invisible parts, players and tools stay as they are")
    check(gun.LocalTransparencyModifier==0 and coin.LocalTransparencyModifier==0 and marker.LocalTransparencyModifier==0,
        "the dropped gun, coins and the script's own objects stay solid")
    check(xray.Count()==3,"x-ray tracks only the map parts it changed")
    State.Config.XRayAmount=80; xray.Step()
    check(wall.LocalTransparencyModifier==.6,"strength changes wait for the update interval")
    now+=.3; xray.Step()
    check(wall.LocalTransparencyModifier==.8 and floor.LocalTransparencyModifier==.8,"strength changes reach every tracked part")
    local door=part("Door",map); connections.DescendantAdded(door); xray.Step()
    check(door.LocalTransparencyModifier==.8,"parts that load later become see-through")
    floor.LocalTransparencyModifier=.35
    State.Config.XRay=false; xray.Step()
    check(wall.LocalTransparencyModifier==0 and door.LocalTransparencyModifier==0 and tinted.LocalTransparencyModifier==.2,
        "switching x-ray off restores each part's original value")
    check(floor.LocalTransparencyModifier==.35 and not xray.Active and xray.Count()==0,"x-ray leaves values the game changed")
    State.Config.XRay=true
    for _=1,10 do xray.Step() end
    State.StopXRay()
    check(wall.LocalTransparencyModifier==0 and tinted.LocalTransparencyModifier==.2,"unload restores the map")
end
do
    -- Animation packs: the shipped table covers every movement slot of every pack.
    local State={Config={AnimationPack="Ninja"}}
    -- INSERT_PACKS
    local slots={"idle","walk","run","jump","fall","climb","swim","swimidle"}
    check(#packNames==17 and packNames[1]=="Astronaut" and packNames[17]=="Zombie","seventeen packs are listed in order")
    local complete,owners,shared=true,{},0
    for _,name in ipairs(packNames) do
        local pack=animationPacks[name]
        if #pack.idle~=3 then complete=false end
        for _,slot in ipairs(slots) do
            local ids=pack[slot]
            if type(ids)~="table" or #ids==0 then complete=false end
            for _,id in ipairs(ids or {}) do
                if type(id)~="number" or id<1 or id%1~=0 then complete=false end
                if owners[id] and owners[id]~=name then shared+=1 end
                owners[id]=name
            end
        end
    end
    check(complete,"every pack has three idles and all eight movement slots")
    check(shared==0,"no animation ID is shared between packs")
    local mage=animationPacks.Mage
    check(mage.idle[1]==707742142 and mage.idle[2]==707855907 and mage.idle[3]==885508740 and mage.walk[1]==707897309
        and mage.run[1]==707861613 and mage.jump[1]==707853694 and mage.fall[1]==707829716 and mage.climb[1]==707826056
        and mage.swim[1]==707876443 and mage.swimidle[1]==707894699,"the Mage pack keeps its original IDs")
    check(animationPacks.Levitation.idle[1]==616006778 and animationPacks.Ninja.run[1]==656118852,"popular packs carry their catalog IDs")
    check(State.Config.AnimationPack=="Ninja","a valid saved pack is kept")
    State.Config.AnimationPack="Missing"
    -- INSERT_PACKS
    check(State.Config.AnimationPack=="Mage","an unknown saved pack falls back to Mage")
end
do
    -- Keybinds: fake input objects and setters; nothing here touches a real game.
    local Enum={UserInputType={Keyboard="Keyboard",MouseButton1="MouseButton1"}}
    local focused,mode=nil,"PC"
    local UIS={InputBegan="InputBegan",GetFocusedTextBox=function() return focused end}
    local toasts,tones,forced,refreshed,synced={},{},{},0,0
    local cfg={Aim=true,MagicBullet=true,KillAura=false,ESP=true,XRay=false,Fly=false,Noclip=false,SpeedBoost=false,
        JumpBoost=false,InfiniteJump=false,Invisibility=false,MageAnimations=true,
        Keybinds={Fly="Q",Noclip="W",InfiniteJump="Q",ESP="H",RepairCamera="F10"}}
    local State={Running=true,Config=cfg,MobileUI={MenuOpen=false,Refresh=function() refreshed+=1 end,
        Toast=function(text,tone,force) table.insert(toasts,text); table.insert(tones,tone); table.insert(forced,force) end}}
    State.ReachControl={Enabled=false,Dynamic=true}
    function State.ReachControl.SetEnabled(enabled) State.ReachControl.Enabled=enabled; return true end
    function State.ReachControl.SetDynamic(enabled) State.ReachControl.Dynamic=enabled; return true end
    State.FakeLagWalk={Enabled=false}
    function State.FakeLagWalk.SetEnabled(enabled) State.FakeLagWalk.Enabled=enabled; return true end
    State.SheriffShotDodge={Enabled=false}
    function State.SheriffShotDodge.SetEnabled(enabled) State.SheriffShotDodge.Enabled=enabled; return true end
    function State.SetMagicBullet(enabled) cfg.MagicBullet=enabled end
    local cameraLockEnabled=false
    function State.ToggleGunCameraLock()
        cameraLockEnabled=not cameraLockEnabled
        return true,cameraLockEnabled and "Tracking murderer (camera only, no auto-fire)" or "Camera lock off"
    end
    function State.SetTriggerbot(enabled) cfg.Triggerbot=enabled end
    function State.SetKnifeTriggerbot(enabled) cfg.KnifeTriggerbot=enabled end
    function State.StartKillAll() return false,"Kill all requires a living murderer" end
    function State.StopKillAll() return true,"Kill all stopped" end
    function State.SetKillAura(enabled) if enabled then return false,"Waiting until you are murderer" end cfg.KillAura=false; return true end
    function State.SetInvisibility(enabled) cfg.Invisibility=enabled end
    function State.SetStreamerMode(enabled) cfg.StreamerMode=enabled; return true end
    function State.SetMageAnimations(enabled) cfg.MageAnimations=enabled end
    function State.RevealRolesInChat() return false,"Available during a round" end
    function State.TeleportToArea() return false,"Wait for your living character" end
    function State.FixCamera() error("camera module missing") end
    local connections={}
    local C={State=State,UIS=UIS,Connect=function(signal,callback) connections[signal]=callback end,
        SyncWeapons=function() synced+=1 end,RefreshAim=function() end,UpdateVisuals=function() end,
        InputMode=function() return mode end}
    -- INSERT_KEYBINDS
    installKeybinds(C)
    local keys=State.Keybinds
    local function press(name,processed) return keys.Press({UserInputType="Keyboard",KeyCode={Name=name}},processed) end
    check(connections.InputBegan==keys.Press,"keybinds listen to keyboard input")
    check(cfg.Keybinds.Fly=="Q" and cfg.Keybinds.ESP=="H","saved keybinds are kept")
    check(cfg.Keybinds.Noclip=="None","a saved reserved key is dropped")
    check(cfg.Keybinds.InfiniteJump=="None" and cfg.Keybinds.XRay=="X","a saved duplicate key stays with the earlier action")
    check(cfg.Keybinds.Aim=="F6" and cfg.Keybinds.KillAura=="K" and cfg.Keybinds.RevealRoles=="None","missing keybinds use their defaults")
    check(cfg.Keybinds.DynamicReach=="F9" and cfg.Keybinds.ReachToggle=="F10" and cfg.Keybinds.RepairCamera=="None",
        "F9 and F10 belong to the integrated reach controls; legacy F10 camera binding is migrated")
    check(press("F10")=="Hitbox reach ON" and State.ReachControl.Enabled and tones[#tones]=="on" and forced[#forced]==true,
        "F10 enables reach and forces the hub's native ON toast")
    check(press("F9")=="Dynamic reach OFF" and not State.ReachControl.Dynamic and tones[#tones]=="off" and forced[#forced]==true,
        "F9 disables adaptive reach and forces the hub's native OFF toast")
    check(press("F10")=="Hitbox reach OFF" and not State.ReachControl.Enabled and tones[#tones]=="off",
        "F10 toggles the reach back off without touching H")
    check(cfg.Keybinds.FakeLagWalk=="F2" and press("F2")=="Fake lag walk ON"
        and State.FakeLagWalk.Enabled and tones[#tones]=="on" and forced[#forced]==true,
        "F2 starts fake lag walk and forces the hub's native ON toast")
    check(press("F2")=="Fake lag walk OFF" and not State.FakeLagWalk.Enabled and tones[#tones]=="off",
        "F2 stops fake lag walk and shows the native OFF toast")
    check(cfg.Keybinds.SheriffShotDodge=="F1" and press("F1")=="Sheriff shot dodge ON"
        and State.SheriffShotDodge.Enabled and tones[#tones]=="on" and forced[#forced]==true,
        "F1 enables the optional Sheriff dodge and shows the native ON toast")
    check(press("F1")=="Sheriff shot dodge OFF" and not State.SheriffShotDodge.Enabled
        and tones[#tones]=="off","F1 turns Sheriff dodge off with the native OFF toast")
    check(cfg.Keybinds.GunCameraLock=="Semicolon" and press("Semicolon"):find("Tracking murderer",1,true)
        and cameraLockEnabled,"semicolon key toggles the new camera-only tracking mode")
    check(press("Semicolon")=="Camera lock off" and not cameraLockEnabled,
        "pressing semicolon again releases the camera lock")
    local accepted,bindMessage=State.SetKeybind("GunCameraLock","M")
    check(accepted and cfg.Keybinds.GunCameraLock=="M" and press("M"):find("Tracking murderer",1,true)
        and cameraLockEnabled,"camera lock can be rebound in the Combat keybind section")
    State.SetKeybind("GunCameraLock","Semicolon")
    check(press("M")==nil and cameraLockEnabled,"old camera key stops working after rebinding")
    check(press("Semicolon",true)==nil and cameraLockEnabled,
        "processed typing/game input never toggles the camera lock")
    press("Semicolon")
    refreshed=0
    check(press("Q")=="Fly on" and cfg.Fly and toasts[#toasts]=="Fly on" and tones[#tones]=="on" and refreshed==1,"a keybind toggles its feature and confirms it")
    check(press("Q")=="Fly off" and not cfg.Fly and tones[#tones]=="off","pressing again switches it off")
    check(press("F6")=="Aim assist off" and not cfg.Aim and synced==1,"aim assist keeps its F6 default")
    check(press("Q",true)==nil and not cfg.Fly,"keys the game already handled are ignored")
    focused={}
    check(press("Q")==nil,"keys are ignored while typing")
    focused=nil; State.MobileUI.MenuOpen=true
    check(press("Q")==nil,"keys are ignored while the menu is open")
    check(cfg.Keybinds.StreamerMode=="F4","streamer default is F4")
    check(press("Semicolon")==nil and not cameraLockEnabled,
        "camera lock cannot be switched by hotkeys while the script menu is open")
    check(press("F4")=="Streamer mode on" and cfg.StreamerMode,"streamer escape key remains usable while menu is open")
    focused={}
    check(press("F4")==nil and cfg.StreamerMode,"streamer key respects focused text input")
    focused=nil
    check(press("F4")=="Streamer mode off" and not cfg.StreamerMode,"streamer can be switched off through the open menu")
    State.Streamer={Pending=true}
    check(press("F4")=="Streamer mode off" and not cfg.StreamerMode,"streamer key requests cancellation while a connection is pending")
    State.Streamer=nil
    State.MobileUI.MenuOpen=false; mode="Mobile"
    check(press("Q")==nil,"keybinds are PC only")
    mode="PC"
    check(keys.Press({UserInputType="MouseButton1",KeyCode={Name="Unknown"}})==nil,"mouse clicks never trigger keybinds")
    local ok,message=State.SetKeybind("Noclip","W")
    check(not ok and message=="W is reserved","movement keys cannot be bound")
    ok,message=State.SetKeybind("Noclip","MouseLeftButton")
    check(not ok and cfg.Keybinds.Noclip=="None","mouse buttons cannot be bound")
    ok,message=State.SetKeybind("Noclip","Q")
    check(ok and message=="Q moved from Fly to Noclip" and cfg.Keybinds.Fly=="None" and cfg.Keybinds.Noclip=="Q",
        "binding a used key moves it to the new action")
    ok,message=State.SetKeybind("Noclip","Backspace")
    check(ok and message=="Noclip unbound" and cfg.Keybinds.Noclip=="None","Backspace clears a keybind")
    check(press("K")=="Waiting until you are murderer" and not cfg.KillAura and tones[#tones]=="warn","a refused action shows why as a warning")
    local originalAura=State.SetKillAura
    local closes=0
    State.MobileUI.MenuOpen=true
    State.MobileUI.Window={Close=function()
        closes+=1
        State.MobileUI.MenuOpen=false
    end}
    State.SetKillAura=function(enabled)
        cfg.KillAura=enabled
        return true,enabled and "On  ·  checking knife and nearby targets" or "Off"
    end
    check(press("K",true)=="On  ·  checking knife and nearby targets"
        and cfg.KillAura and closes==1 and not State.MobileUI.MenuOpen,
        "K activates aura and closes the menu while showing the real readiness status")
    focused={}
    check(press("K",true)==nil and cfg.KillAura,
        "typing in a focused box never triggers the aura shortcut")
    focused=nil
    check(press("K")=="Off" and not cfg.KillAura,
        "pressing K again immediately disables Kill Aura")
    State.SetKillAura=originalAura
    local setInvisibility=State.SetInvisibility
    function State.SetInvisibility() cfg.Invisibility=false; return false,"A living, unseated character with its original root is required" end
    check(press("F8")=="A living, unseated character with its original root is required" and tones[#tones]=="warn",
        "refused invisibility shows its reason instead of off")
    State.SetInvisibility=setInvisibility
    State.SetKeybind("RevealRoles","R")
    check(press("R")=="Available during a round" and tones[#tones]=="warn","a refused reveal shows why as a warning")
    State.SetKeybind("RepairCamera","C")
    check(press("C"):find("Repair camera failed",1,true)==1 and tones[#tones]=="warn",
        "a rebound camera action error is reported instead of breaking input")
    check(cfg.Keybinds.Menu=="RightShift" and cfg.Keybinds.Stop=="End","menu and stop keys default to Right Shift and End")
    ok,message=State.SetKeybind("Menu","Backspace")
    check(not ok and message=="Open / close menu needs a key" and cfg.Keybinds.Menu=="RightShift","the menu key can never be cleared")
    ok,message=State.SetKeybind("Fly","End")
    check(not ok and message=="End is used by Emergency stop","the stop key cannot be taken by another action")
    ok,message=State.SetKeybind("Fly","RightShift")
    check(not ok and message=="RightShift is reserved" and cfg.Keybinds.Menu=="RightShift",
        "other actions cannot steal the permanent Right Shift menu shortcut")
    ok,message=State.SetKeybind("Menu","H")
    check(ok and message=="H moved from Player ESP to Open / close menu" and cfg.Keybinds.ESP=="None","the menu key can move to a new key")
    check(press("H")==nil,"menu and stop keys are left to the menu's own binding")
    local options={}
    State.MobileUI.SetOption=function(key,enabled)
        table.insert(options,key.."="..tostring(enabled))
        if key=="AutoPickup" then return false,"Your executor lacks firetouchinterest" end
        cfg[key]=enabled
        return enabled
    end
    local everything={"StabSweep","GunESP","Toasts","AutoKnifeDodge","InvisibleKnife","TacticalGuide",
        "FlingMurderer","FlingAll","StopFling","RepairCharacter","Unload"}
    local listed=0
    for _,id in ipairs(everything) do if cfg.Keybinds[id]=="None" then listed+=1 end end
    check(listed==#everything,"every menu toggle and action has an unbound keybind")
    State.SetKeybind("StabSweep","U")
    check(press("U")=="Stab sweep on" and options[#options]=="StabSweep=true" and tones[#tones]=="on",
        "a toggle key goes through the same path as its menu toggle")
    State.SetKeybind("AutoPickup","Y")
    check(press("Y")=="Your executor lacks firetouchinterest" and tones[#tones]=="warn","a toggle key shows its menu toggle's refusal")
    check(cfg.Keybinds.Triggerbot=="None" and cfg.Keybinds.KnifeTriggerbot=="None","both trigger keys start unbound")
    local universal
    for _,action in ipairs(keys.Actions) do if action.Id=="UniversalTriggerbot" then universal=action end end
    check(cfg.Keybinds.UniversalTriggerbot=="T" and universal and universal.Group=="Combat",
        "universal triggerbot defaults to T and appears in Combat keys")
    check(press("T")=="Universal triggerbot on" and cfg.Triggerbot and cfg.KnifeTriggerbot and not cfg.Aim,
        "universal T enables gun and knife modes without changing master aim")
    check(press("T")=="Universal triggerbot off" and not cfg.Triggerbot and not cfg.KnifeTriggerbot,
        "universal T disables both trigger modes")
    cfg.Triggerbot=true
    check(press("T")=="Universal triggerbot off" and not cfg.Triggerbot and not cfg.KnifeTriggerbot,
        "universal T stops both modes when only one was enabled")
    State.SetKeybind("Triggerbot","T")
    check(press("T")=="Gun triggerbot on" and options[#options]=="Triggerbot=true" and not cfg.Aim,
        "gun trigger key uses its menu setter without enabling master aim")
    State.SetKeybind("KnifeTriggerbot","B")
    check(press("B")=="Knife triggerbot on" and options[#options]=="KnifeTriggerbot=true",
        "knife trigger key uses its independent menu setter")
    check(cfg.Keybinds.KillAll=="None" and cfg.Keybinds.StopKillAll=="None","Kill all and its stop action are rebindable and start unbound")
    State.SetKeybind("KillAll","P")
    check(press("P")=="Kill all requires a living murderer" and tones[#tones]=="warn","Kill all key reports a role refusal")
    State.SetKeybind("StopKillAll","L")
    check(press("L")=="Kill all stopped","Stop Kill all key runs the stop action")
    State.MobileUI.SetOption=nil
    State.ResetKeybinds()
    check(cfg.Keybinds.Fly=="F" and cfg.Keybinds.Noclip=="N" and cfg.Keybinds.RevealRoles=="None" and cfg.Keybinds.Menu=="RightShift"
        and cfg.Keybinds.UniversalTriggerbot=="T" and cfg.Keybinds.GunCameraLock=="Semicolon",
        "reset restores default keys")
    cfg.Keybinds.Fly="F4"; cfg.Keybinds.StreamerMode=nil
    installKeybinds(C)
    check(cfg.Keybinds.Fly=="F4" and cfg.Keybinds.StreamerMode=="None","existing saved F4 action takes precedence over the new default")
    cfg.Keybinds.Menu="F10"; cfg.Keybinds.Fly="RightShift"
    installKeybinds(C)
    check(cfg.Keybinds.Menu=="F10" and cfg.Keybinds.Fly=="None",
        "saved custom menu key survives while other actions cannot claim the Right Shift alias")
end
do
    -- X-ray robustness: Terrain and a part that refuses writes must never break switching off or unloading.
    local function node(class,name,parent,props)
        local n={ClassName=class,Name=name,Parent=parent,Children={}}
        for key,value in pairs(props or {}) do n[key]=value end
        function n:IsA(kind) return self.ClassName==kind or (kind=="BasePart" and (self.ClassName=="Part" or self.ClassName=="Terrain")) end
        function n:FindFirstChildOfClass() return nil end
        if parent then table.insert(parent.Children,n) end
        return n
    end
    local world=node("Workspace","Workspace",nil)
    function world:GetDescendants()
        local list={}
        local function walk(n) for _,child in ipairs(n.Children) do table.insert(list,child); walk(child) end end
        walk(self)
        return list
    end
    world.DescendantAdded="DescendantAdded"
    local writes=0
    local function locked(class,name)
        local part=setmetatable({ClassName=class,Name=name,Parent=world,Children={},Transparency=0},{
            __index=function(_,key) if key=="LocalTransparencyModifier" then return 0 end return nil end,
            __newindex=function(t,key,value)
                if key=="LocalTransparencyModifier" then writes+=1; error("Unable to assign property") end
                rawset(t,key,value)
            end})
        function part:IsA(kind) return kind=="BasePart" or kind==class end
        table.insert(world.Children,part)
        return part
    end
    local terrain=locked("Terrain","Terrain")
    local stubborn=locked("Part","LockedWall")
    local wall=node("Part","Wall",world,{Transparency=0,LocalTransparencyModifier=0})
    local State={Running=true,Config={XRay=true,XRayAmount=60}}
    local C={State=State,Workspace=world,Clock=function() return 0 end,RunService={Heartbeat="Heartbeat"},Connect=function() end}
    -- INSERT_XRAY
    installXRay(C)
    local stepped=pcall(State.XRay.Step)
    check(stepped and wall.LocalTransparencyModifier==.6,"x-ray keeps working when a part refuses the change")
    check(writes==1 and State.XRay.Count()==1,"Terrain is skipped and a refusing part is not tracked")
    State.Config.XRay=false
    local stopped=pcall(State.XRay.Step)
    check(stopped and wall.LocalTransparencyModifier==0 and not State.XRay.Active,"x-ray switches off cleanly after a refused part")
    State.Config.XRay=true; State.XRay.Step()
    check(pcall(State.StopXRay) and wall.LocalTransparencyModifier==0,"unload restores the map after a refused part")
end
do
    -- Two copies of X-ray on one map (what a duplicate script instance does): turning X-ray off must clear it.
    local function node(class,name,parent)
        local n={ClassName=class,Name=name,Parent=parent,Children={},Transparency=0,LocalTransparencyModifier=0,Attributes={}}
        function n:IsA(kind) return self.ClassName==kind or (kind=="BasePart" and self.ClassName=="Part") end
        function n:FindFirstChildOfClass() return nil end
        function n:GetAttribute(key) return self.Attributes[key] end
        function n:SetAttribute(key,value) self.Attributes[key]=value end
        if parent then table.insert(parent.Children,n) end
        return n
    end
    local world=node("Workspace","Workspace",nil)
    function world:GetDescendants()
        local list={}
        local function walk(n) for _,child in ipairs(n.Children) do table.insert(list,child); walk(child) end end
        walk(self)
        return list
    end
    world.DescendantAdded="DescendantAdded"
    local map=node("Model","Lobby",world)
    local wall,rock=node("Part","Wall",map),node("Part","Rock",map)
    local function copy()
        local State={Running=true,Config={XRay=true,XRayAmount=60}}
        local C={State=State,Workspace=world,Clock=function() return 0 end,RunService={Heartbeat="Heartbeat"},Connect=function() end}
        -- INSERT_XRAY
        installXRay(C)
        return State
    end
    local first=copy(); first.XRay.Step()
    local second=copy(); second.XRay.Step()
    check(wall.LocalTransparencyModifier==.6 and wall.Attributes.MM2XRayBefore==0,"a second copy keeps the true original value")
    second.Config.XRay=false; second.XRay.Step()
    check(wall.LocalTransparencyModifier==0 and rock.LocalTransparencyModifier==0 and wall.Attributes.MM2XRayBefore==nil,
        "switching X-ray off clears the map even while another copy has it on")
    first.Config.XRay=false; first.XRay.Step()
    check(wall.LocalTransparencyModifier==0 and rock.LocalTransparencyModifier==0,"the other copy switching off keeps the map clear")
    local crashed=copy(); crashed.XRay.Step()
    check(rock.LocalTransparencyModifier==.6,"a copy that stops without cleanup leaves the map see-through")
    copy()
    check(rock.LocalTransparencyModifier==0 and wall.LocalTransparencyModifier==0 and rock.Attributes.MM2XRayBefore==nil,
        "the next copy to start restores what a crashed copy left")
end
do
    -- Saved settings: a file on the executor, loaded at start, written only when something changed.
    local encoded={}
    local function serialize(value)
        if type(value)~="table" then return type(value)=="string" and string.format("%q",value) or tostring(value) end
        local keys={}
        for k in pairs(value) do table.insert(keys,tostring(k)) end
        table.sort(keys)
        local parts={}
        for _,k in ipairs(keys) do table.insert(parts,k.."="..serialize(value[k] == nil and value[tonumber(k)] or value[k])) end
        return "{"..table.concat(parts,",").."}"
    end
    local function clone(value)
        if type(value)~="table" then return value end
        local out={}
        for k,v in pairs(value) do out[k]=clone(v) end
        return out
    end
    local Http={}
    function Http:JSONEncode(value) local text=serialize(value); encoded[text]=clone(value); return text end
    function Http:JSONDecode(text) if encoded[text]==nil then error("Can't parse JSON") end return clone(encoded[text]) end
    local files,writes,failWrites={},0,false
    local function fs(overrides)
        local C={Http=Http,ReadFile=function(p) return files[p] end,IsFile=function(p) return files[p]~=nil end,
            WriteFile=function(p,t) if failWrites then error("disk full") end files[p]=t; writes+=1 end,
            MakeFolder=function() end,IsFolder=function() return true end}
        for k,v in pairs(overrides or {}) do C[k]=v end
        return C
    end
    local function defaults()
        return {Aim=true,Fly=false,WalkSpeed=24,Ping=0.04,MenuTheme="Midnight",Keybinds=false,ExcludedPlayers={},AnimationPack="Mage",
            KillAllMode="Burst",TargetPriority="Nearest",PerformancePreset="Balanced",MapVoteRepeat=false,AutoKnifeDodge=true,KnifeDodgeMode="Side teleport",
            SheriffShotDodge=false,SheriffDodgeRange=100,FakeLagWalk=false,FakeLagWalkSpeed=1,TargetSideShot=false,KnifeTargetSideShot=false,
            SmartNormalShot=true}
    end
    local function start(overrides)
        local State={Config=defaults()}
        local C=fs(overrides); C.State=State
        -- INSERT_SETTINGS
        installSettings(C)
        return State
    end
    local path="MM2Universal/settings.json"
    local first=start()
    check(first.Settings.Loaded==0 and first.Config.WalkSpeed==24,"first start without a file uses defaults")
    check(first.SaveSettings() and writes==1 and files[path]~=nil,"settings are written to the executor folder")
    first.SaveSettings()
    check(writes==1,"nothing is written when nothing changed")
    first.Config.WalkSpeed,first.Config.Fly,first.Config.MenuTheme,first.Config.Ping=40,true,"Light",0.2
    first.Config.Keybinds={Menu="F4",Fly="G"}
    first.Config.KillAllMode,first.Config.TargetPriority,first.Config.PerformancePreset="Aimed throws","Sheriff first","Low effects"
    first.Config.MapVoteRepeat=true
    first.Config.AutoKnifeDodge=false
    first.Config.SheriffShotDodge,first.Config.SheriffDodgeRange=true,160
    first.Config.FakeLagWalk,first.Config.FakeLagWalkSpeed=true,1.5
    first.Config.TargetSideShot,first.Config.KnifeTargetSideShot=true,true
    first.Config.SmartNormalShot=false
    first.Config.KnifeDodgeMode="Jump / sidestep"
    first.Config.ExcludedPlayers["123"]={UserId=123,Name="friend",DisplayName="friend"}
    first.SaveSettings()
    check(writes==2,"a change is written once")
    local second=start()
    check(second.Config.WalkSpeed==40 and second.Config.Fly==true and second.Config.MenuTheme=="Light",
        "the next start loads saved sliders, switches and the menu theme")
    check(type(second.Config.Keybinds)=="table" and second.Config.Keybinds.Menu=="F4" and second.Config.Keybinds.Fly=="G",
        "saved keybinds load")
    check(second.Config.ExcludedPlayers["123"] and second.Config.ExcludedPlayers["123"].Name=="friend","protected players load")
    check(second.Config.Ping==0.04,"ping is measured each session, never loaded")
    check(second.Config.MapVoteRepeat==false,"map vote respawns never resume from saved settings")
    check(second.Config.AutoKnifeDodge==false,"saved auto knife-dodge OFF preference survives a rejoin")
    check(second.Config.SheriffShotDodge and second.Config.SheriffDodgeRange==160
        and second.Config.FakeLagWalk and second.Config.FakeLagWalkSpeed==1.5,
        "Sheriff dodge and fake-lag walking feature settings survive rejoin")
    check(second.Config.TargetSideShot and second.Config.KnifeTargetSideShot,
        "both experimental targeting toggles retain their saved enabled states")
    check(second.Config.SmartNormalShot==false,
        "Smart normal Sheriff shots preserve an intentional OFF preference")
    check(second.Config.KnifeDodgeMode=="Jump / sidestep","selected dodge mode persists separately from session on/off")
    files[path]=Http:JSONEncode({Version=1,Config={MapVoteRepeat=true,AutoRevealGun=true,AutoKnifeDodge=false}})
    local session=start()
    check(not session.Config.MapVoteRepeat and session.Config.AutoRevealGun==nil,"older files cannot arm map vote respawns or restore auto-reveal")
    check(session.Config.AutoKnifeDodge==false,"legacy saved auto knife-dodge OFF is respected")
    check(session.Config.KnifeDodgeMode=="Side teleport","older settings without a dodge mode use the new side teleport default")
    check(second.Config.KillAllMode=="Aimed throws" and second.Config.TargetPriority=="Sheriff first" and second.Config.PerformancePreset=="Low effects",
        "mode, priority and performance preset survive saved-settings reload")
    check(second.DefaultConfig.WalkSpeed==24 and second.DefaultConfig.ExcludedPlayers["123"]==nil,"defaults are kept apart from saved values")
    files[path]=Http:JSONEncode({Version=1,Config={WalkSpeed="fast",Aim=false,Removed=true}})
    local third=start()
    check(third.Config.WalkSpeed==24 and third.Config.Aim==false and third.Config.Removed==nil,
        "wrong kinds of values and unknown settings are ignored")
    files[path]="{broken"
    local fourth=start()
    check(fourth.Config.WalkSpeed==24 and fourth.Settings.Status=="Saved settings were unreadable; defaults used",
        "an unreadable file falls back to defaults and says so")
    local noFiles=start({WriteFile=false,ReadFile=false})
    local saved,status=noFiles.SaveSettings()
    check(saved==false and noFiles.Settings.CanSave==false and status=="This executor cannot save files",
        "an executor without file access runs without saving")
    failWrites=true
    fourth.Config.Fly=true
    local ok,reason=fourth.SaveSettings()
    check(ok==false and reason:find("disk full",1,true)~=nil,"a failed write is reported")
    failWrites=false
    check(fourth.SaveSettings() and fourth.Settings.Status=="Saved automatically","the next write succeeds and clears the error")
    -- Reset: switches go through the menu path, numbers and keybinds go back, protected players stay.
    local switched,applied,synced={},nil,false
    second.MobileUI={SetOption=function(key,value) switched[key]=value; second.Config[key]=value end,
        ApplyTheme=function(name) applied=name; second.Config.MenuTheme=name end,SyncSliders=function() synced=true end}
    function second.ResetKeybinds() second.Config.Keybinds={Menu="RightShift"} end
    local before=writes
    check(second.ResetSettings(),"reset settings runs")
    check(switched.Fly==false and second.Config.Fly==false and second.Config.WalkSpeed==24,"reset turns switches off through the menu and moves sliders back")
    check(applied=="Midnight" and synced and second.Config.Keybinds.Menu=="RightShift","reset restores the theme, slider positions and keybinds")
    check(second.Config.ExcludedPlayers["123"]~=nil,"reset keeps protected players")
    check(second.Config.KillAllMode=="Burst" and second.Config.TargetPriority=="Nearest" and second.Config.PerformancePreset=="Balanced",
        "reset restores mode, priority and performance defaults")
    check(writes==before+1,"reset is saved right away")
end
do
    -- Anti-fling on fake characters: only flingers lose collision with you, and a launch you did not make is undone.
    local now=0
    local vector
    local vectorMeta={__sub=function(a,b) return vector(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end}
    function vector(x,y,z) return setmetatable({X=x,Y=y,Z=z,Magnitude=math.sqrt(x*x+y*y+z*z)},vectorMeta) end
    local Vector3={new=vector,zero=vector(0,0,0)}
    local nearby={}
    local workspace={Gravity=196.2,GetPartBoundsInRadius=function() return nearby end}
    local OverlapParams={new=function() return {} end}
    local Enum={RaycastFilterType={Exclude="Exclude"},HumanoidStateType={FallingDown="FallingDown",Ragdoll="Ragdoll"}}
    local function part(collide)
        local item={CanCollide=collide,Parent=true,IsA=function(_,class) return class=="BasePart" end}
        function item:IsDescendantOf(char) return self.Owner==char end
        return item
    end
    local function signal()
        local listeners={}
        return {Connect=function(_,callback)
            listeners[callback]=true
            return {Disconnect=function() listeners[callback]=nil end}
        end,Fire=function(_,item) for callback in pairs(listeners) do callback(item) end end,
        Count=function() local n=0; for _ in pairs(listeners) do n+=1 end; return n end}
    end
    local function body(name,x)
        local root=part(true); root.Position=vector(x or 0,0,0); root.AssemblyLinearVelocity,root.AssemblyAngularVelocity=vector(0,0,0),vector(0,0,0)
        local parts={root,part(true),part(true),part(false)}
        local hum={Health=100,WalkSpeed=16,JumpPower=50,JumpHeight=7.2,UseJumpPower=true,States={FallingDown=true,Ragdoll=false}}
        function hum:GetStateEnabled(state) return self.States[state] end
        function hum:SetStateEnabled(state,on) self.States[state]=on end
        local char={DescendantAdded=signal(),DescendantRemoving=signal()}
        function char:FindFirstChild(n) return n=="HumanoidRootPart" and root or nil end
        function char:FindFirstChildOfClass(class) return class=="Humanoid" and hum or nil end
        function char:GetDescendants() return parts end
        return {Name=name,Character=char},root,parts,hum
    end
    local me,myRoot,_,myHum=body("me")
    local friend,friendRoot,friendParts=body("friend",10)
    local spinner,spinnerRoot,spinnerParts=body("spinner",100)
    local toasts={}
    local State={Running=true,Config={AntiFling=true,Fly=false,FlySpeed=50},
        MobileUI={Toast=function(text) table.insert(toasts,text) end}}
    local connections={}
    local shieldScans=0
    local C={State=State,Player=me,Players={GetPlayers=function()
            shieldScans+=1
            return {me,friend,spinner}
        end},Clock=function() return now end,
        RunService={Stepped="Stepped",Heartbeat="Heartbeat"},Connect=function(signal,callback) connections[signal]=callback end}
    -- INSERT_ANTIFLING
    installAntiFling(C)
    local guard=State.AntiFling
    local function frame(dt) now+=dt or 1/60; guard.StepShield(); guard.StepSelf() end
    check(connections.Stepped==guard.StepShield and connections.Heartbeat==guard.StepSelf,"anti-fling runs before and after physics")
    friendRoot.AssemblyLinearVelocity,friendRoot.AssemblyAngularVelocity=vector(16,0,0),vector(0,25,0)
    frame()
    check(friendParts[1].CanCollide and friendParts[2].CanCollide and guard.Shielded==0,"players moving and turning normally stay solid")
    check(myRoot.CanCollide,"your own body stays solid")
    check(myHum.States.FallingDown==false and myHum.States.Ragdoll==false,"a bump cannot trip or ragdoll you")
    spinnerRoot.AssemblyAngularVelocity=vector(0,300,0)
    now+=1/240; guard.StepShield()
    check(not spinnerParts[1].CanCollide and not spinnerParts[2].CanCollide and guard.Shielded==1,"a player who starts spinning passes through you before that physics step")
    check(friendParts[1].CanCollide,"other players stay solid while one is shielded")
    spinnerParts[1].CanCollide=true; frame(1/240)
    check(not spinnerParts[1].CanCollide,"collision the game turns back on is off again on the very next step")
    local handle=part(true)
    spinner.Character.DescendantAdded:Fire(handle); frame(1/240)
    check(not handle.CanCollide,"a tool drawn mid-attack is passable on the next step")
    spinner.Character.DescendantRemoving:Fire(handle); frame(1/240)
    check(handle.CanCollide,"a dropped tool is solid again and no longer tracked")
    spinnerRoot.AssemblyAngularVelocity=vector(0,0,0)
    frame(2)
    check(not spinnerParts[1].CanCollide,"the shield holds for a few seconds after the spin stops")
    frame(1.5)
    check(spinnerParts[1].CanCollide and spinnerParts[2].CanCollide and not spinnerParts[4].CanCollide and guard.Shielded==0,
        "collisions come back afterwards and parts that never collided stay that way")
    spinnerRoot.AssemblyLinearVelocity=vector(0,900,0)
    frame(1/240)
    check(not spinnerParts[1].CanCollide,"a player launched at fling speed is shielded too")
    local oldBody,newBody=spinner.Character,body("respawned",100).Character
    spinner.Character=newBody; frame(1/240)
    check(not newBody:GetDescendants()[1].CanCollide and oldBody.DescendantAdded.Count()==0 and oldBody.DescendantRemoving.Count()==0,
        "a flinger who respawns stays shielded and the old character is let go")
    spinner.Character=oldBody
    spinnerRoot.AssemblyLinearVelocity=vector(0,0,0); frame(3.5)
    -- Loose parts: only one at fling speed next to you is made passable, and only until it calms down.
    local function loosePart(anchored,speed,spin)
        local item=part(true); item.Anchored=anchored
        item.AssemblyLinearVelocity,item.AssemblyAngularVelocity=vector(speed,0,0),vector(0,spin,0)
        return item
    end
    local map,crate,thrown,spun=loosePart(true,900,0),loosePart(false,40,5),loosePart(false,900,0),loosePart(false,0,300)
    nearby={map,crate,thrown,spun}; guard.StepShield()
    check(map.CanCollide and crate.CanCollide,"the map and calm loose parts stay solid")
    check(not thrown.CanCollide and not spun.CanCollide,"loose parts at fling speed are passable before physics")
    nearby={}; frame(2)
    check(not thrown.CanCollide,"a flung part stays passable for a few seconds")
    frame(1.5)
    check(thrown.CanCollide and spun.CanCollide,"flung parts are solid again after they calm down")
    local hat=loosePart(false,900,0); hat.Owner=spinner.Character
    nearby={hat}; frame(1/240); nearby={}
    check(not spinnerParts[1].CanCollide and guard.Shielded==1,"a body part thrown off a character gives its owner away")
    frame(3.5)
    check(spinnerParts[1].CanCollide,"the owner is solid again once it is over")
    local scansBefore=shieldScans
    for _=1,60 do frame(1/60) end
    check(shieldScans-scansBefore<=22,
        "one second of 60 FPS physics does not trigger a full collision scan every frame")
    -- Your own movement: walking, boosted speed, jumping, flying and long falls are never undone.
    local start={"start"}
    myRoot.CFrame=start
    local function move(x,y,z) myRoot.AssemblyLinearVelocity=vector(x,y,z); frame() end
    myRoot.AssemblyAngularVelocity=vector(0,25,0)
    move(16,0,0); myRoot.AssemblyAngularVelocity=vector(0,0,0); myHum.WalkSpeed=60; move(60,0,0); myHum.JumpPower=150; move(0,150,0)
    State.Config.Fly,State.Config.FlySpeed=true,120; move(120,0,0); move(0,120,0)
    myRoot.AssemblyAngularVelocity=vector(0,140,0); move(0,0,0)
    check(guard.Stopped==0,"flicking the camera while flying is not a fling")
    myRoot.AssemblyAngularVelocity=vector(0,0,0)
    State.Config.Fly=false
    for y=0,-700,-4 do move(0,y,0) end
    check(guard.Stopped==0 and myRoot.AssemblyLinearVelocity.Y==-700,"walking, turning, speed boost, jumping, flying and falling are left alone")
    move(0,0,0)
    local safe={"safe"}
    myRoot.CFrame=safe; frame(); frame(.55)
    myRoot.CFrame={"flung"}; move(900,40,0)
    check(guard.Stopped==1 and myRoot.CFrame==safe and myRoot.AssemblyLinearVelocity.Magnitude==0,"a sideways launch is undone and you are put back")
    check(#toasts==1 and toasts[1]=="Fling blocked","a toast says a fling was blocked")
    guard.StepShield()
    check(not friendParts[1].CanCollide and spinnerParts[1].CanCollide,"whoever was touching you cannot land a second hit, everyone else stays solid")
    myRoot.CFrame={"continuing launch"}; move(900,40,0); move(900,40,0)
    check(guard.Stopped==1 and myRoot.CFrame~=safe,
        "the same launch cannot repeatedly rewind and immobilize the character")
    myRoot.CFrame=safe; myRoot.AssemblyLinearVelocity=vector(0,0,0)
    move(0,0,0); frame(.55)
    myRoot.AssemblyAngularVelocity=vector(200,0,0); myRoot.CFrame={"tilted"}; frame()
    check(guard.Stopped==2 and myRoot.CFrame==safe and myRoot.AssemblyAngularVelocity.Magnitude==0,"being spun is undone")
    check(#toasts==1,"toasts are limited to one every few seconds")
    myRoot.CFrame=safe; move(0,-5,0); frame(.55)
    myRoot.CFrame={"slammed"}; move(0,-1100,0)
    check(guard.Stopped==3 and myRoot.CFrame==safe,"a slam into the floor is undone")
    check(guard.Status:find("3 flings stopped",1,true)~=nil,"the status counts stopped flings")
    -- Your own fling and invisibility move you on purpose: anti-fling stands aside, then waits a moment.
    State.Fling={Active=true}
    spinnerRoot.AssemblyAngularVelocity=vector(0,300,0)
    myRoot.CFrame={"flinging"}; move(0,0,1100)
    check(guard.Stopped==3 and spinnerParts[1].CanCollide and guard.Status=="Paused while you fling",
        "your own fling is never undone and can still hit players")
    State.Fling.Active=false; spinnerRoot.AssemblyAngularVelocity=vector(0,0,0)
    move(0,0,0); move(0,0,1100)
    check(guard.Stopped==3,"anti-fling waits briefly after your fling ends")
    State.SpotShuttle={Flight={StartedAt=now}}
    move(0,220,300)
    check(guard.Stopped==3 and guard.Status=="Paused during your own fling spot",
        "anti-fling never cancels a deliberately activated curved A-to-B fling")
    State.SpotShuttle.Flight=nil
    move(0,0,0);move(0,0,1100)
    check(guard.Stopped==3,"anti-fling retains a recovery grace after a fling spot flight")
    now+=1; move(0,0,0); frame(.55); myRoot.CFrame={"late"}; move(0,0,1100)
    check(guard.Stopped==4,"anti-fling resumes after the wait")
    State.Invis={Active=true}; spinnerRoot.AssemblyAngularVelocity=vector(0,300,0); move(0,0,0); move(0,0,1100)
    check(guard.Stopped==4 and guard.Status=="Paused while invisible","invisibility moves you without interference")
    check(not spinnerParts[1].CanCollide,"flingers still pass through you while invisible")
    spinnerRoot.AssemblyAngularVelocity=vector(0,0,0)
    State.Invis=nil
    -- Off and unload restore every collision it changed.
    now+=1; spinnerRoot.AssemblyAngularVelocity=vector(0,300,0); frame()
    check(not spinnerParts[1].CanCollide,"shield active before switching off")
    State.Config.AntiFling=false; frame()
    check(spinnerParts[1].CanCollide and spinnerParts[2].CanCollide and not spinnerParts[4].CanCollide and guard.Status=="Off",
        "switching off restores collisions and parts that never collided stay that way")
    check(spinner.Character.DescendantAdded.Count()==0,"switching off lets go of every character")
    check(myHum.States.FallingDown==true and myHum.States.Ragdoll==false,"switching off gives back exactly the states the game had")
    move(0,0,0); move(900,0,0)
    check(guard.Stopped==4,"switched off, nothing is undone")
    State.Config.AntiFling=true; frame()
    check(not spinnerParts[1].CanCollide,"switching back on shields again")
    nearby={thrown}; frame()
    State.StopAntiFling()
    check(spinnerParts[1].CanCollide and spinnerParts[2].CanCollide and thrown.CanCollide,"unload restores collisions")
    nearby=nil; frame()
    check(State.Config.AntiFling==false and guard.Status:find("Anti-fling stopped",1,true)==1,"an error switches anti-fling off and says why")
end
do
    local defaults={CleanVisuals=true,CompactHUD=true,StableBodyESP=false,AimMarker=true,ThreatWarning=true,TacticalGuide=true,LearnedSheriffGuide=true}
    local State={Config={PerformancePreset="Balanced",Aim=true,Triggerbot=true,TacticalGuide=false},DefaultConfig=defaults,PreviewCache={}}
    local redraws,guide=0,nil
    State.SetTacticalGuide=function(value) guide=value end
    local C={State=State,UpdateVisuals=function() redraws+=1 end}
    -- INSERT_PERFORMANCE
    installPerformancePreset(C)
    check(State.Config.TacticalGuide==false and redraws==0,"balanced startup preserves custom visual settings")
    check(State.GetBackgroundInterval(.2)==.2,"balanced keeps the normal background cadence")
    check(State.SetPerformancePreset("Low effects") and not State.Config.AimMarker and not State.Config.ThreatWarning
        and not State.Config.TacticalGuide and guide==false,"low effects suppresses extra visuals and guidance")
    check(State.Config.Aim and State.Config.Triggerbot,"performance preset preserves combat switches")
    check(State.GetBackgroundInterval(.2)==.4 and State.GetBackgroundInterval(.3)==.6,"low effects slows background visual and dashboard updates")
    check(State.PreviewCache==nil and redraws==1,"preset changes invalidate visual previews and refresh rendered effects")
    State.SetPerformancePreset("Balanced")
    check(State.Config.AimMarker and State.Config.TacticalGuide and guide==true,"balanced restores visual defaults")
    check(not State.SetPerformancePreset("Unknown") and State.Config.PerformancePreset=="Balanced","invalid performance preset is refused")
    State.Config.PerformancePreset="Low effects"; State.Config.AimMarker=true
    installPerformancePreset(C)
    check(not State.Config.AimMarker and not State.Config.TacticalGuide,"saved low-effects preset is reapplied on startup")
end
do
    local starts,retries,closes=0,0,0
    local accepted=false
    local State={StartKillAll=function() starts+=1; return accepted,"Start result" end,
        RetryKillAll=function() retries+=1; return accepted,"Retry result" end}
    local window={Close=function() closes+=1 end}
    local mobile={Toast=function() end}
    local function suppressInput() end
    -- INSERT_RUN_KILLALL
    local ok,message=mobile.RunKillAll(true)
    check(not ok and message=="Retry result" and retries==1 and starts==0 and closes==0,
        "refused retry never falls back to attacking everyone or closes the menu")
    ok,message=mobile.RunKillAll(false)
    check(not ok and message=="Start result" and starts==1 and closes==0,"refused start preserves its message and menu")
    accepted=true; ok,message=mobile.RunKillAll(false)
    check(ok and message=="Start result" and starts==2 and closes==1,"successful start closes the menu exactly once")
    ok,message=mobile.RunKillAll(true)
    check(ok and message=="Retry result" and retries==2 and starts==2 and closes==2,"successful retry closes menu without starting a full queue")
end
print(string.format("%d release assertions passed",passed))
