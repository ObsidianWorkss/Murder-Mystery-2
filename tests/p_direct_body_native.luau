-- Run production P direct-ray helper against isolated Roblox client-local parts.
-- Never accesses real player characters or fires a weapon remote.
local State={Config={UnlimitedCombatRange=true,MaxRange=1000}}
local COMBAT_QUERY_LIMIT=14000
local muzzleFrame={Position=Vector3.zero}
local function reliableGunPart(name)
    return name=="UpperTorso" or name=="Torso" or name=="LowerTorso"
        or name=="Head" or name=="HumanoidRootPart"
end
local function finite(v)
    return typeof(v)=="Vector3" and v.X==v.X and v.Y==v.Y and v.Z==v.Z
        and math.abs(v.X)<1e7 and math.abs(v.Y)<1e7 and math.abs(v.Z)<1e7
end
local function clearPath(origin,point,target)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={target}
    params.IgnoreWater=true
    return workspace:Raycast(origin,point-origin,params)==nil
end
State.IsGhostMurderer=function() return false end
State.GunPathClear=function() return true end
State.ExcludedPlayerInShotPath=function() return false end
-- INSERT_P_BODY_ELIGIBLE
-- INSERT_P_BODY_RAYCAST
-- INSERT_P_TIMING_EVIDENCE
-- INSERT_P_CURRENT_BODY_RAY

local report={Success=false,Cases={},Cleaned=false}
local folder=Instance.new("Folder")
folder.Name="MM2PDirectRayNativeDummyOnly"
folder.Parent=workspace
local function check(condition,message)
    report.Cases[#report.Cases+1]={Case=message,Passed=condition==true}
    assert(condition,message)
end
local ok,why=xpcall(function()
    local root=game:GetService("Players").LocalPlayer.Character
        and game:GetService("Players").LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    assert(root,"Local character root is required for safe dummy placement")
    local location=root.Position+Vector3.new(370,1700,0)
    local char=Instance.new("Model")
    char.Name="DummyBody"
    char.Parent=folder
    local torso=Instance.new("Part")
    torso.Name="UpperTorso"
    torso.Size=Vector3.new(2,2,1)
    torso.Anchored=true
    torso.CanCollide=true
    torso.CanQuery=true
    torso.CFrame=CFrame.new(location)
    torso.Parent=char
    local origin=location+Vector3.new(0,0,-8)
    muzzleFrame.Position=origin
    local found=currentBodyRay(char,origin,nil)
    check(found~=nil and found.Position==torso.Position,
        "production fallback ray intersects the real Roblox dummy torso")
    check(found.ValidationMode=="CurrentBodyRay" and found.TimingUnverified,
        "native ray marks network prediction unverified")
    check(State.GunTimingEvidenceValid(false,found,5)==false,
        "native conservative automatic request rejects unpredicted fallback")
    State.Config.UnlimitedCombatRange=false
    State.Config.MaxRange=4
    check(currentBodyRay(char,origin,nil)==nil,
        "native direct body fallback respects capped weapon range")
    State.Config.UnlimitedCombatRange=true
    local wall=Instance.new("Part")
    wall.Name="TestWall"
    wall.Size=Vector3.new(5,5,1)
    wall.Anchored=true
    wall.CanCollide=true
    wall.CFrame=CFrame.new(location+Vector3.new(0,0,-4))
    wall.Parent=folder
    check(currentBodyRay(char,origin,nil)==nil,
        "actual Roblox map wall blocks a direct-body shot")
    wall:Destroy()
    torso.CanCollide=false
    torso.CanQuery=false
    check(currentBodyRay(char,origin,nil)==nil,
        "nonqueryable body is rejected in native engine")
    torso.CanQuery=true
    torso.Transparency=1
    check(currentBodyRay(char,origin,nil)==nil,
        "invisible unconfirmed body cannot become a gun target")
end,debug.traceback)
folder:Destroy()
report.Success=ok
report.Error=ok and nil or tostring(why)
report.Cleaned=workspace:FindFirstChild("MM2PDirectRayNativeDummyOnly")==nil
getgenv().MM2PDirectBodyNative=report
print("[MM2 P direct-body native]",report.Success,#report.Cases,report.Cleaned)
