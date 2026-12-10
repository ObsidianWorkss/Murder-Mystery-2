-- Roblox-native, isolated Hybrid Gun geometry tests. No real players or remotes.
local owner=game:GetService("Players").LocalPlayer
local root=owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
assert(root,"Local root required for isolated geometry fixture")
local folder=Instance.new("Folder")
folder.Name="MM2HybridGunNativeDummyOnly"
folder.Parent=workspace

local State={Config={HybridGunRaycast=true,ConservativeGun=false},Stats={}}
State.IsGhostMurderer=function() return false end
State.GunPathClear=function() return true end
State.IsAimPointOnScreen=function() return true end
State.ExcludedPlayerInShotPath=function() return false end
local COMBAT_QUERY_LIMIT=14000
local bodyPartSet={UpperTorso=true,Torso=true,LowerTorso=true,
    HumanoidRootPart=true,Head=true}
local hitPartNames={Gun={"UpperTorso","Torso","LowerTorso","HumanoidRootPart","Head",
    "RightUpperArm","LeftUpperArm","Right Arm","Left Arm"}}
local function reliableGunPart(name)
    return name=="UpperTorso" or name=="Torso" or name=="LowerTorso"
        or name=="HumanoidRootPart" or name=="Head"
end
local coverAll=false
local function clearPath() return not coverAll end
local function gunCoverCorridorClear() return not coverAll end
local function gunTimingCoverage() return 1,5 end

-- INSERT_HYBRID_SAMPLE_RAY
-- INSERT_HYBRID_ENGINE

local report={Cases={},Success=false}
local function check(pass,message)
    report.Cases[#report.Cases+1]={Case=message,Passed=pass==true}
    assert(pass,message)
end

local ok,why=xpcall(function()
    local position=root.Position+Vector3.new(350,1500,200)
    local model=Instance.new("Model")
    model.Name="IsolatedHybridTarget"
    model.Parent=folder
    local torso=Instance.new("Part")
    torso.Name="UpperTorso"
    torso.Size=Vector3.new(2.4,2.6,1.1)
    torso.Anchored=true
    torso.CanCollide=false
    torso.CanQuery=true
    torso.Transparency=0
    torso.Position=position
    torso.Parent=model
    local origin=position+Vector3.new(0,0,-24)
    local function solve(bodyPoint,aimPoint)
        return {Character=model,AimPart="UpperTorso",BodyPoint=bodyPoint,
            Position=aimPoint,SampleOffset=Vector3.zero,TargetMode="Moving"}
    end
    local center=solve(position,position)
    local before=State.Stats.HybridGunScans or 0
    check(not tryHybridGunRaycast(origin,center,nil,false)
        and (State.Stats.HybridGunScans or 0)==before,
        "native clear stationary nominal body ray retains its verified aim")
    check((State.Stats.HybridGunVerified or 0)>=1,
        "native nominal fast path proves an actual queryable body intersection")
    local pointAbove=position+Vector3.new(0,3.2,0)
    local outside=solve(pointAbove,pointAbove)
    check(tryHybridGunRaycast(origin,outside,nil,false),
        "native hybrid repairs a clear map ray that misses current body geometry")
    check(outside.HybridRaycast==true and outside.AimPart=="UpperTorso"
        and (outside.Position-position).Magnitude<1.5,
        "native correction chooses an interior torso aim point")
    check(State.LastHybridGunCorrection.OriginalBodyHit==false,
        "native correction records the failed nominal body intersection")
    check((State.Stats.HybridGunCorrections or 0)==1,
        "hybrid records exactly one local correction for one invalid prediction")
    local checks=State.GetHybridGunSnapshot()
    check(checks.Checks>=2 and checks.LocalBodyIntersections>=1 and checks.Corrections==1,
        "snapshot differentiates verification, scans and actual corrections")
    local beforeFront=State.Stats.HybridGunCorrections or 0
    local frontFace=position+Vector3.new(0,0,-torso.Size.Z*.5-.10)
    local shortOfBody=solve(frontFace,frontFace)
    check(tryHybridGunRaycast(origin,shortOfBody,nil,false)
        and shortOfBody.Position.Z>position.Z-torso.Size.Z*.5
        and (State.Stats.HybridGunCorrections or 0)>beforeFront,
        "native body ray's short endpoint tolerance cannot count as a valid body sample")
    local movingRoot=Instance.new("Part")
    movingRoot.Name="HumanoidRootPart"
    movingRoot.Size=Vector3.new(2,2,1)
    movingRoot.Anchored=false
    movingRoot.CanCollide=false
    movingRoot.CanQuery=false
    movingRoot.Position=position+Vector3.new(0,-3,0)
    movingRoot.Parent=model
    movingRoot.AssemblyLinearVelocity=Vector3.new(32,0,0)
    check(movingRoot.AssemblyLinearVelocity.Magnitude>12,
        "native isolated running-target velocity is readable")
    local nearEdge=position+Vector3.new(1.06,0,0)
    local runner=solve(nearEdge,nearEdge)
    check(tryHybridGunRaycast(origin,runner,nil,false)
        and (runner.Position-position).Magnitude<.7,
        "native hybrid moves a running target's exposed edge aim deeper into torso")
    check(State.LastHybridGunCorrection.MovingTarget==true
        and State.LastHybridGunCorrection.OriginalBodyHit==true,
        "native moving refinement did not falsely report a nominal body miss")
    local nearFace=position+Vector3.new(0,0,.43)
    local depthShot=solve(nearFace,nearFace)
    check(tryHybridGunRaycast(origin,depthShot,nil,false)
        and math.abs(depthShot.Position.Z-position.Z)<.2,
        "native moving shot can improve actual torso depth instead of retaining face edge")
    local stable=solve(position,position)
    local beforeRetained=State.Stats.HybridGunRetained or 0
    check(not tryHybridGunRaycast(origin,stable,nil,false)
        and (stable.Position-position).Magnitude<.01
        and (State.Stats.HybridGunRetained or 0)>beforeRetained,
        "native running-target center shot is retained when no better point exists")
    movingRoot:Destroy()
    coverAll=true
    local obstructed=solve(position,position)
    check(not tryHybridGunRaycast(origin,obstructed,nil,false)
        and (obstructed.Position-position).Magnitude<.01,
        "full-map obstruction cannot produce a locally false clear hybrid correction")
    coverAll=false
    torso.CanQuery=false
    local noQuery=solve(position,position)
    check(not tryHybridGunRaycast(origin,noQuery,nil,false),
        "hybrid rejects a non-queryable torso instead of inventing body evidence")
    torso.CanQuery=true
end,debug.traceback)
folder:Destroy()
report.Success=ok
if not ok then report.Error=tostring(why) end
report.Cleaned=workspace:FindFirstChild("MM2HybridGunNativeDummyOnly")==nil
getgenv().MM2HybridGunNative=report
print("[MM2 hybrid native]",report.Success,#report.Cases,report.Cleaned)
