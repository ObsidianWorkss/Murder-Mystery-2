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
    return setmetatable({X=a.X*b,Y=a.Y*b,Z=a.Z*b},Vec)
end
local function vec(x,y,z) return setmetatable({X=x,Y=y,Z=z},Vec) end
local Enum={RaycastFilterType={Exclude="Exclude"}}
local RaycastParams={new=function() return {} end}
local function reliableGunPart(name)
    return name=="UpperTorso" or name=="Torso" or name=="LowerTorso"
        or name=="Head" or name=="HumanoidRootPart"
end
-- INSERT_CROSSHAIR
local function fixture()
    local own={Character={}}
    local enemy={Character={},Alive=true}
    local innocent={Character={},Alive=true}
    local f={Hits={},View={X=800,Y=600},Own=own,Enemy=enemy,Innocent=innocent,
        Origin=vec(0,2,0),Direction=vec(0,0,-1)}
    local function body(name,char,opacity,collide)
        local p={Name=name,Parent=char,Transparency=opacity or 0,CanCollide=collide~=false,
            LocalTransparencyModifier=0,CanQuery=true}
        function p:IsA(name) return name=="BasePart" end
        return p
    end
    f.Body=function(name,char,opacity,collide) return body(name,char,opacity,collide) end
    f.Scene={Raycast=function(_,_,_,params)
        for _,part in ipairs(f.Hits) do
            local ignored=false
            for _,entry in ipairs(params.FilterDescendantsInstances) do
                if part==entry or part.Parent==entry then ignored=true;break end
            end
            if not ignored then return {Instance=part} end
        end
        return nil
    end}
    f.Camera={ViewportSize=f.View,ViewportPointToRay=function(_,x,y)
        f.RequestedX,f.RequestedY=x,y
        return {Origin=f.Origin,Direction=f.Direction}
    end}
    f.C={Camera=function() return f.Camera end,Player=own,State={
        Config={MaxRange=1000},ServerBlockers={},IsPlayerExcluded=function(p) return p.Excluded==true end},
        Players={GetPlayerFromCharacter=function(_,char)
            if char==enemy.Character then return enemy end
            if char==innocent.Character then return innocent end
            return nil
        end},
        World=f.Scene,Alive=function(p) return p.Alive end,
        IsTarget=function(kind,p) return kind=="Gun" and p==enemy end}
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
print(passed.." crosshair-ray assertions passed")
