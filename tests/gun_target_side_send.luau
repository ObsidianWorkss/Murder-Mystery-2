-- Source-extracted sendGun tests: fake remote only, no real weapon or server request.
local passed=0
local function check(ok,message) assert(ok,message);passed+=1 end
local COMBAT_QUERY_LIMIT=14000
local State,player,Players,weapon
local delayed={}
local spawned={}
local task={delay=function(_,callback) table.insert(delayed,callback) end,
    spawn=function(callback) table.insert(spawned,callback) end,
    wait=function(seconds) local till=os.clock()+seconds; while os.clock()<till do end end}
local ready,alive,chooseTarget,aimPoint,clearPath,trimPendingGun
local sampleMotion=function() end
local bodyHit=true
local blockAlternate=false
local blockRealMuzzle=false
local env={}
State={Config={},Stats={},OpenView=function(point,from,char) return clearPath(from,point,char) end,SeenTarget=function() return nil end,BulletLineClean=function() return true end}
local function sampleRayHitsBody() return bodyHit end
-- INSERT_TIMING_EVIDENCE
local RaycastParams={new=function() return {} end}
local OverlapParams={new=function() return {} end}
local screenPoint,screenVisible=Vector3.new(320,240,10),true
local camera={ViewportSize=Vector2.new(640,480),WorldToViewportPoint=function()
    return screenPoint,screenVisible
end}
local workspace={Raycast=function() return nil end,CurrentCamera=camera,
    GetPartBoundsInRadius=function() return {} end}
-- INSERT_GUN_HANDLER
local char={}
local attachment={WorldCFrame=CFrame.new(0,0,0),WorldPosition=Vector3.zero}
local root={CFrame=CFrame.new(0,0,0),Position=Vector3.zero,
    AssemblyLinearVelocity=Vector3.zero}
function root:FindFirstChild(name) return name=="GunRaycastAttachment" and attachment or nil end
function char:FindFirstChild(name)
    if name=="HumanoidRootPart" then return root end
    if name=="Head" then return {Position=Vector3.zero} end
    return nil
end
local targetRoot={Position=Vector3.new(30,0,0),AssemblyLinearVelocity=Vector3.zero}
local targetChar={}
local torso={Position=Vector3.new(30,0,0),Name="UpperTorso",Parent=targetChar,
    CanQuery=true,Transparency=0,Size=Vector3.new(2,2,1)}
function torso:IsA(name) return name=="BasePart" end
torso.CFrame=CFrame.new(torso.Position)
function targetChar:FindFirstChild(name)
    if name=="UpperTorso" then return torso end
    if name=="HumanoidRootPart" then return targetRoot end
    return nil
end
local other={Name="ExampleTarget",Character=targetChar}
player={Character=char}
Players={GetPlayers=function() return {player,other} end}
function Players:FindFirstChild(name) return name==other.Name and other or nil end
local shots={}
local remote={}
function remote:IsA(name) return name=="RemoteEvent" end
function remote:FireServer(origin,target) table.insert(shots,{Origin=origin,Target=target}) end
local item={Enabled=true,Parent=char}
function item:FindFirstChild(name) return name=="Shoot" and remote or nil end
local record={Item=item,Kind="Gun",Active=true,LastGun=-math.huge}
State.Running=true
State.Config={Aim=true,MagicBullet=true,TargetSideShot=true,TargetSideStuds=10,
    ConservativeGun=false}
State.PendingGun={}
State.Stats={SkippedGunShots=0,GunRequests=0,GunSendErrors=0,AimCalls=0,Redirects=0}
State.Performance={LastSelectionMs=0}
State.GunShotSequence=0
State.GunAimAnchor=function() return Vector2.new(320,240),"CameraCenter" end
State.IsGhostMurderer=function() return false end
State.GunTargetBodyEligible=function(char,part)
    return part~=nil and part.Parent==char and part:IsA("BasePart")
        and part.CanQuery and part.Transparency<1
end
State.IsCombatTarget=function() return true end
State.IsPlayerExcluded=function() return false end
State.ExcludedPlayerInShotPath=function() return false end
local cameraLosArgs={}
local cameraLosBlocked=false
local muzzleToCandidateChecks=0
State.IsAimPointOnScreen=function(_,char)
    table.insert(cameraLosArgs,char or false)
    return screenVisible and (not char or not cameraLosBlocked)
        and screenPoint.X>=0 and screenPoint.X<640 and screenPoint.Y>=0 and screenPoint.Y<480
end
State.TriggerbotScreenPolicy=function() return 320,240,100 end
State.TriggerbotInFOV=function(point,cx,cy,radius)
    return (point.X-cx)^2+(point.Y-cy)^2<=radius^2
end
State.CreateGunPathSnapshot=function() return nil end
ready=function() return true end
alive=function() return true end
clearPath=function(origin,point)
    if origin.X==0 and origin.Y==0 and origin.Z==0 and point
        and (point-torso.Position).Magnitude>.001 and point.Magnitude>.001 then
        muzzleToCandidateChecks+=1
    end
    if blockRealMuzzle and origin.Magnitude<.001 then return false end
    return not blockAlternate or origin.X==0
end
trimPendingGun=function() end
chooseTarget=function(_,origin,_,preferred)
    if preferred~=other then return nil end
    return {Player=other,Character=targetChar,Position=torso.Position,
        BodyPoint=torso.Position,AimPart="UpperTorso",CursorDistance=5,TimingCoverage=1,TimingPassed=5}
end
aimPoint=function(_,_,_,_,onScreenOnly)
    if onScreenOnly and (not screenVisible or not State.TriggerbotInFOV(screenPoint,320,240,100)) then
        return nil,nil,nil
    end
    return CFrame.new(torso.Position),other.Name,{Player=other,Character=targetChar,
        Position=torso.Position,BodyPoint=torso.Position,AimPart="UpperTorso",TimingCoverage=1,TimingPassed=5}
end
local ok=sendGun(record)
check(ok and #shots==1
    and (shots[1].Origin.Position-torso.Position).Magnitude<=10.01
    and State.LastTargetSideScan.SelectedStuds==3,
    "opt-in manual gun shot submits shortest validated local origin, not a stale fixed offset")
check(muzzleToCandidateChecks==1,
    "P origin search raycasts the real muzzle corridor once for the selected candidate")
check(State.LastRequest.OriginMode=="TargetSideExperimental"
    and State.LastGunFeedback.OriginMode=="TargetSideExperimental",
    "experimental origin is recorded for matching server feedback")
State.Config.TargetSideShot=false
record.LastGun=-math.huge
ok=sendGun(record)
check(ok and #shots==2 and shots[2].Origin.Position.Magnitude<.001,
    "opt-out uses the real muzzle without changing normal gun aim")
State.Config.TargetSideShot=true
record.LastGun=-math.huge
ok=sendGun(record,nil,nil,true)
check(ok and #shots==3 and (shots[3].Origin.Position-torso.Position).Magnitude<=10.01,
    "P trigger uses the nearest locally validated origin, even if on-screen was requested")
check(not State.LastTargetSideScan.OnScreenOnly and State.LastTargetSideScan.Selected,
    "P trigger explicitly removes the viewport-only restriction")
check(State.Stats.GunRequests==3,"each manual or trigger shot sends exactly one request")
State.Config.TargetSideShot=false
record.LastGun=-math.huge
ok=sendGun(record,nil,nil,true)
check(ok and #shots==4 and shots[4].Origin.Position.Magnitude<.001,
    "automatic trigger keeps native muzzle origin when experiment is disabled")
check(cameraLosArgs[#cameraLosArgs]==targetChar,
    "ordinary on-screen shots retain camera visibility requirements")
State.Config.TargetSideShot=true
screenPoint=Vector3.new(600,240,10)
record.LastGun=-math.huge
ok=sendGun(record,nil,nil,true)
check(ok and #shots==5 and State.LastTargetSideScan.ScreenRejected==0,
    "P mode does not incorrectly impose the ordinary trigger's screen-center FOV")
screenPoint=Vector3.new(320,240,10)
screenVisible=false
record.LastGun=-math.huge
ok=sendGun(record,nil,nil,true)
check(ok and #shots==6 and State.LastTargetSideScan.Selected
    and State.LastRequest.Mode=="MagicBullet",
    "P trigger can retain an eligible opponent after leaving the camera projection")
screenVisible=true
State.Config.TargetSideStuds=20
record.LastGun=-math.huge
ok=sendGun(record)
check(ok and #shots==7 and (shots[7].Origin.Position-torso.Position).Magnitude<=20.01,
    "20-stud P limit retains a short safe origin instead of forcing full displacement")
check(State.LastTargetSideScan.RequestedStuds==20
    and State.LastTargetSideScan.SelectedStuds<=20,
    "diagnostics distinguish requested maximum from the shorter validated source")
State.Config.TargetSideStuds=1000
record.LastGun=-math.huge
ok=sendGun(record)
check(ok and #shots==8 and (shots[8].Origin.Position-torso.Position).Magnitude<=1000,
    "large P offset request still selects only locally clear origins")
check(State.LastTargetSideScan.RequestedStuds==1000
    and State.LastTargetSideScan.SelectedStuds<=1000,
    "large P offsets retain requested maximum but report actual source distance")
local savedChoose,savedAim=chooseTarget,aimPoint
chooseTarget=function() return nil end
aimPoint=function() return nil,nil,nil end
weapon={GetMouseTargetCFrame=function() return CFrame.new(0,30,0) end}
local beforeFallbackShots=#shots
bodyHit=false
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok==false and #shots==beforeFallbackShots and not State.LastTargetSideScan.Selected,
    "P-mode clicks refuse a target without either a solved ray or verified real-body intersection")
State.Config.TargetSideShot=false
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok==true and #shots==beforeFallbackShots+1 and shots[#shots].Target.Position.Y==30,
    "ordinary manual clicks preserve native cursor firing when P-mode is off")
bodyHit=true
chooseTarget,aimPoint=savedChoose,savedAim
local farChar={}
local farTorso={Position=Vector3.new(80,0,0),Name="UpperTorso",Parent=farChar,
    CanQuery=true,Transparency=0,Size=Vector3.new(2,2,1)}
function farTorso:IsA(name) return name=="BasePart" end
local farRoot={Position=farTorso.Position,AssemblyLinearVelocity=Vector3.zero}
function farChar:FindFirstChild(name)
    if name=="UpperTorso" then return farTorso end
    if name=="HumanoidRootPart" then return farRoot end
end
local far={Name="FarTarget",Character=farChar}
Players.GetPlayers=function() return {player,far,other} end
Players.FindFirstChild=function(_,name)
    return name==other.Name and other or name==far.Name and far or nil
end
chooseTarget=function(_,origin,_,preferred)
    if not preferred then return nil end
    local chosenTorso=preferred==far and farTorso or torso
    if (chosenTorso.Position-origin).Magnitude>(State.Config.UnlimitedCombatRange
        and COMBAT_QUERY_LIMIT or State.Config.MaxRange or 1000) then return nil end
    return {Player=preferred,Character=preferred.Character,Position=chosenTorso.Position,
        BodyPoint=chosenTorso.Position,AimPart="UpperTorso",TimingCoverage=1,TimingPassed=5,
        CursorDistance=preferred==far and 0 or 200}
end
State.Config.TargetSideShot=true
State.Config.TargetSideStuds=10
screenVisible=false
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==beforeFallbackShots+2 and State.LastRequest.Target==other.Name,
    "manual P-mode chooses nearer valid murderer even if cursor favors an offscreen farther target")
blockAlternate=true
local cameraChecks=#cameraLosArgs
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==beforeFallbackShots+3 and shots[#shots].Origin.Position.Magnitude<.001,
    "manual P-mode uses real muzzle if alternate origins are blocked but a normal ray is valid")
check(State.LastRequest.Target==other.Name and State.LastTargetSideScan.OpenOrigin==0,
    "off-angle real-muzzle fallback chooses nearest eligible opponent rather than cursor position")
check(State.LastTargetSideScan.FallbackMuzzle and State.LastTargetSideScan.Status:find("real-muzzle",1,true),
    "experimental feedback distinguishes original-muzzle fallback from an alternate-source shot")
check(#cameraLosArgs==cameraChecks,
    "manual P-mode never consults camera line of sight for its selected opponent")
blockAlternate=false
screenVisible=true
State.Config.SheriffPScreenOnly=true
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==beforeFallbackShots+4 and State.LastRequest.Target==other.Name,
    "legacy Sheriff screen-only preference does not override explicit P any-angle selection")
screenVisible=false
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==beforeFallbackShots+5 and State.LastTargetSideScan.ScreenRejected==0,
    "P any-angle selection remains available with an opponent offscreen")
screenVisible=true
cameraLosBlocked=true
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==beforeFallbackShots+6,
    "P any-angle selection uses independent source geometry, not camera-only LOS")
cameraLosBlocked=false
State.Config.SheriffPScreenOnly=false
screenVisible=false
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==beforeFallbackShots+7 and State.LastRequest.Target==other.Name,
    "disabling Sheriff screen-only restriction restores any-angle P-mode manually")
State.Config.UnlimitedCombatRange=true
Players.GetPlayers=function() return {player,other} end
torso.Position=Vector3.new(7000,0,0)
targetRoot.Position=torso.Position
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==beforeFallbackShots+8 and State.LastTargetSideScan.RequestedStuds==COMBAT_QUERY_LIMIT
    and State.LastTargetSideScan.OpenOrigin>0,
    "unlimited gun experiment tests local candidate origins for a 7000-stud opponent")
check((shots[#shots].Origin.Position-torso.Position).Magnitude<=100+.01,
    "unlimited mode tries short stable origins before large experimental displacement")
State.Config.UnlimitedCombatRange=false
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(not ok and #shots==beforeFallbackShots+8 and State.LastTargetSideScan.OpenOrigin==0,
    "capped P mode refuses out-of-range shots instead of requesting a remote from 7000 studs")
-- Smart ordinary click uses the reliable gun solver without relocating the
-- muzzle. Only fake RemoteEvent requests are collected by this test.
local beforeSmartShots=#shots
torso.Position=Vector3.new(30,0,0)
targetRoot.Position=torso.Position
State.Config.TargetSideShot=false
State.Config.SmartNormalShot=true
State.Config.ConservativeGun=true
screenVisible=true
cameraLosBlocked=false
local smartSolves=0
chooseTarget=function(kind,origin,item,preferred,strict,onScreenOnly)
    smartSolves+=1
    if kind~="Gun" or preferred~=other or strict~=true or onScreenOnly~=false
        or origin.Magnitude>.01 then return nil end
    return {Player=other,Character=targetChar,Position=torso.Position,
        BodyPoint=torso.Position,AimPart="UpperTorso",TimingCoverage=1,TimingPassed=5,
        ExposureQuality=2,CursorDistance=600}
end
aimPoint=function() error("Smart normal mode must not use the ordinary cursor selector") end
weapon={GetMouseTargetCFrame=function()
    error("Smart normal mode must never request a native wall cursor point")
end}
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==beforeSmartShots+1 and shots[#shots].Origin.Position.Magnitude<.001,
    "smart normal shot fires from actual muzzle even when the cursor is nowhere near the target")
check(State.LastRequest.Mode=="SmartNormalShot" and State.LastRequest.Target==other.Name
    and State.LastSmartGunScan.Selected and smartSolves>=1,
    "normal shot records the strict target solution instead of a fabricated Magic Bullet origin")
chooseTarget=function() return nil end
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(not ok and #shots==beforeSmartShots+1
    and State.LastSmartGunScan.Status:find("no clear predicted body ray",1,true),
    "no clear smart solution holds the shot instead of consuming a cooldown on a wall")
cameraLosBlocked=true
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(not ok and #shots==beforeSmartShots+1 and State.LastSmartGunScan.OnScreen==0,
    "smart normal shots never acquire an occluded Sheriff target")
cameraLosBlocked=false
State.IsPlayerExcluded=function(who) return who==other end
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(not ok and #shots==beforeSmartShots+1 and State.LastSmartGunScan.Eligible==0,
    "smart normal shots do not shoot a protected opponent")
State.IsPlayerExcluded=function() return false end
State.Config.SmartNormalShot=false
aimPoint=function() return nil,nil,nil end
weapon={GetMouseTargetCFrame=function() return CFrame.new(0,12,0) end}
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==beforeSmartShots+2 and State.LastRequest.Mode=="ManualCursor",
    "disabling Smart Normal Shots explicitly restores ordinary manual cursor firing")
State.Config.TargetSideShot=true
State.Config.ConservativeGun=false
State.Config.UnlimitedCombatRange=false
blockRealMuzzle=true
chooseTarget=function(_,origin,_,preferred)
    if preferred~=other or not clearPath(origin,torso.Position) then return nil end
    return {Player=other,Character=targetChar,Position=torso.Position,
        BodyPoint=torso.Position,AimPart="UpperTorso",TimingCoverage=1,TimingPassed=5}
end
local previousPRequests=#shots
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==previousPRequests+1
    and State.LastRequest.OriginMode=="TargetSideExperimental"
    and State.LastTargetSideScan.Selected
    and not State.LastTargetSideScan.FallbackMuzzle,
    "P virtual gun source survives real-muzzle cover without unsafe real-origin fallback")
blockRealMuzzle=false
-- Full-screen trigger is camera/body driven. An off-window free pointer must
-- neither consume a cooldown nor block a valid on-screen automatic shot;
-- center-FOV and manual firing still require a valid cursor sample.
State.Config.TargetSideShot=false
State.Config.GunTriggerMode="Full screen"
State.GunAimAnchor=function() return nil,"CursorOutsideViewport" end
aimPoint=function(_,_,_,_,screenOnly)
    if not screenOnly then return nil,nil,nil end
    return CFrame.new(torso.Position),other.Name,{Player=other,Character=targetChar,
        Position=torso.Position,BodyPoint=torso.Position,AimPart="UpperTorso",
        TimingCoverage=1,TimingPassed=5}
end
local fullScreenBefore=#shots
record.LastGun=-math.huge
ok=sendGun(record,nil,nil,true)
check(ok and #shots==fullScreenBefore+1 and State.LastRequest.Target==other.Name,
    "full-screen trigger can fire at a verified visible opponent without an on-window mouse pointer")
State.Config.GunTriggerMode="Center FOV"
record.LastGun=-math.huge
ok=sendGun(record,nil,nil,true)
check(not ok and #shots==fullScreenBefore+1,
    "center-FOV trigger never bypasses its cursor requirement")
State.Config.GunTriggerMode="Full screen"
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(not ok and #shots==fullScreenBefore+1,
    "manual gun shots still reject a free cursor outside the game viewport")
-- Magic bullet shot line: one request, from the planned start, aimed through every covered position.
State.Config.TargetSideShot,State.Config.HybridGunRaycast=true,true
State.GunAimAnchor=function() return Vector2.new(320,240),"Mouse" end
local coverage,laneFree=.95,true
local plainFrame=torso.CFrame
torso.CFrame={Position=torso.Position,PointToObjectSpace=function(_,point) return point-torso.Position end}
local lineStart,lineEnd=Vector3.new(30,0,-8),Vector3.new(30,0,6)
State.PlanVirtualShot=function(kind,_,target,_,_,_,current)
    check(kind=="Gun" and target==other,"the line is planned for the selected opponent")
    return {Frame=CFrame.new(lineStart),Origin=lineStart,Point=torso.Position,Coverage=coverage,Current=current and .4 or 0,
        Studs=8,Solution={Player=other,Character=targetChar,Position=torso.Position,BodyPoint=torso.Position,
            AimPart="UpperTorso",TimingCoverage=1,TimingPassed=5,ValidationMode="ShotLine",ShotFinish=lineEnd}}
end
local pathClear=State.GunPathClear
State.GunPathClear=function(_,_,point) return laneFree or point~=lineEnd end
local function fire(trigger) local before=#shots; record.LastGun=-math.huge; sendGun(record,nil,false,trigger); return #shots-before,shots[#shots] end
local sentCount,last=fire(false)
check(sentCount==1 and last.Origin.Position==lineStart and last.Target.Position==lineEnd,
    "one request covers the whole line instead of a single point")
laneFree=false
sentCount,last=fire(false)
check(sentCount==1 and last.Target.Position==torso.Position,"someone standing behind the target stops the extended aim")
laneFree,coverage=true,.6
-- A click that waits for a better moment can be lost, so none ever does.
check(fire(false)==1 and #delayed==0,"an unsure click fires at once")
check(fire(true)==1 and #delayed==0,"and so does the automatic trigger")
coverage=.41
sentCount,last=fire(false)
check(sentCount==1 and last.Target.Position~=lineEnd,"a line that is no better leaves the original shot alone")
-- The same line with magic bullet switched off: ordinary aim keeps its target but starts beside them.
State.Config.TargetSideShot,coverage=false,.95
local function aimed() return CFrame.new(torso.Position),other.Name,{Player=other,Character=targetChar,Position=torso.Position,
    BodyPoint=torso.Position,AimPart="UpperTorso",TimingCoverage=1,TimingPassed=5} end
local oldAim=aimPoint; aimPoint=aimed
sentCount,last=fire(false)
check(sentCount==1 and last.Origin.Position==lineStart and last.Target.Position==lineEnd,"ordinary aim uses the best start point too")
coverage=.55
check(fire(false)==1 and #delayed==0,"ordinary aim never holds an unsure click back either")
coverage=.3
sentCount,last=fire(false)
check(sentCount==1 and last.Origin.Position~=lineStart,"without a better start point ordinary aim fires from the gun")
-- Magic bullet goes through walls. With it off they count, for the shot and for its start point.
local wall,clear=true,nil
local oldPlan,oldClear,oldFree=State.PlanVirtualShot,clearPath,State.ShotStartFree
clearPath=function(from,to) return not (wall and from.X<20 and to.X>20) end
State.ShotStartFree=function() return true end
State.PlanVirtualShot=function(kind,item,target,muzzle,studs,check,current)
    clear=check
    return check(lineStart,torso.Position,lineEnd,targetChar) and oldPlan(kind,item,target,muzzle,studs,check,current) or nil
end
coverage=.95
local function straight(magic)
    State.Config.TargetSideShot=magic
    local before=#shots; record.LastGun=-math.huge
    sendGun(record,other,true,false,true)
    return #shots-before,shots[#shots]
end
aimPoint=function() return nil end
sentCount,last=straight(true)
check(sentCount==1 and last.Origin.Position==lineStart,"magic bullet hits a chosen player behind a wall")
check(straight(false)==0,"with magic bullet off nobody behind a wall is shot")
aimPoint=aimed; wall=false
sentCount,last=straight(false)
check(sentCount==1 and last.Origin.Position==lineStart,"in the open the best start point is still used")
wall=true
check(clear(lineStart,torso.Position,lineEnd,targetChar)==false,"but never one on the other side of a wall")
-- Invisible parts stop the server's bullet.
wall=false; aimPoint=aimed
local clean,tried={},0
State.BulletLineClean=function(from) tried+=1; return clean[from.X]==true end
State.PlanVirtualShot=function(kind,item,target,muzzle,studs,check,current)
    for _,spot in ipairs({lineStart,lineStart+Vector3.new(1,0,0)}) do
        if check(spot,torso.Position,lineEnd,targetChar) then
            local plan=oldPlan(kind,item,target,muzzle,studs,check,current)
            plan.Origin,plan.Frame=spot,CFrame.new(spot)
            return plan
        end
    end
end
clean[lineStart.X+1]=true
sentCount,last=fire(false)
check(sentCount==1 and last.Origin.Position.X==lineStart.X+1,"a start point with nothing invisible in the way is preferred")
clean[lineStart.X+1]=nil
sentCount,last=fire(false)
check(sentCount==1 and last.Origin.Position==lineStart,"when there is none the shot still leaves")
State.BulletLineClean=function() return true end
State.PlanVirtualShot=function(kind,item,target,muzzle,studs,check,current)
    clear=check
    return check(lineStart,torso.Position,lineEnd,targetChar) and oldPlan(kind,item,target,muzzle,studs,check,current) or nil
end
-- Somebody you can see, while a hat, a coin or another player spoils the line from the gun itself.
local seenArgs
State.SeenTarget=function(kind,preferred,onScreen) seenArgs={kind,preferred,onScreen}; return other end
wall=false; aimPoint=function() return nil end
sentCount,last=fire(false)
check(sentCount==1 and last.Origin.Position==lineStart and seenArgs[1]=="Gun" and seenArgs[2]==nil and seenArgs[3]==true,
    "a click at somebody in plain view fires from beside them when the gun has no clean line")
sentCount,last=straight(false)
check(sentCount==1 and seenArgs[2]==other,"an automatic shot does the same, at its own target only")
wall=true
check(straight(false)==0,"an automatic shot never starts on the other side of a wall")
sentCount,last=fire(false)
check(sentCount==1 and last.Origin.Position.Magnitude<.001,"and a click then leaves from the gun, at your cursor")
State.SeenTarget=function() return nil end
State.NearestOpponent=function(kind) return kind=="Gun" and other or nil end
State.Config.TargetSideShot,aimPoint=true,function() return nil end
sentCount,last=fire(false)
check(sentCount==1 and last.Origin.Position==lineStart,"a click with magic bullet on goes straight for the nearest opponent")
-- A murderer tightly between solid parts: only the start point right beside them gets through.
local excludedInPath=State.ExcludedPlayerInShotPath
local asked={}
State.ShotStartFree=function() return false end
local tight=true
clearPath=function(from,to) return not tight or (from-lineStart).Magnitude<.1 or (to-lineStart).Magnitude<.1 end
State.PlanVirtualShot=function(kind,item,target,muzzle,studs,check,current,enclosed)
    table.insert(asked,enclosed==true)
    return check(lineStart,torso.Position,lineEnd,targetChar) and oldPlan(kind,item,target,muzzle,studs,check,current) or nil
end
sentCount,last=straight(true)
check(sentCount==1 and last.Origin.Position==lineStart and asked[#asked] and not asked[1],
    "the sheriff aura reaches a murderer between solid parts, after trying the open start points")
tight=false
sentCount,last=fire(false)
check(sentCount==1 and last.Origin.Position~=lineStart,"a click keeps using the normal search when that finds a start point")
local oldBounds=workspace.GetPartBoundsInRadius
workspace.GetPartBoundsInRadius=function() return {torso} end
tight=true
sentCount,last=fire(false)
check(State.LastTargetSideScan.OpenOrigin==0,"between solid parts the normal search finds no start point")
check(sentCount==1 and last.Origin.Position==lineStart and State.LastTargetSideScan.Enclosed,"and gets to that murderer as well when it does not")
workspace.GetPartBoundsInRadius=oldBounds
State.ExcludedPlayerInShotPath=function() return true end
check(straight(true)==0,"but never through a protected player")
State.ExcludedPlayerInShotPath=excludedInPath
table.clear(asked)
check(straight(false)==0 and not table.find(asked,true),"with magic bullet off it is not even tried")
State.Config.TargetSideShot=true
-- The aura may ask before the game shows the gun as ready, nobody else.
State.ShotStartFree=function() return true end
item.Enabled=false
check(straight(true)==0,"a locked gun does not fire")
State.EarlyGun=record
check(straight(true)==1,"except for the aura's early shot")
State.EarlyGun,item.Enabled=nil,true
State.NearestOpponent,State.PlanVirtualShot,clearPath,State.ShotStartFree=nil,oldPlan,oldClear,oldFree
State.Config.TargetSideShot=false
aimPoint=oldAim
-- The server drops a shot sent while the gun reloads.
local reload=State.GunReload
check(reload>=2.308 and reload<=2.5,"the reload covers the 2.308 s the server was measured to need")
State.GunReload=.2
local function click(...) local before=#shots; sendGun(record,...); return #shots-before end
record.LastGun=-math.huge
check(click()==1,"a click with a loaded gun fires")
local firedAt=record.LastGun
task.wait(.11)
check(click()==0 and record.LastGun==firedAt,"a click during the reload is not wasted on the server and does not restart the wait")
click(); click()
check(#spawned==1,"more clicks do not line up more shots")
check(click(other,true)==0 and click(nil,nil,true)==0 and #spawned==1,"automatic shots wait for the reload by themselves")
local before=#shots
spawned[1]()
check(#shots==before+1 and record.LastGun-firedAt>=.2 and record.LastGun-firedAt<.3,"the click fires the moment the gun is ready")
task.wait(.11); click(); before=#shots
check(#spawned==2,"the next click waits again")
record.LastGun=os.clock()
spawned[2]()
check(#shots==before,"a click does not fire late when another shot used the reloaded gun")
State.GunReload=reload; record.LastGun=-math.huge
State.PlanVirtualShot,State.GunPathClear=nil,pathClear
State.Config.HybridGunRaycast,torso.CFrame=nil,plainFrame
print(passed.." target-side gun sending assertions passed")
