local passed=0
local function check(condition,message)
    assert(condition,message)
    passed+=1
    print("PASS: "..message)
end
local vectorMeta={}
local function vec(x,y,z) return setmetatable({X=x,Y=y,Z=z},vectorMeta) end
vectorMeta.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vectorMeta.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
vectorMeta.__mul=function(a,b)
    if type(a)=="number" then return vec(a*b.X,a*b.Y,a*b.Z) end
    return vec(a.X*b,a.Y*b,a.Z*b)
end
vectorMeta.__index=function(v,k)
    if k=="Magnitude" then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) end
    if k=="Unit" then
        local mag=math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z)
        return mag>0 and vec(v.X/mag,v.Y/mag,v.Z/mag) or vec(0,0,0)
    end
end
local frameMeta={}
frameMeta.__index=frameMeta
local function frame(pos) return setmetatable({Position=pos,Target=nil,Alpha=0},frameMeta) end
function frameMeta:Lerp(desired,alpha)
    return setmetatable({Position=self.Position,Target=desired.Target,Alpha=alpha},frameMeta)
end
local CFrame={lookAt=function(position,target)
    return {Position=position,Target=target}
end}
local Enum={CameraType={Custom="Custom"}}
-- INSERT_CAMERA_LOCK

local function fixture()
    local own={Name="Own",Alive=true,Role="Sheriff"}
    local target={Name="Murderer",Alive=true,Role="Murderer"}
    local decoy={Name="Bystander",Alive=true,Role="Innocent"}
    local other={Name="Other",Alive=true,Role="Murderer"}
    local function character(x,y)
        local result={}
        local torso={Position=vec(x,y or 2,10),Parent=result,Transparency=0,CanQuery=true,
            IsA=function(_,kind) return kind=="BasePart" end}
        local root={Position=vec(x,y or 2,10),Parent=result,AssemblyLinearVelocity=vec(0,0,0)}
        function result:FindFirstChild(name)
            if name=="UpperTorso" then return torso end
            if name=="HumanoidRootPart" then return root end
        end
        return result,torso
    end
    local targetChar,targetTorso=character(7)
    local otherChar,otherTorso=character(12)
    local decoyChar=character(1)
    own.Character=character(0)
    target.Character=targetChar
    other.Character=otherChar
    decoy.Character=decoyChar
    local camera={CameraType="Custom",ViewportSize={X=800,Y=600},
        CFrame=frame(vec(0,3,0)),Seen={}}
    camera.Seen[targetTorso.Position]={X=420,Y=295,Z=12}
    camera.Seen[otherTorso.Position]={X=680,Y=300,Z=13}
    function camera:WorldToViewportPoint(position)
        local result=self.Seen[position]
        return result or {X=0,Y=0,Z=-1},result~=nil
    end
    local f={HasGun=true,Mode="Classic",InputMode="PC",Owner=true,
        Blocked=false,Clear=true,Visible=true,BlockGun=false,BlockLead=false,Connections={},Render=nil,
        Binds=0,Unbinds=0,Camera=camera,Target=target,Other=other,Decoy=decoy,
        TargetTorso=targetTorso,OtherTorso=otherTorso,Own=own}
    local State={Running=true,Config={GunCameraLockFOV=0,GunCameraLockSpeed=18,GunCameraLockPredictionMs=65}}
    State.IsPlayerExcluded=function(p) return p.Excluded==true end
    local context={State=State,Player=own,Players={GetPlayers=function()
        return {own,decoy,other,target}
    end},
        Camera=function() return f.Camera end,Mode=function() return f.Mode end,
        InputMode=function() return f.InputMode end,HasGun=function() return f.HasGun end,
        GunOrigin=function() return f.HasGun and vec(0,3,-1) or nil end,
        Alive=function(p) return p.Alive end,
        IsTarget=function(kind,p) return kind=="Gun" and p.Role=="Murderer" end,
        CanSee=function() return f.Visible end,
        ClearPath=function(origin,point)
            if not f.Clear then return false end
            if f.BlockGun and origin.Z==-1 then return false end
            if f.BlockLead and point.X~=f.TargetTorso.Position.X then return false end
            return true
        end,
        Blocked=function() return f.Blocked end,
        OwnerActive=function() return f.Owner end,
        FocusLost="FocusLost",Connect=function(signal,cb) f.Connections[signal]=cb end,
        BindRender=function(cb) f.Render=cb;f.Binds+=1 end,
        UnbindRender=function() f.Render=nil;f.Unbinds+=1 end}
    installGunCameraLock(context)
    f.State=State
    function f.Step(dt)
        if f.Render then f.Render(dt or 1/60) end
    end
    return f
end

do
    local f=fixture()
    local ok,status=f.State.ToggleGunCameraLock()
    check(ok and f.State.GunCameraLock.Active and f.Binds==1
        and status:find("camera only",1,true),
        "explicit toggle acquires a clear murderer without firing any gun")
    f.Step()
    check(f.State.GunCameraLock.Target==f.Target and f.Camera.CFrame.Target==f.TargetTorso.Position
        and f.State.GunCameraLock.Frames==1 and f.Camera.CFrame.Position.Z==0,
        "camera tracks the nearest eligible murderer's torso without moving its position")
    local alpha=f.Camera.CFrame.Alpha
    check(alpha>0 and alpha<1 and math.abs(alpha-(1-math.exp(-18/60)))<1e-7,
        "camera rotation uses framerate-independent exponential smoothing")
    f.State.Config.GunCameraLockSpeed=35
    f.Step()
    check(f.Camera.CFrame.Alpha>alpha,"tracking speed slider adjusts response without resetting lock")
    local snap=f.State.GetGunCameraLockSnapshot()
    check(snap.Active and snap.Frames==2 and snap.Speed==35 and snap.Target==nil,
        "diagnostics show camera activity without exposing target identities")
    check(snap.PredictionMs==65,"diagnostics report the prediction interval without target identities")
    ok,status=f.State.ToggleGunCameraLock()
    check(ok and not f.State.GunCameraLock.Active and f.Unbinds==1
        and status=="Camera lock off" and f.Render==nil,
        "pressing the toggle a second time releases the render binding")
    f.Step()
    check(f.State.GunCameraLock.Frames==2,"stopped lock does not keep changing the camera")
end

for _,case in ipairs({
    {"missing gun",function(f) f.HasGun=false end,"Equip your gun"},
    {"not in round",function(f) f.Own.Alive=false end,"active round"},
    {"different mode",function(f) f.Mode="Infection" end,"Classic"},
    {"mobile control",function(f) f.InputMode="Mobile" end,"keyboard"},
    {"superseded script",function(f) f.Owner=false end,"not active"},
    {"unfocused/menu/chat",function(f) f.Blocked=true end,"Close the menu"},
    {"missing camera",function(f) f.Camera=nil end,"camera"},
    {"scripted camera",function(f) f.Camera.CameraType="Scriptable" end,"camera"},
    {"hidden opponent",function(f) f.Visible=false end,"No clear"},
    {"excluded murderer",function(f) f.Target.Excluded=true; f.Other.Excluded=true end,"No clear"},
    {"no living opponents",function(f) f.Target.Alive=false; f.Other.Alive=false end,"No clear"},
    {"offscreen opponents",function(f) f.Camera.Seen={} end,"No clear"},
    {"outside lock FOV",function(f) f.State.Config.GunCameraLockFOV=10 end,"No clear"},
}) do
    local f=fixture()
    case[2](f)
    local ok,status=f.State.ToggleGunCameraLock()
    check(not ok and status:find(case[3],1,true)~=nil and f.Binds==0,
        "camera lock refuses "..case[1].." before binding")
end

do
    local f=fixture()
    f.State.Config.GunCameraLockFOV=30
    check(f.State.ToggleGunCameraLock() and f.State.GunCameraLock.Target==f.Target,
        "FOV permits the eligible murderer nearest screen center")
    f.Blocked=true
    f.Step()
    check(f.State.GunCameraLock.Active and f.State.GunCameraLock.Frames==0
        and f.State.GunCameraLock.Status:find("Paused",1,true),
        "camera lock pauses without turning while menus or chat are active")
    f.Blocked=false;f.Clear=false
    f.Step()
    check(f.State.GunCameraLock.Active and f.State.GunCameraLock.Frames==0,
        "cover pauses tracking rather than rotating through walls")
    f.Clear=true;f.Step()
    check(f.State.GunCameraLock.Frames==1,"lock resumes tracking the same target after cover clears")
    f.BlockGun=true;f.Step()
    check(f.State.GunCameraLock.Frames==1 and f.State.GunCameraLock.Status:find("blocked firing path",1,true),
        "gun muzzle cover also pauses tracking even with a clear camera view")
    f.BlockGun=false;f.Step()
    check(f.State.GunCameraLock.Frames==2,
        "tracking resumes after the blocked muzzle path clears")
    f.Connections.FocusLost()
    check(not f.State.GunCameraLock.Active and f.Unbinds==1,
        "losing window focus releases camera lock and does not auto-rearm")
end

for _,case in ipairs({
    {"weapon lost",function(f) f.HasGun=false end},
    {"local death",function(f) f.Own.Alive=false end},
    {"murderer eliminated",function(f) f.Target.Alive=false end},
    {"murderer role changed",function(f) f.Target.Role="Innocent" end},
    {"murderer replaced character",function(f) f.Target.Character={} end},
    {"murderer protected",function(f) f.Target.Excluded=true end},
    {"server mode changed",function(f) f.Mode="FreezeTag" end},
    {"script superseded",function(f) f.Owner=false end},
    {"unloaded",function(f) f.State.Running=false end},
}) do
    local f=fixture()
    check(f.State.ToggleGunCameraLock(),"initial lock is valid before "..case[1])
    case[2](f)
    f.Step()
    check(not f.State.GunCameraLock.Active and f.Unbinds==1 and f.Render==nil,
        "camera lock automatically unbinds after "..case[1])
end

do
    local f=fixture()
    check(f.State.ToggleGunCameraLock(),"camera lock activated for native camera fallback")
    f.Camera.CameraType="Scriptable"
    f.Step()
    check(f.State.GunCameraLock.Active and f.State.GunCameraLock.Frames==0,
        "scripted camera is never overwritten and lock waits for native camera")
    f.Camera.CameraType="Custom";f.Step()
    check(f.State.GunCameraLock.Frames==1,"native camera restoration resumes without forcing CameraType")
    f.State.StopGunCameraLock("Emergency stop")
    check(not f.State.GunCameraLock.Active and f.Unbinds==1,
        "emergency stop can release the camera without altering player controls")
end

do
    local f=fixture()
    local root=f.Target.Character:FindFirstChild("HumanoidRootPart")
    root.AssemblyLinearVelocity=vec(20,0,0)
    check(f.State.ToggleGunCameraLock(),"camera lock acquires a moving murderer")
    f.Step()
    check(math.abs(f.Camera.CFrame.Target.X-(f.TargetTorso.Position.X+1.3))<1e-6,
        "camera prediction leads the murderer by the configured 65 ms")
    f.BlockLead=true;f.Step()
    check(f.Camera.CFrame.Target==f.TargetTorso.Position,
        "when predicted aim passes through cover, camera falls back to the visible torso")
    f.BlockLead=false;f.State.Config.GunCameraLockPredictionMs=0;f.Step()
    check(f.Camera.CFrame.Target==f.TargetTorso.Position,
        "zero prediction disables leading without stopping the lock")
    f.State.Config.GunCameraLockPredictionMs=120
    root.AssemblyLinearVelocity=vec(250,0,0);f.Step()
    check(math.abs(f.Camera.CFrame.Target.X-(f.TargetTorso.Position.X+3))<1e-6,
        "prediction shift is capped to three studs under sudden target acceleration")
end

print(passed.." gun camera-lock assertions passed")
