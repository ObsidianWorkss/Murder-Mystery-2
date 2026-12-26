-- Real source-extracted end-of-release gate, isolated from any game remotes.
local vector={}
local function vec(x) return setmetatable({X=x},vector) end
vector.__sub=function(a,b) return vec(a.X-b.X) end
vector.__index=function(a,k) if k=="Magnitude" then return math.abs(a.X) end end
local contacts,strict,magic=0,true,false
local State={Config={KnifeAim=true},Stats={SkippedKnifeThrows=0},ThrowContact=function() contacts+=1 end,IsPlayerExcluded=function(p) return p.Excluded end,
    IsCombatTarget=function(_,p) return p.Role=="Innocent" end}
local character={}
local target={Character=character,Role="Innocent",Alive=true,Excluded=false}
local solution={Player=target,Character=character}
local handle={Position=vec(0)}
local originFrame={Position=vec(0)}
local selectedAt=vec(0)
local targetFrame={Position=vec(12)}
local muzzleDriftTolerance=.55
local record={ThrowToken=10}
local token=10
local usingAlternate=false
local stopped=false
local weaponReady=true
local sends=0
local lastCancel=nil
local remote={FireServer=function() sends+=1 end}
local function canRelease() return not stopped end
local function alive(player) return player.Alive end
local function ready() return weaponReady end
local function cancel(reason) lastCancel=reason end
local function attempt()
    -- INSERT_KNIFE_FINAL_DISPATCH
    return true
end
local passed=0
local function check(ok,description)
    assert(ok,description)
    passed+=1
    print("PASS: "..description)
end
check(attempt()==true and sends==1,
    "valid stationary source and eligible player dispatch one knife request")
stopped=true
check(attempt()==nil and sends==1 and lastCancel:find("automatic action",1,true),
    "action stopped after prediction cannot send a stale charged knife")
stopped=false
handle.Position=vec(1)
check(attempt()==nil and sends==1 and lastCancel:find("handle moved",1,true),
    "late moving knife handle cancels an old real-source trajectory")
usingAlternate=true
handle.Position=vec(1.3)
check(attempt()==nil and sends==1,
    "late displaced-origin handle drift does not send from a stale virtual source")
usingAlternate=false;handle.Position=vec(0)
target.Excluded=true
check(attempt()==nil and sends==1 and lastCancel:find("target status",1,true),
    "newly protected player cannot be targeted after final trajectory solve")
target.Excluded=false
target.Character={}
check(attempt()==nil and sends==1,
    "respawned player cannot inherit the old charge destination")
target.Character=character
target.Role="Murderer"
check(attempt()==nil and sends==1,
    "role conversion before dispatch cancels a stale target")
target.Role="Innocent"
record.ThrowToken=11
check(attempt()==nil and sends==1,
    "changed throw token invalidates a completed-but-not-yet-dispatched release")
record.ThrowToken=10
weaponReady=false
check(attempt()==nil and sends==1,
    "unequipped or disabled weapon cannot send a stale request")
weaponReady=true
canRelease=nil
check(attempt()==true and sends==2,
    "ordinary manual release with no automation guard keeps its valid path")
check(contacts==sends,"only a throw that really leaves reports a contact")
print(("Knife final dispatch guard passed: %d"):format(passed))
