-- Source-extracted sendGun tests: fake remote only, no real weapon or server request.
local passed=0
local function check(ok,message) assert(ok,message);passed+=1 end
local COMBAT_QUERY_LIMIT=14000
local State,player,Players,weapon
local ready,alive,chooseTarget,aimPoint,clearPath,trimPendingGun
local sampleMotion=function() end
local RaycastParams={new=function() return {} end}
local screenPoint,screenVisible=Vector3.new(320,240,10),true
local camera={ViewportSize=Vector2.new(640,480),WorldToViewportPoint=function()
    return screenPoint,screenVisible
end}
local workspace={Raycast=function() return nil end,CurrentCamera=camera}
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
local torso={Position=Vector3.new(30,0,0)}
local targetChar={}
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
State={Running=true,Config={Aim=true,MagicBullet=true,TargetSideShot=true,TargetSideStuds=10,
    ConservativeGun=false},PendingGun={},Stats={SkippedGunShots=0,
    GunRequests=0,GunSendErrors=0,AimCalls=0,Redirects=0},Performance={LastSelectionMs=0},
    GunShotSequence=0}
State.IsCombatTarget=function() return true end
State.IsPlayerExcluded=function() return false end
State.ExcludedPlayerInShotPath=function() return false end
local cameraLosArgs={}
local cameraLosBlocked=false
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
clearPath=function() return true end
trimPendingGun=function() end
chooseTarget=function(_,origin,_,preferred)
    if preferred~=other then return nil end
    return {Player=other,Character=targetChar,Position=torso.Position,
        BodyPoint=torso.Position,CursorDistance=5,TimingCoverage=1,TimingPassed=5}
end
aimPoint=function(_,_,_,_,onScreenOnly)
    if onScreenOnly and (not screenVisible or not State.TriggerbotInFOV(screenPoint,320,240,100)) then
        return nil,nil,nil
    end
    return CFrame.new(torso.Position),other.Name,{Player=other,Character=targetChar,
        Position=torso.Position,BodyPoint=torso.Position,TimingCoverage=1,TimingPassed=5}
end
local ok=sendGun(record)
check(ok and #shots==1 and (shots[1].Origin.Position-Vector3.new(20,0,0)).Magnitude<.001,
    "opt-in manual gun shot submits a nearby target-side origin")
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
check(ok and #shots==3 and (shots[3].Origin.Position-Vector3.new(20,0,0)).Magnitude<.001,
    "opt-in automatic on-screen trigger can submit a target-side origin")
check(State.LastTargetSideScan.OnScreenOnly and State.LastTargetSideScan.Selected,
    "automatic experimental origin is marked selected only after target validation")
check(cameraLosArgs[#cameraLosArgs]==false,
    "experimental on-screen trigger checks projection without requiring camera line of sight")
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
check(ok==false and #shots==4 and State.LastTargetSideScan.ScreenRejected==1,
    "automatic mode respects the triggerbot FOV rather than shooting at offscreen candidates")
screenPoint=Vector3.new(320,240,10)
screenVisible=false
record.LastGun=-math.huge
ok=sendGun(record,nil,nil,true)
check(ok==false and #shots==4 and not State.LastTargetSideScan.Selected,
    "automatic experiment cannot target a character outside the camera projection")
screenVisible=true
State.Config.TargetSideStuds=20
record.LastGun=-math.huge
ok=sendGun(record)
check(ok and #shots==5 and (shots[5].Origin.Position-Vector3.new(10,0,0)).Magnitude<.001,
    "20-stud slider offset updates the actual outgoing origin")
check(State.LastTargetSideScan.RequestedStuds==20
    and State.LastTargetSideScan.SelectedStuds==20,
    "diagnostics report both requested and chosen stud distances")
State.Config.TargetSideStuds=1000
record.LastGun=-math.huge
ok=sendGun(record)
check(ok and #shots==6 and (shots[6].Origin.Position-Vector3.new(2,0,0)).Magnitude<.001,
    "1000-stud request shortens the forward origin for nearby targets")
check(State.LastTargetSideScan.RequestedStuds==1000
    and State.LastTargetSideScan.SelectedStuds==28,
    "large offsets retain the requested maximum while reporting the safe selected offset")
local savedChoose,savedAim=chooseTarget,aimPoint
chooseTarget=function() return nil end
aimPoint=function() return nil,nil,nil end
weapon={GetMouseTargetCFrame=function() return CFrame.new(0,30,0) end}
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok==false and #shots==6 and State.LastTargetSideScan.Selected==false,
    "P-mode clicks do not send unassisted wall shots when no eligible target is solved")
State.Config.TargetSideShot=false
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok==true and #shots==7 and shots[7].Target.Position.Y==30,
    "ordinary manual clicks preserve native cursor firing when P-mode is off")
chooseTarget,aimPoint=savedChoose,savedAim
local farTorso={Position=Vector3.new(80,0,0)}
local farRoot={Position=farTorso.Position,AssemblyLinearVelocity=Vector3.zero}
local farChar={}
function farChar:FindFirstChild(name)
    if name=="UpperTorso" then return farTorso end
    if name=="HumanoidRootPart" then return farRoot end
end
local far={Name="FarTarget",Character=farChar}
Players.GetPlayers=function() return {player,far,other} end
Players.FindFirstChild=function(_,name)
    return name==other.Name and other or name==far.Name and far or nil
end
chooseTarget=function(_,_,_,preferred)
    local chosenTorso=preferred==far and farTorso or torso
    return {Player=preferred,Character=preferred.Character,Position=chosenTorso.Position,
        BodyPoint=chosenTorso.Position,TimingCoverage=1,TimingPassed=5,
        CursorDistance=preferred==far and 0 or 200}
end
State.Config.TargetSideShot=true
State.Config.TargetSideStuds=10
screenVisible=false
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==8 and State.LastRequest.Target==other.Name,
    "manual P-mode chooses nearer valid murderer even if cursor favors an offscreen farther target")
workspace.Raycast=function() return {Instance="solid wall"} end
local cameraChecks=#cameraLosArgs
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==9 and shots[9].Origin.Position.Magnitude<.001,
    "manual P-mode uses real muzzle if alternate origins are blocked but a normal ray is valid")
check(State.LastRequest.Target==other.Name and State.LastTargetSideScan.OpenOrigin==0,
    "off-angle real-muzzle fallback chooses nearest eligible opponent rather than cursor position")
check(State.LastTargetSideScan.FallbackMuzzle and State.LastTargetSideScan.Status:find("real-muzzle",1,true),
    "experimental feedback distinguishes original-muzzle fallback from an alternate-source shot")
check(#cameraLosArgs==cameraChecks,
    "manual P-mode never consults camera line of sight for its selected opponent")
workspace.Raycast=function() return nil end
screenVisible=true
State.Config.SheriffPScreenOnly=true
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==10 and State.LastRequest.Target==other.Name,
    "Sheriff screen-only P-mode still chooses the nearer visible murderer without cursor proximity")
screenVisible=false
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok==false and #shots==10 and State.LastTargetSideScan.ScreenRejected>=1,
    "Sheriff screen-only P-mode refuses opponents outside the camera frame")
screenVisible=true
cameraLosBlocked=true
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok==false and #shots==10 and State.LastTargetSideScan.Status:find("visibly on screen",1,true),
    "Sheriff screen-only P-mode refuses a camera-obscured player even if their ESP marker is on screen")
cameraLosBlocked=false
State.Config.SheriffPScreenOnly=false
screenVisible=false
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==11 and State.LastRequest.Target==other.Name,
    "disabling Sheriff screen-only restriction restores any-angle P-mode manually")
State.Config.UnlimitedCombatRange=true
Players.GetPlayers=function() return {player,other} end
torso.Position=Vector3.new(7000,0,0)
targetRoot.Position=torso.Position
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and #shots==12 and State.LastTargetSideScan.RequestedStuds==COMBAT_QUERY_LIMIT
    and State.LastTargetSideScan.OpenOrigin>0,
    "unlimited gun experiment tests local candidate origins for a 7000-stud opponent")
check((shots[12].Origin.Position-torso.Position).Magnitude<=100+.01,
    "unlimited mode tries short stable origins before large experimental displacement")
State.Config.UnlimitedCombatRange=false
record.LastGun=-math.huge
ok=sendGun(record,nil,false,false)
check(ok and State.LastTargetSideScan.OpenOrigin==0,
    "old capped mode still rejects target-side geometry beyond its ordinary range")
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
        BodyPoint=torso.Position,TimingCoverage=1,TimingPassed=5,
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
print(passed.." target-side gun sending assertions passed")
