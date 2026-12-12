local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
local Vec={}
Vec.__index=function(self,key)
    if key=="Magnitude" then return math.sqrt(self.X*self.X+self.Y*self.Y+self.Z*self.Z) end
end
Vec.__mul=function(a,b)
    if type(a)=="number" then return setmetatable({X=b.X*a,Y=b.Y*a,Z=b.Z*a},Vec) end
    if type(b)=="number" then return setmetatable({X=a.X*b,Y=a.Y*b,Z=a.Z*b},Vec) end
    return setmetatable({X=a.X*b,Y=a.Y*b,Z=a.Z*b},Vec)
end
Vec.__add=function(a,b)
    return setmetatable({X=a.X+b.X,Y=a.Y+b.Y,Z=a.Z+b.Z},Vec)
end
Vec.__sub=function(a,b)
    return setmetatable({X=a.X-b.X,Y=a.Y-b.Y,Z=a.Z-b.Z},Vec)
end
local function vec(x,y,z) return setmetatable({X=x,Y=y,Z=z},Vec) end
local Vector3={new=vec}
local Vector2={new=function(x,y) return {X=x,Y=y} end}
local Enum={RaycastFilterType={Exclude="Exclude"}}
local RaycastParams={new=function() return {} end}
local function reliableGunPart(name)
    return name=="UpperTorso" or name=="Torso" or name=="LowerTorso"
        or name=="Head" or name=="HumanoidRootPart"
end
local function isTransparentGunMapHitbox(part)
    if not part or part.Transparency<1 then return false end
    if part.Parent and part.Parent:IsA("Model") then return false end
    return not part.CanCollide
        or part.Size and math.max(part.Size.X,part.Size.Y,part.Size.Z)>=6 or false
end
-- INSERT_CROSSHAIR
local function fixture()
    local own={Character={}}
    local enemy={Character={},Alive=true}
    local innocent={Character={},Alive=true}
    function enemy.Character:FindFirstChild(name) return self[name] end
    function innocent.Character:FindFirstChild(name) return self[name] end
    local f={Hits={},View={X=800,Y=600},Own=own,Enemy=enemy,Innocent=innocent,
        Origin=vec(0,2,0),Direction=vec(0,0,-1),Clear=true}
    local function body(name,char,opacity,collide)
        char.IsA=char.IsA or function(_,kind)
            return kind=="Model" and (char==enemy.Character or char==innocent.Character)
        end
        local p={Name=name,Parent=char,Transparency=opacity or 0,CanCollide=collide~=false,
            LocalTransparencyModifier=0,CanQuery=true,Position=vec(0,0,10),Size=vec(2,2,1)}
        function p:IsA(name) return name=="BasePart" end
        p.CFrame={PointToWorldSpace=function(_,offset)
            return vec(p.Position.X+offset.X,p.Position.Y+offset.Y,p.Position.Z+offset.Z)
        end}
        char[name]=p
        return p
    end
    f.Body=function(name,char,opacity,collide) return body(name,char,opacity,collide) end
    f.Scene={Raycast=function(_,_,_,params)
        for _,part in ipairs(f.Hits) do
            local ignored=false
            for _,entry in ipairs(params.FilterDescendantsInstances) do
                if part==entry or part.Parent==entry then ignored=true;break end
            end
            if not ignored then
                local pos=part.Position or vec(0,0,10)
                local dx,dy,dz=pos.X-f.Origin.X,pos.Y-f.Origin.Y,pos.Z-f.Origin.Z
                return {Instance=part,Distance=math.sqrt(dx*dx+dy*dy+dz*dz)}
            end
        end
        return nil
    end}
    f.Camera={ViewportSize=f.View,CFrame={Position=f.Origin},ViewportPointToRay=function(_,x,y)
        f.RequestedX,f.RequestedY=x,y
        return {Origin=f.Origin,Direction=f.Direction}
    end,WorldToViewportPoint=function(_,point)
        f.ProjectionReads=(f.ProjectionReads or 0)+1
        local x,y=400+point.X*10,300-point.Y*10
        return {X=x,Y=y,Z=point.Z},point.Z>0 and x>=0 and x<800 and y>=0 and y<600
    end}
    f.C={Camera=function() return f.Camera end,Player=own,State={
        Config={MaxRange=1000,GunTriggerMode="Crosshair ray",SheriffHitboxPadding=16},
        ServerBlockers={},IsPlayerExcluded=function(p) return p.Excluded==true end},
        Players={GetPlayerFromCharacter=function(_,char)
            if char==enemy.Character then return enemy end
            if char==innocent.Character then return innocent end
            return nil
        end,GetPlayers=function() return {own,enemy,innocent} end},
        World=f.Scene,Alive=function(p) return p.Alive end,
        IsTarget=function(kind,p) return kind=="Gun" and p==enemy end,
        GunOrigin=function() return f.Origin end,
        ClearPath=function() return f.Clear end}
    return f
end
do
    local f=fixture()
    f.Hits={f.Body("UpperTorso",f.Enemy.Character)}
    check(selectCrosshairGunTarget(f.C)==f.Enemy and f.RequestedX==400 and f.RequestedY==300,
        "crosshair mode raycasts from the actual viewport center")
    local wall=f.Body("Wall",{})
    f.Hits={wall,f.Body("UpperTorso",f.Enemy.Character)}
    check(selectCrosshairGunTarget(f.C)==nil,
        "opaque wall directly under crosshair cannot be fired through")
    f.Hits={f.Body("UpperTorso",f.Innocent.Character),f.Body("UpperTorso",f.Enemy.Character)}
    check(selectCrosshairGunTarget(f.C)==nil,
        "an innocent avatar between the crosshair and murderer blocks the shot")
    f.Hits={f.Body("HumanoidRootPart",f.Enemy.Character,1),
        f.Body("UpperTorso",f.Enemy.Character)}
    check(selectCrosshairGunTarget(f.C)==f.Enemy,
        "transparent murderer root is skipped to the visible, queryable body")
    f.Hits={f.Body("InvisibleWall",{},1,true),f.Body("UpperTorso",f.Enemy.Character)}
    check(selectCrosshairGunTarget(f.C)==nil,
        "solid invisible blocker cannot be skipped by crosshair raycasting")
    f.Hits={f.Body("NonSolidVisual",{},1,false),f.Body("UpperTorso",f.Enemy.Character)}
    check(selectCrosshairGunTarget(f.C)==f.Enemy,
        "noncollidable transparent decoration does not prevent a real body intersection")
    f.Hits={f.Body("HumanoidRootPart",f.Enemy.Character,1)}
    check(selectCrosshairGunTarget(f.C)==nil,
        "transparent-root-only or invisible core cannot count as a body hit")
    f.Hits={f.Body("AccessoryHandle",f.Enemy.Character)}
    check(selectCrosshairGunTarget(f.C)==nil,
        "accessory or held weapon cannot count as the direct body hit")
    f.Hits={f.Body("UpperTorso",f.Enemy.Character)}
    f.Enemy.Excluded=true
    check(selectCrosshairGunTarget(f.C)==nil,
        "excluded players cannot be targeted by crosshair ray")
    f.Enemy.Excluded=false;f.Enemy.Alive=false
    check(selectCrosshairGunTarget(f.C)==nil,
        "dead targets cannot be selected")
    f.Enemy.Alive=true
    f.Camera=nil
    check(selectCrosshairGunTarget(f.C)==nil,
        "no camera fails closed without firing")
end
do
    local f=fixture()
    local part=f.Body("UpperTorso",f.Enemy.Character)
    part.Position=vec(2.4,0,10)
    f.C.State.Config.GunTriggerMode="Expanded hitbox"
    local target,virtual=selectCrosshairGunTarget(f.C)
    check(target==f.Enemy and virtual==true,
        "virtual Sheriff hitbox accepts a small near miss around the projected torso")
    f.C.State.Config.GunTriggerMode="Crosshair ray"
    check(selectCrosshairGunTarget(f.C)==nil,
        "strict crosshair mode never inherits the expanded hitbox selection")
    f.C.State.Config.GunTriggerMode="Expanded hitbox"
    f.C.State.Config.SheriffHitboxPadding=0
    check(selectCrosshairGunTarget(f.C)==nil,
        "zero padding switches off virtual hitbox assistance")
    f.C.State.Config.SheriffHitboxPadding=16
    part.Position=vec(6,0,10)
    check(selectCrosshairGunTarget(f.C)==nil,
        "virtual hitbox does not acquire opponents far outside the on-screen margin")
    part.Position=vec(2.4,0,10)
    local wall=f.Body("Wall",{})
    wall.Position=vec(0,0,4)
    f.Hits={wall}
    check(selectCrosshairGunTarget(f.C)==nil,
        "virtual hitbox cannot bypass a wall directly under the crosshair")
    wall.Position=vec(0,0,30)
    local backdropTarget,backdropVirtual=selectCrosshairGunTarget(f.C)
    check(backdropTarget==f.Enemy and backdropVirtual,
        "a distant map surface behind an exposed torso does not suppress near-miss assistance")
    f.Hits={f.Body("UpperTorso",f.Innocent.Character)}
    check(selectCrosshairGunTarget(f.C)==nil,
        "virtual hitbox cannot shoot through an innocent under the crosshair")
    f.Hits={}
    f.Clear=false
    check(selectCrosshairGunTarget(f.C)==nil,
        "hidden torso fails closed when either camera or muzzle line is blocked")
    f.Clear=true
    part.Transparency=1
    check(selectCrosshairGunTarget(f.C)==nil,
        "transparent body never becomes a virtual hitbox")
    part.Transparency=0;part.LocalTransparencyModifier=1
    check(selectCrosshairGunTarget(f.C)==nil,
        "locally invisible body is not used for virtual targeting")
    part.LocalTransparencyModifier=0;part.CanQuery=false
    check(selectCrosshairGunTarget(f.C)==nil,
        "non-queryable body cannot be chosen through enlarged acquisition")
    part.CanQuery=true;f.Enemy.Excluded=true
    check(selectCrosshairGunTarget(f.C)==nil,
        "protected player is excluded from virtual acquisition")
    f.Enemy.Excluded=false;f.Enemy.Alive=false
    check(selectCrosshairGunTarget(f.C)==nil,
        "virtual acquisition rejects dead players")
    f.Enemy.Alive=true;part.Position=vec(2.4,0,-10)
    check(selectCrosshairGunTarget(f.C)==nil,
        "off-camera character parts are never virtual hitboxes")
    part.Position=vec(2.4,0,10);part.Size=vec(100,100,100)
    check(selectCrosshairGunTarget(f.C)==nil,
        "suspicious oversized character parts cannot create map-wide virtual hitboxes")
    part.Size=vec(2,2,1)
    part.Position=vec(28,0,40)
    f.ProjectionReads=0
    check(selectCrosshairGunTarget(f.C)==nil and f.ProjectionReads==1,
        "far-offscreen-margin opponents skip all expensive box corner projections")
    part.Position=vec(2.4,0,10)
    f.C.State.Config.SheriffHitboxPadding=math.huge
    check(selectCrosshairGunTarget(f.C)==nil,
        "nonfinite saved padding is rejected safely")
    f.C.State.Config.SheriffHitboxPadding=48
    f.C.GunOrigin=function() return nil end
    check(selectCrosshairGunTarget(f.C)==nil,
        "missing gun muzzle prevents virtual aim extension")
end
print(passed.." crosshair-ray assertions passed")
