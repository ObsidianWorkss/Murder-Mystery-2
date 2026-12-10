-- Hybrid correction regression against the current production engine.
-- Pure Luau doubles: no Roblox remotes, players, or workspace edits.
local meta={}
local function vec(x,y,z)
    return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,Kind="Vector3"},meta)
end
meta.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
meta.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
meta.__mul=function(a,b)
    if type(a)=="number" then a,b=b,a end
    return vec(a.X*b,a.Y*b,a.Z*b)
end
meta.__div=function(a,n) return vec(a.X/n,a.Y/n,a.Z/n) end
meta.__index=function(a,key)
    if key=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
    if key=="Unit" then return a/a.Magnitude end
end
local Vector3={new=vec,zero=vec(0,0,0)}
local function typeof(v) return getmetatable(v)==meta and "Vector3" or type(v) end
local Enum={RaycastFilterType={Include="Include"}}
local RaycastParams={new=function() return {} end}
local State={Config={HybridGunRaycast=true,ConservativeGun=false},Stats={}}
local coverageBlocked=false
local ghost=false
State.IsGhostMurderer=function() return ghost end
State.IsAimPointOnScreen=function() return true end
State.ExcludedPlayerInShotPath=function() return false end
State.GunPathClear=function() return not coverageBlocked end
local function clearPath() return not coverageBlocked end
local function gunCoverCorridorClear() return not coverageBlocked end
local function gunTimingCoverage() return 1,5 end
local COMBAT_QUERY_LIMIT=14000
local bodyPartSet={UpperTorso=true,Torso=true,LowerTorso=true,Head=true,
    HumanoidRootPart=true}
local hitPartNames={Gun={"UpperTorso","Torso","LowerTorso","Head","RightUpperArm"}}
local function reliableGunPart(name)
    return name=="UpperTorso" or name=="Torso" or name=="LowerTorso"
        or name=="HumanoidRootPart" or name=="Head"
end
local character={Parent={}}
local torso={Name="UpperTorso",Parent=character,Position=vec(0,0,0),
    Size=vec(2.4,2.6,1.1),CanQuery=true,Transparency=0}
function torso:IsA(name) return name=="BasePart" end
torso.CFrame={PointToObjectSpace=function(_,point) return point-torso.Position end,
    VectorToWorldSpace=function(_,delta) return delta end}
local root={AssemblyLinearVelocity=vec(0,0,0)}
function root:IsA() return false end
function character:FindFirstChild(name)
    if name=="UpperTorso" then return torso end
    if name=="HumanoidRootPart" then return root end
end
local workspace={}
workspace.CurrentCamera={WorldToViewportPoint=function(_,point)
    return {X=point.X,Y=point.Y,Z=1},true
end}
State.TriggerbotInFOV=function(point,x,y,radius)
    local dx,dy=point.X-x,point.Y-y
    return dx*dx+dy*dy<=radius*radius
end
function workspace:Raycast(origin,direction,params)
    local part=params.FilterDescendantsInstances[1]
    if part~=torso or not torso.CanQuery then return nil end
    if math.abs(direction.Z)<.001 then return nil end
    local crossing=(torso.Position.Z-origin.Z)/direction.Z
    if crossing<0 or crossing>1 then return nil end
    local point=origin+direction*crossing
    local delta=point-torso.Position
    if math.abs(delta.X)<=torso.Size.X*.5 and math.abs(delta.Y)<=torso.Size.Y*.5 then
        return {Instance=torso,Position=point}
    end
end

-- INSERT_HYBRID_SAMPLE_RAY
-- INSERT_HYBRID_ENGINE

local passed=0
local function check(ok,desc)
    assert(ok,desc)
    passed+=1
    print("PASS: "..desc)
end
local function solution(body,point)
    return {Character=character,AimPart="UpperTorso",BodyPoint=body,
        Position=point or body,SampleOffset=Vector3.zero}
end
local muzzle=vec(0,0,-24)
local nominal=solution(vec(0,0,0))
check(not tryHybridGunRaycast(muzzle,nominal,nil,false)
    and State.Stats.HybridGunChecks==1 and State.Stats.HybridGunScans==nil,
    "stationary certified central body aim is retained without a full scan")
local offBody=solution(vec(0,3,0))
check(tryHybridGunRaycast(muzzle,offBody,nil,false)
    and offBody.Position.Magnitude<1 and offBody.HybridRaycast,
    "clear map path cannot bypass hybrid correction when nominal body ray misses")
check(State.LastHybridGunCorrection.OriginalBodyHit==false,
    "hybrid miss classification derives from a real body ray, not map clearance")
local beforeFront=State.Stats.HybridGunCorrections or 0
local shortOfBody=solution(vec(0,0,-.65))
check(tryHybridGunRaycast(muzzle,shortOfBody,nil,false)
    and shortOfBody.Position.Z>-.55
    and (State.Stats.HybridGunCorrections or 0)>beforeFront,
    "a nominal endpoint just before the box cannot exploit the body-ray tolerance")
root.AssemblyLinearVelocity=vec(27,0,0)
local edge=solution(vec(1.07,0,0))
check(tryHybridGunRaycast(muzzle,edge,nil,false) and edge.Position.Magnitude<.8,
    "fast runner edge aim is refined toward a safer interior body point")
local middle=solution(vec(0,0,0))
local retained=State.Stats.HybridGunRetained or 0
check(not tryHybridGunRaycast(muzzle,middle,nil,false)
    and middle.Position.Magnitude<.01 and (State.Stats.HybridGunRetained or 0)>retained,
    "fast runner with central body hit is not shifted to a worse off-center ray")
local nearFace=solution(vec(0,0,.43))
check(tryHybridGunRaycast(muzzle,nearFace,nil,false)
    and math.abs(nearFace.Position.Z)<.2,
    "running target with a shallow front-face aim is refined into body depth")
State.Config.GunTriggerMode="Center FOV"
State.Config.TriggerbotFOV=.15
State.GunSelectionInput={Anchor={X=1.07,Y=0}}
local fovEdge=solution(vec(1.07,0,0))
check(not tryHybridGunRaycast(muzzle,fovEdge,nil,true,true)
    and math.abs(fovEdge.Position.X-1.07)<.01,
    "refinement cannot move a Center FOV trigger shot outside captured reticle radius")
State.GunSelectionInput=nil
State.Config.GunTriggerMode=nil
State.Config.TriggerbotFOV=nil
root.AssemblyLinearVelocity=vec(0,0,0)
coverageBlocked=true
local blocked=solution(vec(0,0,0))
check(not tryHybridGunRaycast(muzzle,blocked,nil,false),
    "cover or crossfire cannot be overridden by geometry-only hybrid correction")
coverageBlocked=false
torso.CanQuery=false
check(not tryHybridGunRaycast(muzzle,solution(vec(0,0,0)),nil,false),
    "non-queryable body part never qualifies as a correction target")
torso.CanQuery=true
torso.Transparency=1
check(not tryHybridGunRaycast(muzzle,solution(vec(0,0,0)),nil,false),
    "fully transparent ordinary torso is not selected")
ghost=true
check(not tryHybridGunRaycast(muzzle,solution(vec(0,0,0)),nil,false)
    and State.Stats.HybridGunVerified>=2,
    "queryable ghost torso retains the existing special-case visibility rule")
ghost=false
torso.Transparency=0
-- The score must respect the actual size of EACH local axis. The previous
-- shortest-axis denominator gave a wide, shallow hitbox edge confidence 1.0.
torso.Size=vec(8,2,.6)
local nearWideFace=vec(3.7,0,0)
check(math.abs(hybridGunBodyMargin(torso,nearWideFace)-.075)<.0001,
    "wide shallow torso edge receives low confidence relative to its own X extent")
check(math.abs(hybridGunBodyMargin(torso,vec(0,0,0))-1)<.0001,
    "the center of a differently scaled torso has maximal local clearance")
root.AssemblyLinearVelocity=vec(25,0,0)
local wideEdge=solution(nearWideFace)
check(tryHybridGunRaycast(muzzle,wideEdge,nil,false)
    and math.abs(wideEdge.BodyPoint.X)<1
    and wideEdge.HybridRaycast,
    "fast motion on an unusually wide torso refines away from its long-axis edge")
root.AssemblyLinearVelocity=vec(0,0,0)
local angle=math.pi/4
local cosine,sine=math.cos(angle),math.sin(angle)
torso.CFrame={
    PointToObjectSpace=function(_,p)
        return vec(p.X*cosine+p.Z*sine,p.Y,-p.X*sine+p.Z*cosine)
    end,
    VectorToWorldSpace=function(_,v)
        return vec(v.X*cosine-v.Z*sine,v.Y,v.X*sine+v.Z*cosine)
    end,
}
local rotatedEdge=torso.CFrame:VectorToWorldSpace(nearWideFace)
check(math.abs(hybridGunBodyMargin(torso,rotatedEdge)-.075)<.0001,
    "rotated nonuniform hitbox uses its own local axes instead of world XYZ")
check(hybridGunBodyMargin(torso,torso.CFrame:VectorToWorldSpace(vec(4.3,0,0)))<0,
    "point outside a rotated resized hitbox cannot pass the margin gate")
torso.Size=vec(0,2,.6)
check(hybridGunBodyMargin(torso,vec(0,0,0))<0,
    "degenerate or zero-width hitbox fails closed")
print(("Hybrid gun correctness passed: %d"):format(passed))
