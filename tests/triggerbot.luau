local passed=0
local function check(ok,message) assert(ok,message); passed+=1; print("PASS: "..message) end
local mt={}
local function vec(x) return setmetatable({X=x},mt) end
mt.__sub=function(a,b) return vec(a.X-b.X) end
mt.__index=function(v,k)
    if k=="Magnitude" then return math.abs(v.X) end
    if k=="Dot" then return function(self,other) return self.X*other.X end end
end
-- INSERT_TRIGGERBOT
-- INSERT_EMERGENCY
local function fixture(gun_enabled,knife_enabled)
    local f={Now=10,ScanNow=0,Attempts=0,Contacts=0,Selections=0,Ready=true,Clear=true,Send=true,OnScreen=true}
    function f.Character(x)
        local c={}; c.HumanoidRootPart={Position=vec(x),Parent=c,AssemblyLinearVelocity=vec(0)}; c.Head={Position=vec(x),Parent=c}
        function c:FindFirstChild(key) return self[key] end
        return c
    end
    local own={Name="Own",Character=f.Character(0),Alive=true,Role="Sheriff"}
    local target={Name="Target",Character=f.Character(5),Alive=true,Role="Murderer"}
    local gun={Parent=own.Character,Enabled=true}
    function gun:GetAttribute(key) return self[key] end
    local record={Item=gun,Kind="Gun",Active=true,LastGun=-math.huge,LastStab=-math.huge,LastThrow=-math.huge}
    local State={Running=true,Config={Aim=true,MagicBullet=true,Triggerbot=gun_enabled==true,KnifeTriggerbot=knife_enabled==true,GunTriggerMode="Center FOV"},
        WeaponHandlers={[gun]=record},PendingGun={}}
    State.IsPlayerExcluded=function(p) return p.Excluded==true end
    State.StabReach=function() return State.Reach or 6.5 end
    local UIS={WindowFocusReleased={},WindowFocused={},InputBegan={}}
    function UIS:GetMouseLocation() error("trigger must not depend on cursor position") end
    local heartbeat,callbacks={},{}
    local world={CurrentCamera={}}
    local C={State=State,Player=own,Players={GetPlayers=function() return {own,target} end},
        IsTarget=function(kind,p)
            return kind=="Gun" and p.Role=="Murderer" or kind=="Knife" and p.Role~="Murderer"
        end,
        UIS=UIS,World=world,Heartbeat=heartbeat,Clock=function() return f.Now end,
        ScanClock=function() return f.ScanNow end,
        Connect=function(signal,callback) callbacks[signal]=callback end,
        InputBlocked=function() return f.Blocked==true end,Ready=function() return f.Ready end,
        Alive=function(p) return p.Alive end,Role=function(p) return p.Role end,
        Equipped=function() if not f.Unequipped then return gun,record.Kind end end,
        ClearPath=function() return f.Clear end,
        SendGun=function(r,p,strict,onScreenOnly)
            f.Attempts+=1; f.RecordUsed=r; f.Preferred=p; f.Strict=strict; f.ScreenOnly=onScreenOnly
            f.ScanNow+= (f.SimulatedScanMs or 0)/1000
            if f.ThrowError then error("injected failure") end
            if f.Send then r.LastGun=f.Now else State.LastGunFeedback={Message="No clear on-screen shot"} end
            return f.Send
        end,
        CrosshairTarget=function()
            f.CrosshairReads=(f.CrosshairReads or 0)+1
            return f.CrosshairHit and target or nil,f.CrosshairHit and f.VirtualHit==true or false
        end,
        GunTargetEligible=function() return f.TargetEligible~=false end,
        ScreenKnifeTarget=function()
            f.Selections+=1
            if f.OnScreen and not f.NoTarget then return f.Target,f.Part or f.Target.Character.Head end
        end,
        StabKnife=function(r,p) f.Attempts+=1; f.SentTarget=p; if f.Send then r.LastStab=f.Now end; return f.Send end,
        ReportContact=function(_,part) f.Contacts+=1; f.ContactPart=part end}
    installTriggerbot(C)
    f.Own,f.Target,f.Gun,f.Record,f.State,f.UIS,f.World,f.Callbacks=own,target,gun,record,State,UIS,world,callbacks
    f.Context=C; f.Bot=State.Triggerbot
    function f.Step(dt) dt=dt or .04; f.Now+=dt; callbacks[heartbeat](dt) end
    function f.Hold(n) for _=1,n or 5 do f.Step() end end
    function f.EnableKnife() record.Kind="Knife"; own.Role="Murderer"; target.Role="Innocent"; State.SetKnifeTriggerbot(true) end
    return f
end
do
    local f=fixture(true)
    f.SimulatedScanMs=45
    f.Send=false
    f.World.CurrentCamera={CFrame={Position=vec(0),LookVector=vec(1)}}
    f.Step(.01)
    check(f.Attempts==1 and f.Bot.LastScanMs>=44 and f.Bot.NextGunScanAt>f.Now+.11,
        "a 45ms gun search schedules a bounded 120ms scan rest")
    f.Send=true
    f.World.CurrentCamera.CFrame={Position=vec(0),LookVector=vec(-1)}
    f.Step(.01)
    check(f.Attempts==1 and f.Bot.SkippedGunChecks>=1,
        "camera movement cannot restart expensive gun scans every high-FPS frame")
    f.Step(.12)
    check(f.Attempts==2 and f.Bot.Shots==1,
        "automatic aim resumes after adaptive scan backoff")
end
do
    local f=fixture(true)
    f.Callbacks[f.UIS.WindowFocusReleased]()
    f.Step(.01)
    check(f.Attempts==0 and f.Bot.Status:find("window focus",1,true),
        "losing window focus suppresses any gun request")
    f.Callbacks[f.UIS.InputBegan]({},true)
    f.Step(.01)
    check(f.Attempts==1 and f.Bot.Shots==1,
        "fresh Roblox physical input recovers a missed focus-gained event")
    local blocked=fixture(true)
    blocked.Callbacks[blocked.UIS.WindowFocusReleased]()
    blocked.Blocked=true
    blocked.Callbacks[blocked.UIS.InputBegan]({},true)
    blocked.Step(.01)
    check(blocked.Attempts==0,
        "input-based focus recovery still respects open UI and chat blocking")
    local retry=fixture(true)
    retry.SimulatedScanMs=45
    retry.Send=false
    retry.Step(.01)
    retry.Callbacks[retry.UIS.WindowFocusReleased]()
    retry.Send=true
    retry.Callbacks[retry.UIS.WindowFocused]()
    retry.Step(.005)
    check(retry.Attempts==2 and retry.Bot.Shots==1,
        "focus restoration clears stale expensive-scan backoff without bypassing weapon readiness")
end
do
    local f=fixture(true)
    f.SimulatedScanMs=45
    f.Send=false
    f.Step(.01)
    check(f.Attempts==1 and f.Bot.NextGunScanAt>f.Now,
        "failed expensive gun scan enters the ordinary backpressure interval")
    f.Send=true
    f.State.Config.TargetSideShot=true
    f.Step(.005)
    check(f.Attempts==2 and f.Bot.Shots==1,
        "enabling P mode immediately invalidates a stale on-screen trigger rejection")
    local g=fixture(true)
    g.SimulatedScanMs=45
    g.Send=false
    g.Step(.01)
    g.Send=true
    g.State.Config.TriggerbotFOV=90
    g.Step(.005)
    check(g.Attempts==2 and g.Bot.Shots==1,
        "changing trigger FOV immediately retries the new selection policy")
end
do
    local f=fixture()
    local ok,mode=f.State.SetGunTriggerMode("Expanded hitbox")
    check(ok and mode=="Expanded hitbox" and not f.State.Config.Triggerbot,
        "expanded Sheriff hitbox mode can be selected without auto-enabling the gun")
    f.State.SetTriggerbot(true)
    f.Step(.02)
    check(f.Attempts==0 and f.Bot.Status:find("virtual hitbox",1,true)~=nil,
        "without a clear body inside its margin expanded mode never fires")
    f.CrosshairHit=true;f.VirtualHit=true
    f.Step(.03)
    check(f.Attempts==1 and f.Preferred==f.Target and f.Strict and f.ScreenOnly,
        "expanded hitbox submits the actual eligible character to the existing strict gun validator")
    check(f.Bot.VirtualHitboxAcquisitions==1 and f.Bot.Shots==1,
        "virtual acquisition is counted separately from attempted server shots")
    f.State.SetGunTriggerMode("Crosshair ray")
    check(f.State.Config.GunTriggerMode=="Crosshair ray",
        "switching back restores the original direct-ray policy")
end
do
    local f=fixture()
    f.State.Config.TargetSideShot=true
    f.State.SetGunTriggerMode("Crosshair ray")
    f.State.SetTriggerbot(true)
    f.Step(.02)
    check(f.Attempts==1 and not f.CrosshairReads and f.Preferred==nil and f.ScreenOnly==true,
        "P-mode gun trigger bypasses the crosshair target prefilter for offscreen acquisition")
    f=fixture()
    f.State.Config.TargetSideShot=true
    f.State.SetGunTriggerMode("Expanded hitbox")
    f.State.SetTriggerbot(true)
    f.Step(.02)
    check(f.Attempts==1 and not f.CrosshairReads and f.Preferred==nil and f.ScreenOnly==true,
        "P-mode gun trigger bypasses the expanded-hitbox prefilter for offscreen acquisition")
end
do
    local f=fixture()
    local ok,message=f.State.SetGunTriggerMode("Crosshair ray")
    check(ok and message=="Crosshair ray" and f.State.Config.GunTriggerMode=="Crosshair ray",
        "crosshair-ray trigger mode can be selected without auto-enabling combat")
    f.State.SetTriggerbot(true)
    f.Step()
    check(f.Attempts==0 and f.Bot.Status:find("crosshair",1,true) and f.CrosshairReads==1,
        "crosshair mode refuses firing if the ray is not touching an eligible body")
    f.CrosshairHit=true;f.Step(.03)
    check(f.Attempts==1 and f.Preferred==f.Target and f.Strict==true and f.ScreenOnly==true,
        "crosshair hit passes only the directly intersected opponent to strict gun-shot verification")
    check(f.Bot.TimedScans==2 and f.Bot.ScanMsTotal>=0 and f.Bot.FPS>0,
        "gun timing includes both crosshair misses and checked shots without extra render loops")
    local allowed,denied=f.State.SetGunTriggerMode("Impossible mode")
    check(not allowed and denied=="Unknown gun trigger mode" and f.State.Config.GunTriggerMode=="Crosshair ray",
        "invalid saved or requested mode is rejected without changing the active mode")
    f.State.SetGunTriggerMode("Full screen")
    check(f.State.Config.GunTriggerMode=="Full screen" and f.Bot.GunRejection==nil,
        "changing modes invalidates stale rejected-target cache without resetting cooldown")
end
do
    local restored=fixture(false,true)
    check(restored.State.Config.KnifeTriggerbot==true,
        "saved Knife Triggerbot ON survives setup instead of being forcibly disabled")
    local f=fixture(); f.Hold()
    check(not f.State.Config.Triggerbot and not f.State.Config.KnifeTriggerbot and f.Attempts==0,
        "fresh install starts with both automatic modes disabled")
    local resumed=fixture(true); resumed.Step(1/60)
    check(resumed.State.Config.Triggerbot and not resumed.State.Config.KnifeTriggerbot
        and resumed.Attempts==1 and resumed.Bot.Shots==1,
        "saved gun triggerbot resumes firing automatically after reload, without a click")
    f.State.Config.Aim=false; f.State.Config.MagicBullet=false; f.State.SetTriggerbot(true); f.Step()
    check(f.Attempts==0 and not f.State.Config.Aim and not f.State.Config.MagicBullet,"trigger preserves other aim switches")
    f.State.Config.Aim=true; f.Step()
    check(f.Attempts==0 and f.Bot.Status=="Turn on Gun aim","gun trigger waits for gun aim")
    f.State.Config.MagicBullet=true; f.Step(1/60)
    check(f.Attempts==1 and f.Bot.Shots==1 and f.Bot.AimChecks==1,"ready gun reacts on the first active frame")
    check(f.RecordUsed==f.Record and f.Preferred==nil and f.Strict==false and f.ScreenOnly==true,
        "automatic gun always passes the screen-only firing policy")
    f.Step(.1); check(f.Attempts==1,"fast reaction respects the bounded request interval")
    f.State.SetTriggerbot(false); f.State.SetTriggerbot(true); f.Step()
    check(f.Attempts==1,"toggle cannot reset gun cooldown")
    f.Step(.051); check(f.Attempts==1,"automatic gun respects the game's longer gun-reload window")
    f.Step(1.4); check(f.Attempts==2,"gun resumes promptly after its full reload window")
end
do
    local knifeOnly=fixture(false,true)
    knifeOnly.EnableKnife()
    knifeOnly.State.Config.Aim=false
    knifeOnly.State.Config.MagicBullet=false
    knifeOnly.Step(1/60)
    check(knifeOnly.Bot.Stabs==1 and knifeOnly.Attempts==1
        and knifeOnly.State.Config.Aim==false,
        "knife-only trigger is not disabled by unrelated gun aim switches")
    local gunOnly=fixture(true,false)
    gunOnly.State.Config.Aim=false
    gunOnly.Step(1/60)
    check(gunOnly.Attempts==0 and gunOnly.Bot.Status=="Turn on Aim assist",
        "gun trigger still requires the gun aim master switch")
    local knifeMotion=fixture()
    knifeMotion.EnableKnife()
    knifeMotion.NoTarget=true
    knifeMotion.Step(.01)
    knifeMotion.NoTarget=false
    knifeMotion.Target.Character.HumanoidRootPart.Position=vec(5.4)
    knifeMotion.Step(.014)
    check(knifeMotion.Attempts==1 and knifeMotion.Bot.Stabs==1,
        "knife-only trigger refreshes an old rejection when the eligible opponent moves")
end
for _,case in ipairs({
    {"menu or text input",function(f) f.Blocked=true end},
    {"inactive round",function(f) f.Own.Alive=false end},
    {"wrong gun role",function(f) f.Own.Role="Murderer" end},
    {"unequipped weapon",function(f) f.Unequipped=true end},
    {"disabled gun",function(f) f.Gun.Enabled=false end},
    {"inactive handler",function(f) f.Record.Active=false end},
    {"missing handler",function(f) f.State.WeaponHandlers={} end},
    {"readiness refusal",function(f) f.Ready=false end},
    {"ownership change",function(f) f.Gun.Parent=f.Target.Character end},
    {"invisibility transition",function(f) f.State.Invis={Active=true,Busy=true} end},
    {"experimental invisibility",function(f) f.State.ExperimentalInvis={Busy=true} end},
    {"fling",function(f) f.State.Fling={Active=true} end},
    {"fling queue",function(f) f.State.FlingQueue={Active=true} end},
    {"selected-player attack",function(f) f.State.PlayerActions={Enabled=true} end},
    {"kill aura",function(f) f.State.KillAura={Enabled=true} end},
    {"recent manual shot",function(f) f.Record.LastGun=f.Now end},
    {"pending feedback",function(f) f.State.PendingGun={{Item=f.Gun,SentAt=f.Now}} end},
    {"gun send in progress",function(f) f.Record.GunSending=true end},
    {"missing camera",function(f) f.World.CurrentCamera=nil end},
}) do
    local f=fixture(); f.State.SetTriggerbot(true); case[2](f); f.Step(.01)
    check(f.Attempts==0,"trigger respects "..case[1])
end
do
    local f=fixture(); f.State.SetTriggerbot(true); f.Send=false; f.Step(1/60)
    check(f.Bot.Shots==0 and f.Bot.LastShot==-math.huge and not f.Bot.LastAimCheck.Sent,"failed check never counts a gun request")
    f.Step(.004); check(f.Attempts==1 and f.Bot.SkippedGunChecks==1,
        "identical failed gun scans are not repeated on every high-FPS heartbeat")
    f.Send=true; f.Step(.022)
    check(f.Attempts==2 and f.Bot.Shots==1,"rejected gun check retries within 25 ms when the view is unchanged")
    f=fixture(); f.State.SetTriggerbot(true); f.Send=false
    f.World.CurrentCamera={CFrame={Position=vec(0),LookVector=vec(1)}}
    f.Step(.01); f.Step(.004)
    check(f.Attempts==1,"steady camera uses the bounded failed-check interval")
    f.Send=true; f.World.CurrentCamera.CFrame={Position=vec(0),LookVector=vec(-1)}
    f.Step(.001)
    check(f.Attempts==2 and f.Bot.Shots==1,"camera rotation bypasses the failed gun check delay")
    f=fixture(); f.State.SetTriggerbot(true); f.Send=false
    f.World.CurrentCamera={CFrame={Position=vec(0),LookVector=vec(1)}}
    f.Step(.01); f.Send=true; f.World.CurrentCamera.CFrame={Position=vec(1),LookVector=vec(1)}
    f.Step(.001)
    check(f.Attempts==2,"moving the camera bypasses the failed gun check delay")
    f=fixture(); f.State.SetTriggerbot(true); f.Send=false
    f.World.CurrentCamera={CFrame={Position=vec(0),LookVector=vec(1)}}
    local ownRoot=f.Own.Character.HumanoidRootPart
    ownRoot.AssemblyLinearVelocity=vec(0)
    f.Step(.01); f.Send=true; ownRoot.AssemblyLinearVelocity=vec(55)
    f.Step(.014)
    check(f.Attempts==2 and f.Bot.Shots==1,
        "sudden own-motion or jump velocity bypasses a stale failed gun scan")
    f=fixture(); f.State.SetTriggerbot(true); f.Send=false
    f.World.CurrentCamera={CFrame={Position=vec(0),LookVector=vec(1)}}
    f.Step(.01); f.Send=true
    f.Own.Character.HumanoidRootPart.Position=vec(.23)
    f.Step(.014)
    check(f.Attempts==2 and f.Bot.Shots==1,
        "shooter movement retriggers aim even if the camera remains unchanged")
    f=fixture(); f.State.SetTriggerbot(true); f.Send=false
    f.World.CurrentCamera={CFrame={Position=vec(0),LookVector=vec(1)}}
    f.Step(.01); f.Send=true
    f.Target.Character.HumanoidRootPart.Position=vec(5.25)
    f.Step(.004)
    check(f.Attempts==1,"moving opponent does not cause an unlimited scan on every heartbeat")
    f.Step(.010)
    check(f.Attempts==2 and f.Bot.Shots==1,
        "opponent emerging from cover invalidates a cached rejection within 14 ms")
    f=fixture(); f.State.SetTriggerbot(true); f.Send=false
    f.World.CurrentCamera={CFrame={Position=vec(0),LookVector=vec(1)}}
    f.Step(.01); f.Send=true
    f.Target.Character.HumanoidRootPart.AssemblyLinearVelocity=vec(32)
    f.Step(.014)
    check(f.Attempts==2 and f.Bot.Shots==1,
        "opponent acceleration refreshes a previously rejected target scan")
    f=fixture(); f.State.SetTriggerbot(true); f.Send=false
    f.World.CurrentCamera={CFrame={Position=vec(0),LookVector=vec(1)}}
    local moving=f.Own.Character.HumanoidRootPart
    f.Step(.002)
    for i=1,40 do moving.Position=vec(i*.4); f.Step(.001) end
    check(f.Bot.AimChecks<=5 and f.Bot.SkippedGunChecks>=30,
        "fast strafing never causes an expensive rejected-aim scan every heartbeat")
    f=fixture(); f.State.SetTriggerbot(true); f.Send=false
    f.Step(.01); f.Send=true; f.World.CurrentCamera={}
    f.Step(.001)
    check(f.Attempts==2,"new camera object invalidates the previous gun rejection")
    f=fixture(); f.State.SetTriggerbot(true); f.Send=false
    f.Step(.01); f.State.SetTriggerbot(false); f.State.SetTriggerbot(true); f.Send=true; f.Step(.001)
    check(f.Attempts==2,"turning gun triggerbot off and on clears a stale rejection")
    f=fixture(); f.State.SetTriggerbot(true); f.Send=false
    f.Step(.01); f.Callbacks[f.UIS.WindowFocusReleased](); f.Callbacks[f.UIS.WindowFocused]()
    f.Send=true; f.Step(.001)
    check(f.Attempts==2,"focus return immediately retries gun targeting after stale rejection")
    f=fixture(); f.State.SetTriggerbot(true); f.Send=false
    for _=1,240 do f.Step(1/240) end
    check(f.Bot.AimChecks<=42 and f.Bot.SkippedGunChecks>=190,
        "240 Hz idle gun checks stay bounded near 40 Hz")
    f=fixture(); f.State.SetTriggerbot(true)
    f.State.PendingGun={{Item=f.Gun,SentAt=f.Now}}
    f.Record.LastGun=f.Now; f.Bot.LastShot=f.Now
    f.Step(.74)
    check(f.Attempts==0,"unresolved feedback blocks automatic retry after the request interval")
    f.Step(.02)
    check(f.Attempts==0,"feedback timeout alone cannot bypass a gun's reload window")
    f.Step(.75)
    check(f.Attempts==1,"unanswered feedback cannot stall the next shot beyond gun readiness")
    f=fixture(); f.State.SetTriggerbot(true); f.Send=false; f.Step(); f.Blocked=true; f.Step()
    check(f.Bot.BeforePause=="No clear on-screen shot" and f.Bot.LastAimCheck.Message=="No clear on-screen shot","pause preserves last rejection")
    f=fixture(); f.State.SetTriggerbot(true); f.ThrowError=true; f.Step()
    check(not f.State.Config.Triggerbot and f.Bot.Shots==0 and f.Bot.Status:find("injected failure",1,true),"callback failure stops trigger")
    f=fixture(); f.State.SetTriggerbot(true); f.Send=nil; f.Step(.01); f.Step(.004)
    check(f.Attempts==1 and f.Bot.NilGunChecks==1 and f.Bot.SkippedGunChecks==1,
        "a nil gun helper return does not cause expensive per-frame target rescans")
    f.Send=true; f.Step(.03)
    check(f.Attempts==2 and f.Bot.Shots==1,
        "a temporarily unavailable firing helper retries promptly when it becomes ready")
end
do
    local f=fixture(); f.State.SetTriggerbot(true)
    f.TargetEligible=false
    f.Step(1/60)
    check(f.Bot.AimChecks==0 and f.Attempts==0
        and f.Bot.Status=="Waiting for an eligible gun opponent",
        "trigger skips expensive gun targeting when no eligible opponent is known")
    f.TargetEligible=true; f.Step(.026)
    check(f.Attempts==1 and f.Bot.Shots==1,
        "new eligible opponent is acquired promptly without an unnecessary target scan")
end
do
    local f=fixture(); f.EnableKnife(); f.Step(1/60)
    check(f.Attempts==1 and f.Bot.Stabs==1 and f.Contacts==1 and f.ContactPart==f.Target.Character.Head,
        "knife reacts on first frame to visible nearby target without cursor contact")
    check(not f.State.Config.Triggerbot and f.SentTarget==f.Target,"knife mode stays independent")
    f.Hold(10); check(f.Attempts==1,"fast knife acquisition respects cooldown")
    f.Step(.9); check(f.Attempts==2,"knife rechecks fresh target after cooldown")
    f=fixture(); f.EnableKnife(); f.Send=false; f.Step()
    check(f.Bot.Stabs==0 and f.Contacts==0,"failed stab never reports contact")
end
for _,case in ipairs({
    {"offscreen opponent",function(f) f.OnScreen=false end},
    {"no eligible target",function(f) f.NoTarget=true end},
    {"dead target",function(f) f.Target.Alive=false end},
    {"protected target",function(f) f.Target.Excluded=true end},
    {"own target",function(f) f.Target=f.Own end},
    {"other murderer",function(f) f.Target.Role="Murderer" end},
    {"stale body part",function(f) f.Part=f.Target.Character.Head; f.Target.Character=f.Character(5) end},
    {"out of reach",function(f) f.Target.Character.HumanoidRootPart.Position=vec(7) end},
    {"blocked path",function(f) f.Clear=false end},
    {"charging throw",function(f) f.Record.Charging=true end},
    {"released throw",function(f) f.Record.LastThrow=f.Now end},
    {"wrong local role",function(f) f.Own.Role="Sheriff" end},
}) do
    local f=fixture(); f.EnableKnife(); case[2](f); f.Step()
    check(f.Attempts==0 and f.Contacts==0,"knife skips "..case[1])
end
do
    local f=fixture(); f.EnableKnife(); f.OnScreen=false; f.Step(); f.OnScreen=true; f.Step(.06)
    check(f.Attempts==1,"knife reacts on the next heartbeat when target becomes visible")
    f=fixture(); f.EnableKnife(); f.OnScreen=false; f.Step(.01); f.Step(.004)
    check(f.Selections==1 and f.Bot.SkippedKnifeChecks==1,
        "knife trigger does not repeat identical offscreen scans every frame")
    f.OnScreen=true; f.Step(.022)
    check(f.Attempts==1 and f.Bot.Stabs==1,"offscreen knife rejection retries within 25 ms")
    f=fixture(); f.EnableKnife(); f.OnScreen=false
    f.World.CurrentCamera={CFrame={Position=vec(0),LookVector=vec(1)}}
    f.Step(.01); f.OnScreen=true
    f.World.CurrentCamera.CFrame={Position=vec(0),LookVector=vec(-1)}
    f.Step(.001)
    check(f.Attempts==1,"camera rotation immediately rechecks knife visibility")
    f=fixture(); f.EnableKnife(); f.OnScreen=false
    for _=1,240 do f.Step(1/240) end
    check(f.Bot.KnifeChecks<=42 and f.Bot.SkippedKnifeChecks>=190,
        "240 Hz idle knife checks stay bounded near 40 Hz")
    f=fixture(); f.EnableKnife(); f.OnScreen=false
    f.Step(.01); f.State.SetKnifeTriggerbot(false); f.State.SetKnifeTriggerbot(true)
    f.OnScreen=true; f.Step(.001)
    check(f.Attempts==1,"turning knife triggerbot off and on clears a stale rejection")
    f=fixture(); f.EnableKnife(); f.OnScreen=false
    f.Step(.01); f.Callbacks[f.UIS.WindowFocusReleased](); f.Callbacks[f.UIS.WindowFocused]()
    f.OnScreen=true; f.Step(.001)
    check(f.Attempts==1,"focus return immediately retries knife targeting after stale rejection")
    f=fixture(); f.EnableKnife(); f.Send=false
    f.Step(.01); f.Step(.004)
    check(f.Attempts==1 and f.Bot.SkippedKnifeChecks==1,
        "failed knife contact cannot create a high-FPS repeated stab loop")
    f=fixture(); f.EnableKnife(); f.NoTarget=true; f.Step(.5)
    check(f.Attempts==0,"frame stall never fires at a cached knife target")
    f=fixture(); f.State.SetTriggerbot(true); f.Callbacks[f.UIS.WindowFocusReleased](); f.Step()
    check(f.Attempts==0,"unfocused window pauses firing")
    f.Callbacks[f.UIS.WindowFocused](); f.Step()
    check(f.Attempts==1 and f.ScreenOnly,"focus return recalculates screen-only shot")
    f=fixture(); f.Callbacks[f.UIS.WindowFocusReleased](); f.Step()
    check(f.Bot.Status=="Off","disabled trigger stays Off on focus changes")
    f=fixture(); f.State.SetTriggerbot(true); f.State.SetKnifeTriggerbot(true); installEmergencyStop({State=f.State})
    f.State.EmergencyStop(); f.Hold()
    check(not f.State.Config.Triggerbot and not f.State.Config.KnifeTriggerbot and f.Attempts==0,"emergency stop cancels both modes")
    f=fixture(); f.State.SetTriggerbot(true); f.State.Running=false; f.Step()
    check(f.Attempts==0,"unloaded script cannot fire")
end
do
    local f=fixture(); f.Own.Role="Survivor"; f.Target.Role="Zombie"
    f.Context.CanUseWeapon=function(kind) return kind=="Gun" end
    f.State.SetTriggerbot(true); f.Step()
    check(f.Attempts==1,"event gun role uses the shared capability adapter rather than requiring Sheriff")
    f=fixture(); f.EnableKnife();f.Own.Role="Zombie";f.Target.Role="Survivor"
    f.Context.CanUseWeapon=function(kind) return kind=="Knife" end
    f.Context.IsTarget=function(_,p) return p.Role=="Survivor" end
    f.Step()
    check(f.Attempts==1 and f.Contacts==1,"event knife role can stab an eligible opposite team")
    f.Target.Role="Zombie"; f.Step(1)
    check(f.Attempts==1,"conversion prevents a further trigger stab on the new teammate")
    f=fixture();f.Own.Role="Freezer";f.Context.CanUseWeapon=function() return false end
    f.State.SetTriggerbot(true);f.Step()
    check(f.Attempts==0,"capability refusal cannot fall back to an event gun role")
    f=fixture();f.State.Invis={Active=true,Busy=false};f.State.ExperimentalInvis={Active=true,Busy=false}
    f.State.SetTriggerbot(true);f.Step()
    check(f.Attempts==1 and f.State.Invis.Active and f.State.ExperimentalInvis.Active,"stable invisibility uses the ordinary gun trigger path without changing visibility state")
    f=fixture();f.EnableKnife();f.State.Invis={Active=true,Busy=false};f.State.Config.InvisibleKnife=true;f.Step()
    check(f.Attempts==1 and f.State.Invis.Active,"stable invisibility allows an explicitly enabled invisible knife trigger")
    f=fixture();f.EnableKnife();f.State.Invis={Active=true,Busy=false};f.State.Config.InvisibleKnife=false;f.Step()
    check(f.Attempts==0 and f.State.Invis.Active and f.Bot.Status=="Knife while invisible is off","invisible knife preference pauses input without revealing the character")
end
do
    local f=fixture(true)
    -- A native/manual send can precede weapon handler reconstruction. Only
    -- the shared send timestamp survives; automation must not send again.
    f.State.LastGunSentAt=f.Now
    f.Record.LastGun=-math.huge
    f.Step(.80)
    check(f.Attempts==0 and f.Bot.Status=="Waiting for gun cooldown",
        "gun trigger honors a prior manual send even after handler cooldown resets")
    f.Step(.71)
    check(f.Attempts==1 and f.Bot.Shots==1,
        "gun trigger becomes eligible once the shared gun cooldown expires")
end
do
    local f=fixture(); f.EnableKnife(); f.Step()
    check(f.Record.TriggerbotStab==true and f.Bot.CanContact()==true,
        "successful knife trigger marks its short contact window as automatic")
    f.State.SetKnifeTriggerbot(false)
    check(not f.Bot.CanContact() and f.Record.TriggerbotStabCancelled==true,
        "disabling knife trigger immediately blocks further automated touch reports")
    f.State.SetKnifeTriggerbot(true)
    check(f.Record.TriggerbotStabCancelled==true,
        "rapid off-on toggle cannot revive an old trigger swing")
    f.Blocked=true
    check(not f.Bot.CanContact(),
        "opening a menu or chat blocks pending trigger contact reports")
    f.Blocked=false
    f.Context.InputBlocked=function() error("transient UI state unavailable") end
    f.Record.TriggerbotStabCancelled=false
    check(not f.Bot.CanContact() and f.Record.TriggerbotStabCancelled==true,
        "a broken input-state probe fails closed instead of sending a delayed contact")
    f.Context.InputBlocked=function() return false end
    f.Record.TriggerbotStabCancelled=false
    f.Callbacks[f.UIS.WindowFocusReleased]()
    check(not f.Bot.CanContact() and f.Record.TriggerbotStabCancelled==true,
        "losing focus blocks contacts from an already started trigger swing")
    f.Callbacks[f.UIS.WindowFocused]()
    check(f.Record.TriggerbotStabCancelled==true,
        "returning focus cannot re-enable a cancelled old stab")
    f.State.Running=false
    check(not f.Bot.CanContact(),
        "unloading blocks outstanding automatic contact reports")
end
-- A shot held for a surer moment is recalculated about 25 times a second, not on every frame.
do
    local function asked(held)
        local f=fixture(true); f.Send=false
        local send=f.Context.SendGun
        f.Context.SendGun=function(...) f.Record.HoldSince=held and (f.Record.HoldSince or f.Now) or nil; return send(...) end
        for step=1,200 do
            f.Target.Character.HumanoidRootPart.Position=vec(5+step*.2)
            f.Step(.005)
        end
        return f
    end
    local f=asked(true)
    check(f.Attempts>=20 and f.Attempts<=26,("a held shot is recalculated about 25 times a second (%d)"):format(f.Attempts))
    check(asked(false).Attempts>f.Attempts*1.5,"a trigger that is still looking reacts faster than that")
    f.Send=true; f.Record.HoldSince=f.Now-3; f.Step(.005); f.Step(.04); f.Bot.NextGunScanAt=nil
    f.Context.SendGun=function(r) r.HoldSince=f.Now-3; f.Bot.Asked=true; return false end
    f.Record.LastGun,f.Bot.LastShot=-math.huge,-math.huge; f.Bot.GunRejection=nil; f.Step(.005)
    check(f.Bot.Asked and f.Bot.NextGunScanAt==nil,"an old hold does not slow the trigger down")
end
-- Insane: the nearest opponent in any direction, seen or not, as fast as the server allows.
local function insane(kind)
    local f=fixture(kind=="Gun",kind=="Knife")
    f.State.Config.InsaneTrigger,f.State.Config.SureShot,f.State.Config.KnifeAim=true,true,true
    f.State.Config.TargetSideShot,f.State.Config.KnifeTargetSideShot=true,true
    f.State.GunReload=2.35; f.State.Stats={KnifeRequests=0}
    f.OnScreen=false
    local far={Name="Far",Character=f.Character(60),Alive=true,Role=f.Target.Role}
    f.Context.Players={GetPlayers=function() return {f.Own,far,f.Target} end}
    local send=f.Context.SendGun
    f.Context.SendGun=function(r,p,strict,screen,direct) f.Direct=direct; return send(r,p,strict,screen) end
    f.Throws={}
    f.Context.ThrowKnife=function(_,p,strict,canRelease,direct)
        table.insert(f.Throws,{Player=p,Strict=strict,CanRelease=canRelease,Direct=direct}); return true
    end
    f.Far=far
    return f
end
do
    local f=insane("Gun"); f.Step()
    check(f.Attempts==1 and f.Preferred==f.Target and f.Strict==true and f.Direct==true and f.ScreenOnly==false,
        "with magic bullet on the trigger shoots straight at the nearest opponent without needing to see them")
    f.Hold(50)
    check(f.Attempts==1,"and does not waste a shot before the reload is over")
    f.Hold(12)
    check(f.Attempts==2,"but fires again as soon as it is")
    f.Target.Excluded=true; f.Hold(65)
    check(f.Attempts==3 and f.Preferred==f.Far,"an excluded player is never chosen")
    f.Far.Alive=false; f.TargetEligible=false; f.Hold(80)
    check(f.Attempts==3,"with nobody left it stays quiet")
end
do
    local f=insane("Gun"); f.State.Config.TargetSideShot=false; f.Step()
    check(f.Attempts==1 and f.Preferred==nil and f.ScreenOnly==true and not f.Direct,
        "with magic bullet off it only shoots opponents it can see")
    f=insane("Knife"); f.State.Config.KnifeTargetSideShot=false; f.EnableKnife(); f.Step()
    check(#f.Throws==1 and f.Throws[1].Player==nil and f.Throws[1].Strict and f.Throws[1].Direct==false,
        "with magic throw off it throws only where the knife has a clear way")
end
do
    local f=insane("Gun"); f.State.Config.InsaneTrigger=false; f.Step()
    check(f.Attempts==1 and f.Preferred==nil and f.ScreenOnly==true,"switched off, only visible opponents count again")
end
do
    local f=insane("Knife"); f.EnableKnife(); f.Far.Role="Innocent"; f.Step()
    check(#f.Throws==1 and f.Throws[1].Player==f.Target and f.Throws[1].Strict and f.Throws[1].Direct,
        "with nobody in reach of a stab it throws at the nearest opponent")
    check(f.Throws[1].CanRelease==f.Bot.CanContact,"losing focus or opening the menu stops the raised knife")
    f.Step()
    check(#f.Throws==2 and f.Throws[2].Player==f.Far,"somebody it could not reach waits behind the others")
    f.State.Stats.KnifeRequests+=1; f.Record.LastThrow=f.Now; f.Hold(40)
    check(#f.Throws==2,"throws respect the cooldown")
    f.OnScreen=true; f.Hold(20)
    check(f.Attempts>=1 and #f.Throws==2,"somebody within reach is stabbed instead")
end
do
    local f=insane("Knife"); f.EnableKnife(); f.OnScreen=true
    f.Target.Character.HumanoidRootPart.Position=vec(20); f.Step()
    check(f.Attempts==0,"a normal stab does not reach 20 studs")
    f=insane("Knife"); f.EnableKnife(); f.OnScreen=true; f.State.Reach=30
    f.Target.Character.HumanoidRootPart.Position=vec(20); f.Hold(20)
    check(f.Attempts>=1,"with the hitbox extension the trigger stabs that far")
end
print(passed.." triggerbot assertions passed")
