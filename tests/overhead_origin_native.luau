-- Isolated Roblox client spatial-query test. No remotes or real targets.
local State={Config={UnlimitedCombatRange=false}}
local COMBAT_QUERY_LIMIT=14000
local function targetSideStudLimit(value)
    return math.clamp(math.floor(value+.5),3,1000)
end
local function targetSideEffectiveLimit(value)
    return State.Config.UnlimitedCombatRange and COMBAT_QUERY_LIMIT
        or targetSideStudLimit(value)
end
local owner=game:GetService("Players").LocalPlayer
local player=owner
local root=owner.Character and owner.Character:FindFirstChild("HumanoidRootPart")
assert(root,"Local character root is required")
local container=Instance.new("Folder")
container.Name="MM2OverheadNativeDummyOnly"
container.Parent=workspace
local rayParams=RaycastParams.new()
rayParams.FilterType=Enum.RaycastFilterType.Exclude
rayParams.FilterDescendantsInstances={owner.Character}
rayParams.IgnoreWater=true
rayParams.RespectCanCollide=true
local function clearPath(a,b)
    local delta=b-a
    if delta.Magnitude<.01 then return false end
    return workspace:Raycast(a,delta,rayParams)==nil
end

-- INSERT_OVERHEAD_CANDIDATES

local report={Cases={},Success=false}
local function check(ok,message)
    table.insert(report.Cases,{Case=message,Passed=ok==true})
    assert(ok,message)
end
local ok,why=xpcall(function()
    local location=root.Position+Vector3.new(350,1500,0)
    local muzzle=CFrame.new(location+Vector3.new(0,0,-30))
    local target=Instance.new("Model")
    target.Name="LocalTargetPlaceholder"
    target.Parent=container
    local original=targetSideGunFrames(muzzle,location,target,10,false,false)
    local open=targetSideGunFrames(muzzle,location,target,10,false,true)
    check(#original>=4,"native open-sky standard candidates")
    local availableOverhead=0
    for _,candidate in ipairs(open) do
        if candidate.Overhead then availableOverhead+=1 end
    end
    check(#open==#original+3 and availableOverhead==3,
        "native open-sky adaptive-height overhead positions are clear")
    local tallTorso=Instance.new("Part")
    tallTorso.Name="UpperTorso"
    tallTorso.Anchored=true
    tallTorso.CanCollide=false
    tallTorso.Position=location
    tallTorso.Size=Vector3.new(2,2,1)
    tallTorso.Parent=target
    local tallHead=Instance.new("Part")
    tallHead.Name="Head"
    tallHead.Anchored=true
    tallHead.CanCollide=false
    tallHead.Position=location+Vector3.new(0,4,0)
    tallHead.Size=Vector3.new(2,2,2)
    tallHead.Parent=target
    local grown=targetSideGunFrames(muzzle,location,target,10,false,true)
    -- The real shooter sees a solid wall in front of the torso but can see
    -- the taller head above it. A torso-only precheck rejects this valid
    -- body opening before the full-body solver can examine it.
    local partialWall=Instance.new("Part")
    partialWall.Name="TorsoOnlyCover"
    partialWall.Anchored=true
    partialWall.CanCollide=true
    partialWall.Size=Vector3.new(12,2.5,1.2)
    partialWall.Position=location+Vector3.new(0,0,-4)
    partialWall.Parent=container
    check(not clearPath(muzzle.Position,location,target),
        "native torso center is obstructed from the actual knife handle")
    check(clearPath(muzzle.Position,tallHead.Position,target),
        "native tall head is still visible above the same piece of cover")
    local headOrigins=targetSideGunFrames(muzzle,tallHead.Position,target,
        10,false,true,true,true,true)
    local headOriginOpen=false
    for _,candidate in ipairs(headOrigins) do
        if clearPath(candidate.Frame.Position,tallHead.Position,target) then
            headOriginOpen=true
        end
    end
    check(headOriginOpen,
        "native M body-point search finds a clear head route despite covered torso")
    partialWall:Destroy()
    local closeMuzzle=CFrame.new(location+Vector3.new(0,0,-4))
    local closeMagic=targetSideGunFrames(closeMuzzle,location,target,10,false,true,true,true)
    check(#closeMagic>0,"native close-target P/M origin search works within six studs")
    check(#targetSideGunFrames(closeMuzzle,location,target,10,false,true)==0,
        "native ordinary origin policy still refuses the optional close-target mode")
    local rearCandidates=targetSideGunFrames(muzzle,location,target,10,false,true,true,true,true)
    local hasRear=false
    for _,candidate in ipairs(rearCandidates) do
        if candidate.BehindTarget and candidate.Frame.Position.Z>location.Z then
            hasRear=true
        end
    end
    check(hasRear,"native M-only rear-side virtual origin exists behind the target")
    local coverWall=Instance.new("Part")
    coverWall.Name="FullyOccludingWall"
    coverWall.Anchored=true
    coverWall.CanCollide=true
    coverWall.Size=Vector3.new(12,12,2)
    coverWall.Position=location+Vector3.new(0,0,-15)
    coverWall.Parent=container
    check(not clearPath(muzzle.Position,location,target),
        "native world wall fully blocks the real knife handle to torso")
    local hiddenRear=targetSideGunFrames(muzzle,location,target,10,false,true,true,true,true)
    local rearBehindCover=false
    for _,candidate in ipairs(hiddenRear) do
        if candidate.BehindTarget and candidate.Frame.Position.Z>location.Z then
            rearBehindCover=true
        end
    end
    check(rearBehindCover,
        "native M rear-side path remains locally clear when shooter-to-target line is completely covered")
    coverWall:Destroy()
    for _,height in ipairs({240,-240}) do
        local raised=location+Vector3.new(0,height,0)
        local choices=targetSideGunFrames(muzzle,raised,target,10,false,true,true,true,true)
        local displacedRear=false
        for _,candidate in ipairs(choices) do
            if candidate.BehindTarget and math.abs(candidate.Frame.Position.Y-location.Y)>220 then
                displacedRear=true
            end
        end
        check(displacedRear,"native M search accepts a target 240 studs above or below the handle")
    end
    local grownHeights={}
    for _,candidate in ipairs(grown) do
        if candidate.Overhead then
            grownHeights[#grownHeights+1]=candidate.Frame.Position.Y-location.Y
        end
    end
    table.sort(grownHeights)
    check(#grownHeights==3 and math.abs(grownHeights[1]-5.7)<.15
        and math.abs(grownHeights[2]-7.2)<.15,
        "native scaled avatar shifts the overhead origin above its actual crown")
    local jumpPosition=location+Vector3.new(0,5,0)
    local jumping=targetSideGunFrames(muzzle,jumpPosition,target,10,false,true)
    local jumpHeight
    for _,candidate in ipairs(jumping) do
        if candidate.Overhead then
            local height=candidate.Frame.Position.Y-jumpPosition.Y
            jumpHeight=jumpHeight and math.min(jumpHeight,height) or height
        end
    end
    check(jumpHeight and math.abs(jumpHeight-grownHeights[1])<.15,
        "native predicted jump preserves relative height above the character")
    local roof=Instance.new("Part")
    roof.Name="LocalCeiling"
    roof.Anchored=true
    roof.CanCollide=true
    roof.Size=Vector3.new(20,1,20)
    roof.Position=location+Vector3.new(0,3,0)
    roof.Parent=container
    local underRoof=targetSideGunFrames(muzzle,location,target,10,false,true)
    local anyOverhead=false
    for _,candidate in ipairs(underRoof) do
        if candidate.Overhead then anyOverhead=true end
    end
    check(not anyOverhead,"native raycasts reject overhead sources through a roof")
    check(#underRoof>=4,"native roof does not suppress ordinary clear ground-level routes")
    roof:Destroy()
    local radiusParams=OverlapParams.new()
    radiusParams.FilterType=Enum.RaycastFilterType.Exclude
    radiusParams.FilterDescendantsInstances={owner.Character,target}
    radiusParams.RespectCanCollide=true
    radiusParams.MaxParts=4
    local cover=Instance.new("Part")
    cover.Name="OriginCover"
    cover.Anchored=true
    cover.CanCollide=true
    cover.Size=Vector3.new(2,2,2)
    cover.Position=location+Vector3.new(0,4,0)
    cover.Parent=container
    check(#workspace:GetPartBoundsInRadius(cover.Position,.3,radiusParams)>0,
        "native swept-projectile overlap would reject a source embedded in cover")
    local embedded=targetSideGunFrames(muzzle,location,target,10,false,true)
    local originEmbedded=false
    for _,candidate in ipairs(embedded) do
        if candidate.Overhead and (candidate.Frame.Position-cover.Position).Magnitude<1.1 then
            originEmbedded=true
        end
    end
    check(not originEmbedded,"native candidate generator rejects embedded overhead origin")
end,debug.traceback)
container:Destroy()
report.Success=ok
report.Error=ok and nil or tostring(why)
report.Cleaned=workspace:FindFirstChild("MM2OverheadNativeDummyOnly")==nil
getgenv().MM2OverheadOriginNative=report
print("[MM2 overhead native]",report.Success,#report.Cases,report.Cleaned)
