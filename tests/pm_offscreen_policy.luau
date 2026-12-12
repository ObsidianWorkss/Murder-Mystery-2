-- Exact production policy functions; no weapon remote requests or fake hits.
local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
local State={Config={TargetSideShot=false}}
local chooseTarget,clearPath
-- INSERT_P_OFFSCREEN_POLICY
check(State.PModeScreenOnly(true) and State.PModeNeedsGunAimAnchor(),
    "ordinary triggerbot retains viewport and cursor requirements")
check(not State.PModeScreenOnly(false) and State.PModeNeedsGunAimAnchor(),
    "ordinary manual gun shots still require a valid input anchor")
State.Config.TargetSideShot=true
check(not State.PModeScreenOnly(true) and not State.PModeNeedsGunAimAnchor(),
    "P trigger accepts offscreen opponents without requiring a viewport mouse pixel")
check(not State.PModeScreenOnly(false) and not State.PModeNeedsGunAimAnchor(),
    "P manual shots allow a target directly behind the camera")
check(State.PModePreferRealMuzzle(true,true,true),
    "P selects a verified unobstructed real muzzle for offscreen shots")
check(not State.PModePreferRealMuzzle(false,true,true),
    "normal visible P aim preserves its existing virtual-origin behavior")
check(not State.PModePreferRealMuzzle(true,false,true),
    "an unverified offscreen gun target cannot bypass timing evidence")
check(not State.PModePreferRealMuzzle(true,true,false),
    "P never prefers a real muzzle that intersects walls or protected players")
State.Config.TargetSideShot=false
check(not State.PModePreferRealMuzzle(true,true,true),
    "ordinary F7 cannot activate the P-only offscreen fallback")
local target={Name="Opponent"}
target.Character={FindFirstChild=function() return {AssemblyLinearVelocity=Vector3.zero} end}
local position=Vector3.new(24,0,0)
local real={Player=target,Character=target.Character,Position=position,
    BodyPoint=position,TimingCoverage=1,TimingPassed=5}
local solves=0
chooseTarget=function(kind,origin,item,preferred,strict,screenOnly)
    solves+=1
    check(kind=="Gun" and origin==Vector3.zero and preferred==target
        and strict and screenOnly==false,
        "offscreen real-muzzle solve is strict and keeps the same opponent")
    return real
end
local coverClear=true
clearPath=function() return coverClear end
State.GunTimingEvidenceValid=function() return true end
State.GunRequiredTimingPasses=function() return 5 end
State.GunPathClear=function() return true end
State.ExcludedPlayerInShotPath=function() return false end
local inCamera=false
local camera={WorldToViewportPoint=function() return Vector3.zero,inCamera end}
local record={Item={}}
local muzzle=CFrame.new(Vector3.zero)
local snapshot={}
State.Config.TargetSideShot=true
State.Config.ConservativeGun=true
check(preferOffscreenPGunMuzzle(camera,real,record,muzzle,snapshot,false,false)==real,
    "verified offscreen P shot switches to the server-plausible real muzzle")
coverClear=false
local beforeBlocked=solves
check(preferOffscreenPGunMuzzle(camera,real,record,muzzle,snapshot,false,false)==nil,
    "blocked real muzzle never displaces a usable virtual P origin")
check(solves==beforeBlocked,
    "wall-blocked offscreen P shots avoid a second expensive body prediction")
coverClear=true
State.GunTimingEvidenceValid=function() return false end
check(preferOffscreenPGunMuzzle(camera,real,record,muzzle,snapshot,false,false)==nil,
    "failed arrival-time validation cannot upgrade an automatic offscreen shot")
State.GunTimingEvidenceValid=function() return true end
local oldReal=real
real={Player={Name="Wrong"},Character=target.Character,Position=position,BodyPoint=position}
check(preferOffscreenPGunMuzzle(camera,oldReal,record,muzzle,snapshot,false,false)==nil,
    "offscreen preference never retargets a different player")
real=oldReal
inCamera=true
local before=solves
check(preferOffscreenPGunMuzzle(camera,real,record,muzzle,snapshot,false,false)==nil
    and solves==before,
    "on-screen P does not incur a redundant expensive muzzle scan")
inCamera=false
check(preferOffscreenPGunMuzzle(camera,real,record,muzzle,snapshot,false,true)==nil
    and solves==before,
    "ordinary on-screen trigger policy blocks the offscreen helper")
print(("%d P offscreen policy assertions passed"):format(passed))
