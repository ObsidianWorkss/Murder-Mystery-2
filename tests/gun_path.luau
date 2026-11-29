-- Source-extracted checks for intervening players and streamed-out avatars.
local passed=0
local function check(ok,message) assert(ok,message);passed+=1;print("PASS: "..message) end
local meta={}
local function vec(x,y,z) return setmetatable({X=x,Y=y,Z=z},meta) end
meta.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
meta.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
meta.__mul=function(a,b)
    if type(a)=="number" then a,b=b,a end
    return vec(a.X*b,a.Y*b,a.Z*b)
end
meta.__index=function(a,k)
    if k=="Dot" then return function(self,b) return self.X*b.X+self.Y*b.Y+self.Z*b.Z end end
    if k=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
end
local Vector3={new=vec}
local State={LastGunPathBlock=nil}
local now=10
local clock=function() return now end
local seenWidth
local C={Intersects=function(_,_,_,size)
    seenWidth=size.X
    return size.X>=1.6
end}
local identity={
    PointToObjectSpace=function(_,point) return point end,
    VectorToObjectSpace=function(_,point) return point end,
}
-- INSERT_SWEPT_INTERSECT
-- INSERT_PATH_CLEAR
local target={}
local other={}
local function snapshot(groups)
    return {Time=10,Truncated=false,Groups=groups,Times={0,.02,.04,.06},Horizon=.06}
end
local origin,destination=vec(0,0,0),vec(10,0,0)
local missing={Character=other,Name="Unreplicated",Centre=vec(5,2,0),
    Radius=2.75,MaxSpeed=0,Untracked=true,Parts={}}
check(State.GunPathClear(snapshot({missing}),origin,destination,target)==false
    and State.LastGunPathBlock.Part=="Unreplicated body",
    "streamed-out bystander near the firing ray blocks automatic shot")
missing.Centre=vec(5,3,0);missing.MaxSpeed=12
now=10.04
check(State.GunPathClear(snapshot({missing}),origin,destination,target)==false,
    "recent movement of an unreplicated bystander expands the interception margin")
now=10;missing.MaxSpeed=0
missing.Centre=vec(5,5,0)
check(State.GunPathClear(snapshot({missing}),origin,destination,target)==true,
    "distant unreplicated bystander does not block a clear shot")
missing.Centre=vec(5,2,0)
check(State.GunPathClear(snapshot({missing}),origin,destination,other)==true,
    "selected target is not counted as an unrelated bystander")
local part={Name="Torso",IsDescendantOf=function(_,char) return char==other end}
local known={Character=other,Name="Bystander",Centre=vec(5,0,0),Radius=2,MaxSpeed=0,
    Parts={{Part=part,Frame=identity,Size=vec(1,1,1),Velocity=vec(0,0,0),Time=10}}}
check(State.GunPathClear(snapshot({known}),origin,destination,target)==false
    and seenWidth>=1.6 and State.LastGunPathBlock.Part=="Torso",
    "stationary bystander receives a small conservative collision margin")
local targetBody={Name="Torso",Parent=target,IsDescendantOf=function(_,char) return char==target end}
local targetEquipment={Name="KnifeHandle",Parent={Parent=target},
    IsDescendantOf=function(_,char) return char==target end}
local held={Character=target,Name="SelectedTarget",Centre=vec(5,0,0),Radius=2,MaxSpeed=0,
    Parts={{Part=targetBody,Frame=identity,Size=vec(1,1,1),Velocity=vec(0,0,0),Time=10}}}
check(State.GunPathClear(snapshot({held}),origin,destination,target)==true,
    "selected target's real body remains hittable")
table.insert(held.Parts,{Part=targetEquipment,Frame=identity,
    Size=vec(1,1,1),Velocity=vec(0,0,0),Time=10})
check(State.GunPathClear(snapshot({held}),origin,destination,target)==false
    and State.LastGunPathBlock.Part=="KnifeHandle" and State.LastGunPathBlock.Kind=="TargetEquipment",
    "selected target's equipped weapon blocks a shot through it")
held.Parts[2].Velocity=vec(16,0,0)
check(State.GunPathClear(snapshot({held}),origin,destination,target)==false
    and State.LastGunPathBlock.Kind=="TargetEquipment",
    "moving target equipment remains part of the swept-ray obstruction check")
now=10.3
check(State.GunPathClear(snapshot({known}),origin,destination,target)==false,
    "stale bystander snapshot blocks rather than firing blind")
now=10
local incomplete=snapshot({});incomplete.Truncated=true
check(State.GunPathClear(incomplete,origin,destination,target)==false,
    "truncated bystander observations fail closed")
print(passed.." gun path safety assertions passed")
