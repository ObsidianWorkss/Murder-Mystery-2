local passed = 0
local function check(value, message)
    assert(value, message)
    passed += 1
    print("PASS: " .. message)
end
local vectorMeta = {}
local function vec(x) return setmetatable({X=x,Y=0,Z=0,Kind="Vector3"},vectorMeta) end
vectorMeta.__sub = function(a,b) return vec(a.X-b.X) end
vectorMeta.__add = function(a,b) return vec(a.X+b.X) end
vectorMeta.__mul = function(a,b)
    if type(a)=="number" then return vec(a*b.X) end
    return vec(a.X*(type(b)=="number" and b or b.X))
end
vectorMeta.__div = function(a,b)
    return vec(a.X/(type(b)=="number" and b or b.X))
end
vectorMeta.__eq = function(a,b) return a.X==b.X end
vectorMeta.__index = function(v,k)
    if k=="Magnitude" then return math.abs(v.X) end
    if k=="Unit" then return v.X==0 and vec(0) or vec(v.X/math.abs(v.X)) end
    if k=="Dot" then return function(self,other) return self.X*other.X end end
end
local function frame(x) return {Position=vec(x),Kind="CFrame"} end
local function typeof(v) return type(v)=="table" and v.Kind or type(v) end
local now=10
local os={clock=function() return now end}

do
    local State={}
    -- INSERT_CEILING_JUMP
    local flat,collision=State.PredictCeilingLimitedJump(50,.1,196.2,nil)
    check(not collision and math.abs(flat-(5-.981))<.00001,
        "unobstructed rising jump follows gravity without any ceiling adjustment")
    local partial,early=State.PredictCeilingLimitedJump(50,.01,196.2,.85)
    check(not early and math.abs(partial-(.5-.00981))<.00001,
        "ceiling does not affect the trajectory before the head makes contact")
    local stopped,hit=State.PredictCeilingLimitedJump(50,.1,196.2,.85)
    check(hit and stopped<.85 and stopped<flat-2,
        "low ceiling cuts off vertical velocity and starts gravity-driven descent")
    local nearApex,roofHit=State.PredictCeilingLimitedJump(50,.2,196.2,1.5)
    check(roofHit and nearApex<1.5,
        "ceiling-limited jump falls away instead of hovering at the ceiling")
    local fall,upHit=State.PredictCeilingLimitedJump(-24,.1,196.2,.25)
    check(not upHit and math.abs(fall-(-2.4-.981))<.00001,
        "falling characters do not collide with an imaginary upward ceiling")
    local apex=50*50/(2*196.2)
    local open,blocked=State.PredictCeilingLimitedJump(50,.2,196.2,apex+2)
    check(not blocked and math.abs(open-(10-3.924))<.00001,
        "ceiling higher than physical jump apex never artificially limits ascent")
    local repeatJump,repeatHit=State.PredictCeilingLimitedJump(48,.08,196.2,.7)
    check(repeatHit and repeatJump<.7,
        "fresh repeated-jump vertical impulse is immediately limited by a nearby roof")
end

do
    local State={}
    -- INSERT_JUMP_TRANSITION
    local record={}
    check(State.RecordObservedJump(record,10) and record.JumpRepeats==1,
        "first observed ascent starts jump-cadence tracking")
    check(not State.RecordObservedJump(record,10.04) and record.JumpRepeats==1,
        "a single replicated jump cannot count as multiple jumps")
    check(State.RecordObservedJump(record,10.52) and record.JumpRepeats==2,
        "second valid ground-to-ascent transition confirms repeated jumps")
    check(State.RecordObservedJump(record,11.02) and record.JumpRepeats==3,
        "consecutive rapid jumps increase the observed repetition score")
    check(State.RecordObservedJump(record,13) and record.JumpRepeats==1,
        "long idle period clears the jump-spam classification")
    check(State.RecordObservedJump(record,1) and record.JumpRepeats==1,
        "clock reset cannot leave jump cadence stuck on stale timestamps")
    for i=1,10 do State.RecordObservedJump(record,1+i*.45) end
    check(record.JumpRepeats==6,"repeated-jump tracking remains bounded at six observations")
end

do
    local State={}
    -- INSERT_GUN_SCAN_CLASSIFIER
    local function scan(fields)
        local t={Eligible=1,OnScreen=1,Found=false,TimingRejected=0,TimingPassed=0,
            CrossfireBlocked=0,NominalHit=0,OutsideFOV=0,PredictedOffscreen=0,PredictedOutsideFOV=0,CoverBlocked=0,
            CameraBlocked=0,PredictedCover=0,NominalMiss=0,NoPrediction=0}
        for k,v in pairs(fields) do t[k]=v end
        return State.ClassifyGunScan(t)
    end
    check(scan({Eligible=0})=="NoEligible","gun scan identifies no known murderer")
    check(scan({OnScreen=0})=="NoScreenSamples","gun scan identifies no visible body points")
    check(scan({OnScreen=0,OutsideFOV=3})=="OutsideTriggerFOV",
        "gun scan distinguishes visible body samples outside the selected trigger radius")
    check(scan({PredictedOutsideFOV=2})=="OutsideTriggerFOV",
        "gun scan reports a predicted lead point exiting the trigger radius")
    check(scan({Found=true})=="TargetFound","gun scan identifies its validated aim solution")
    check(scan({TimingRejected=3})=="TimingUncertain","timing rejection is not reported as a wall")
    check(scan({CrossfireBlocked=2})=="PlayerInPath","crossing avatar is distinguished from target timing")
    check(scan({PredictedOffscreen=2})=="PredictedOffscreen","lead prediction leaving the screen is diagnosed")
    check(scan({CameraBlocked=1})=="CoverOrView","camera-side obstruction is diagnosed separately")
    check(scan({NominalMiss=2})=="NoBodyIntersection","a predicted miss is distinguished from no target")
    check(scan({NoPrediction=1})=="NoSafePrediction","unavailable motion prediction gets a specific cause")
end

do
    local workspace={}
    local State={}
    -- INSERT_HIT_CLASSIFIERS
    local character={Parent=workspace,IsA=function(_,name) return name=="Model" end,
        FindFirstChildOfClass=function(_,name) return name=="Humanoid" and {} or nil end}
    local tool={Parent=character,IsA=function(_,name) return name=="Tool" end}
    local function part(parent)
        return {Kind="Instance",Parent=parent,IsA=function(_,name) return name=="BasePart" end}
    end
    local torso,knifeHandle,mapPart=part(character),part(tool),part(workspace)
    check(isDirectBodyHit(torso,character),"direct torso hit counts as a body hit")
    check(not isDirectBodyHit(knifeHandle,character),"equipped knife handle is not a body hit")
    check(isCharacterEquipmentPart(knifeHandle),"equipped character weapon is not learned as map cover")
    check(not isCharacterEquipmentPart(mapPart),"map geometry may still be learned as cover")
    local otherCharacter={Parent=workspace,IsA=character.IsA,FindFirstChildOfClass=character.FindFirstChildOfClass}
    check(State.ClassifyGunServerHit(torso,character)=="TargetHit",
        "server ray contact with intended body is classified as target hit")
    check(State.ClassifyGunServerHit(knifeHandle,character)=="TargetEquipment",
        "server ray contact with target weapon is told apart from a body hit")
    check(State.ClassifyGunServerHit(part(otherCharacter),character)=="OtherAvatar",
        "server ray hitting a bystander is recorded separately from prediction misses")
    check(State.ClassifyGunServerHit(mapPart,character)=="CoverOrObject",
        "wall hit remains distinguishable from a moving-target miss")
    check(State.ClassifyGunServerHit(nil,character)=="NoReportedHit",
        "unreported ray contact stays separate from a confirmed obstruction")
end

do
    local State={Config={Ping=0.04}}
    -- INSERT_KNIFE_INTERCEPT
    -- INSERT_AIM_DELAY
    check(math.abs(State.AimNetworkDelay()-0.036)<1e-8,"36 ms one-way lead from 40 ms round-trip ping (0.9 x RTT)")
    check(math.abs(State.AimNetworkDelay(0.10)-0.09)<1e-8,"knife and gun use the same 0.9 x RTT estimate")
    check(State.AimNetworkDelay(0/0)==0,"non-finite ping never poisons target prediction")
    check(State.AimNetworkDelay(-1)==0,"negative ping is rejected")
    check(math.abs(State.AimNetworkDelay(1)-0.198)<1e-8,"implausible RTT stays within conservative bounds")
    local target={ReceiveAge=.08}
    local knifeDelay,knifeBasis=State.AimObservationDelay(target)
    check(math.abs(knifeDelay-.1)<1e-6 and knifeBasis=="ObservedAge",
        "knife intercept includes target replication age rather than using ping alone")
    local function moving(t) return vec(20+16*t) end
    local oldLead=solveIntercept(moving,vec(0),96,State.AimNetworkDelay(),8)
    local knifeLead=solveIntercept(moving,vec(0),96,knifeDelay,8)
    check(knifeLead and oldLead and math.abs(knifeLead-.37)<.0001 and knifeLead>oldLead+.07,
        "knife flight solution leads running targets further when their data is already old")
    local refinedPoint,refinedLead=refineKnifeIntercept(moving,vec(2),vec(0),96,knifeDelay,knifeLead,8)
    check(refinedPoint and refinedLead and math.abs(refinedLead-.395)<.0001
        and math.abs(refinedPoint.X-(22+16*refinedLead))<.0001,
        "offset knife aim refinement uses the same replication-aware delay as its initial intercept")
    local xyzMeta={}
    local function xyz(x,y,z) return setmetatable({X=x,Y=y,Z=z},xyzMeta) end
    xyzMeta.__add=function(a,b) return xyz(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
    xyzMeta.__sub=function(a,b) return xyz(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
    xyzMeta.__index=function(v,key)
        if key=="Magnitude" then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) end
    end
    local launch=xyz(0,3,0)
    local function jumping(t)
        return xyz(20+16*t,math.max(3,3+48*t-98.1*t*t),0)
    end
    local jumpLead=solveIntercept(jumping,launch,96,knifeDelay,8)
    check(jumpLead and jumpLead>knifeDelay and jumpLead<.9
        and math.abs((jumping(jumpLead)-launch).Magnitude-96*(jumpLead-knifeDelay))<.001,
        "knife interception solves a running target with a rising, falling and landing jump trajectory")
    local elevatedPoint,elevatedLead=refineKnifeIntercept(jumping,xyz(0,1,0),launch,96,knifeDelay,jumpLead,8)
    check(elevatedLead and elevatedPoint and math.abs((elevatedPoint-launch).Magnitude-96*(elevatedLead-knifeDelay))<.03,
        "3D jump interception preserves the offset target hit location")
    check(State.AimObservationDelay({ReceiveAge=.4})==nil,
        "knife aim refuses to extrapolate stale physics snapshots")
    knifeDelay,knifeBasis=State.AimObservationDelay({})
    check(math.abs(knifeDelay-.036)<1e-8 and knifeBasis=="PingOnly",
        "knife aim falls back to ping when no receive-age data is available")
    local moving={ReceiveAge=.1}
    local expected=.036+.1*.8
    local lead,source=State.GunPredictionLead(moving,{Stationary=false})
    check(math.abs(lead-expected)<1e-6 and source=="ObservedAge",
        "moving targets use observed physics age in addition to network transit delay")
    check(State.GunPredictionLead(moving,{Stationary=true})==0,
        "stable grounded targets retain zero lead regardless of packet age")
    check(State.GunPredictionLead({ReceiveAge=.3},{Stationary=false})==nil,
        "stale target replication cannot be extrapolated into blind automatic shots")
    local staleStationary,staleStationaryReason=State.GunPredictionLead({ReceiveAge=.3},{Stationary=true})
    check(staleStationary==nil and staleStationaryReason=="StaleTarget",
        "stale stationary replication never bypasses the age guard")
    lead=State.GunPredictionLead({ReceiveAge=.14},{Stationary=false})
    check(lead<=.2 and lead>.1,"late moving targets are predicted within the gun ray's tested horizon")
    check(State.GunPredictionLead({ReceiveAge=.14},{Stationary=false},.22)==.2,
        "high-ping gun lead matches the 200 ms arrival-ray prediction bound")
    lead,source=State.GunPredictionLead({},nil)
    check(math.abs(lead-.036)<1e-8 and source=="PingOnly",
        "missing receive-age data retains the original ping-only fallback")
    local opponent={ReceiveAge=.05}
    State.TargetPeerRTT={[opponent]=.2}
    check(State.RecordGunResponseLatency(.1,now)
        and math.abs(State.GunResponseEma-.1)<1e-8,
        "correlated gun shot response initializes its own measured server-reply round-trip estimate")
    check(State.RecordGunResponseLatency(.5,now+.1)
        and math.abs(State.GunResponseEma-.11)<1e-8,
        "one delayed server feedback sample cannot immediately poison the latency estimate")
    check(not State.RecordGunResponseLatency(-1,now)
        and not State.RecordGunResponseLatency(0/0,now),
        "negative and nonfinite shot-response durations cannot affect prediction")
    local extra,info=State.GunLatencyAdjustments(opponent,.04,now+.1)
    check(extra>.018 and extra<.03 and info.TargetAge==.05
        and info.PeerRTT==.2 and info.ServerReplyRTT==State.GunResponseEma,
        "own ping, observed server reply and valid remote RTT contribute only nonduplicated residual delay")
    State.GunResponseAt=now
    lead=State.GunPredictionLead(opponent,{Stationary=false,Distance=25},.04)
    check(lead>.09 and lead<.11 and State.LastGunLatency.TargetAge==.05,
        "gun lead reacts to measured per-target age and server latency without exceeding its bound")
    check(State.GunPredictionLead(opponent,{Stationary=true},.04)==0,
        "stationary target still receives zero lead despite extra network signals")
    local latency=State.GetGunLatencyDiagnostics()
    check(latency.OwnPingMs==40 and latency.OtherPlayerPingAvailable
        and math.abs(latency.OtherPlayerPingMs-200)<1e-6 and latency.ServerShotResponseMs>100,
        "diagnostics report known peer ping separately from measured shot-response delay")
    State.GunResponseAt=now-13
    State.TargetPeerRTT[opponent]=-1
    extra,info=State.GunLatencyAdjustments(opponent,.04,now)
    check(info.ServerReplyRTT==nil and info.PeerRTT==nil and extra<.001,
        "expired server feedback and -1 remote ping fall back to target receive age")
    opponent.ReceiveAge=.13
    extra,info=State.GunLatencyAdjustments(opponent,.04,now+.05)
    check(info.TargetJitter>0 and info.JitterExtra>0 and extra<=.012,
        "per-opponent receive-age fluctuation contributes a small bounded jitter correction")
    State.TargetPeerRTT[opponent]=.6
    State.GunResponseAt=now+.05
    lead=State.GunPredictionLead(opponent,{Stationary=false,Distance=50},.22)
    check(lead<=.2 and lead>.12,
        "even simultaneous high local ping, opponent lag and server delay cannot exceed the 200 ms ray horizon")
    State.GunResponseEma=nil;State.GunResponseAt=nil;State.TargetPeerRTT=nil
    check(not State.RecordLocalPing(-1) and not State.RecordLocalPing(0/0)
        and State.Config.Ping==.04,
        "invalid ping samples cannot poison gun prediction")
    check(State.RecordLocalPing(.22) and State.Config.Ping<.08
        and State.LastRawPing==.22,
        "a single 220 ms ping spike does not saturate the 200 ms gun lead")
    local first=State.Config.Ping
    for _=1,6 do State.RecordLocalPing(.22) end
    check(State.Config.Ping>first+.08 and State.Config.Ping<=.22,
        "a real persistent high-ping connection is tracked instead of ignored")
    State.RecordLocalPing(.04)
    check(State.Config.Ping<.22 and State.LastRawPing==.04,
        "lower ping after network recovery reduces predicted delay")
    State.Config.Ping=.04;State.LastRawPing=nil
    local function rigFrame(x)
        local result=frame(x)
        function result:PointToObjectSpace(point) return vec(point.X-self.Position.X) end
        function result:PointToWorldSpace(point) return vec(point.X+self.Position.X) end
        return result
    end
    check(State.GunMuzzleFollowsRig(rigFrame(0),rigFrame(.5),vec(0),vec(.5),vec(25),.025),
        "legitimate moving shooter's muzzle can follow its rig during the second scan")
    check(State.GunMuzzleFollowsRig(rigFrame(0),rigFrame(2.5),vec(0),vec(2.5),vec(25),.12),
        "fast-moving shooter can travel more than 1.5 studs during an expensive scan")
    check(not State.GunMuzzleFollowsRig(rigFrame(0),rigFrame(6),vec(0),vec(6),vec(25),.12),
        "velocity-aware movement bound still rejects large position warps")
    local turning=frame(0)
    function turning:PointToWorldSpace(point) return vec(-point.X) end
    check(State.GunMuzzleFollowsRig(rigFrame(0),turning,vec(1),vec(-1),vec(0),.016),
        "180-degree spin is accepted when the muzzle follows the real rig rotation")
    check(not State.GunMuzzleFollowsRig(rigFrame(0),rigFrame(5),vec(0),vec(5),vec(25),.025),
        "large teleport-like muzzle movement cannot be passed as ordinary walking")
    check(not State.GunMuzzleFollowsRig(rigFrame(0),rigFrame(.5),vec(0),vec(1.5),vec(25),.025),
        "unexpected attachment displacement is rejected despite plausible root motion")
    check(not State.GunMuzzleFollowsRig(rigFrame(0),rigFrame(.5),vec(0),vec(.5),vec(0),.025),
        "unexplained movement cannot be justified by a stationary character")
end

do
    local projected,visible={X=30,Y=40,Z=1},true
    local camera={CFrame={Position=vec(0)},ViewportSize={X=800,Y=600},WorldToViewportPoint=function() return projected,visible end}
    local workspace={CurrentCamera=camera}
    local State={}
    local cameraBlocked=false
    local function clearPath() return not cameraBlocked end
    -- INSERT_SCREEN
    check(State.IsAimPointOnScreen(vec(1)),"visible forward point is accepted")
    check(State.IsAimPointOnScreen(vec(1),{}),"camera line of sight accepts a visible clear body point")
    cameraBlocked=true
    check(not State.IsAimPointOnScreen(vec(1),{}),"a body point hidden from the camera is rejected")
    cameraBlocked=false
    visible=false; check(not State.IsAimPointOnScreen(vec(1)),"offscreen projection is rejected")
    visible=true; projected.Z=-1; check(not State.IsAimPointOnScreen(vec(1)),"behind-camera point is rejected")
    projected.Z=1; projected.X=800; check(not State.IsAimPointOnScreen(vec(1)),"right viewport edge is outside")
    projected.X=30; projected.Y=600; check(not State.IsAimPointOnScreen(vec(1)),"bottom viewport edge is outside")
    projected.Y=40; projected.X=-1; check(not State.IsAimPointOnScreen(vec(1)),"negative viewport coordinates are rejected")
    check(not State.IsAimPointOnScreen(vec(0/0)),"nonfinite aim point is rejected")
    check(not State.IsAimPointOnScreen(vec(math.huge)),"infinite aim point is rejected")
    workspace.CurrentCamera=nil; check(not State.IsAimPointOnScreen(vec(1)),"missing camera fails closed")
end

do
    local State={Config={MaxRange=1000,TriggerbotFOV=0}}
    local player={}
    local hitPartNames={Gun={"Torso"},Knife={"Torso"}}
    local hitOffsets={vec(0),vec(1)}
    local Vector3={zero=vec(0)}
    local part={CFrame={Position=vec(10),VectorToWorldSpace=function(_,v) return v end},
        Size=vec(1),Transparency=0,CanQuery=true,IsA=function() return true end}
    local root={CFrame=part.CFrame,Size=vec(1),Transparency=1,CanQuery=true,IsA=function() return true end}
    local char={FindFirstChild=function(_,name)
        if name=="Torso" then return part end
        if name=="HumanoidRootPart" then return root end
    end}
    part.Parent,part.Name=char,"Torso"
    root.Parent,root.Name=char,"HumanoidRootPart"
    local camera={ViewportSize={X=800,Y=600},WorldToViewportPoint=function(_,v) return {X=v.X,Y=0,Z=1},v.X==10 end}
    -- INSERT_RELIABLE_GUN_HELPER
    State.IsGhostMurderer=function() return false end
    local reticle={X=400,Y=300}
    State.GunSelectionAnchor=function() return reticle end
    -- INSERT_VISIBLE
    local _,normal=visibleBodySamples(char,"Gun",vec(0),camera,nil,{Core=false},true)
    local _,screen=visibleBodySamples(char,"Gun",vec(0),camera,nil,{Core=false},true,true)
    check(#normal.Torso.Samples==2,"manual sampling keeps its existing offscreen option")
    check(#screen.Torso.Samples==1 and screen.Torso.Samples[1].Visible,
        "screen-only policy filters samples before target prediction even with all-direction selection")
    local centreX,centreY,radius=State.TriggerbotScreenPolicy(camera)
    check(centreX==400 and centreY==300 and radius==0,
        "automatic gun target scoring uses the camera center instead of the mouse pointer")
    State.Config.TriggerbotFOV=50
    local _,outside,rejected=visibleBodySamples(char,"Gun",vec(0),camera,nil,{Core=false},true,true)
    check(#outside.Torso.Samples==0 and rejected>0,
        "tight gun trigger FOV refuses visible body samples far outside the selected cone")
    State.Config.GunTriggerMode="Full screen"
    local _,_,fullRadius=State.TriggerbotScreenPolicy(camera)
    check(fullRadius==0,
        "full-screen mode ignores a saved center FOV without overwriting it")
    State.Config.GunTriggerMode="Crosshair ray"
    local _,_,rayRadius=State.TriggerbotScreenPolicy(camera)
    check(rayRadius==0,
        "a direct crosshair ray does not incorrectly apply the center-FOV radius to its predicted target")
    State.Config.GunTriggerMode="Center FOV"
    local _,_,restoredRadius=State.TriggerbotScreenPolicy(camera)
    check(restoredRadius==50,
        "switching back to Center FOV restores the previously selected radius")
    check(State.TriggerbotInFOV({X=430,Y=340},centreX,centreY,50)
        and not State.TriggerbotInFOV({X=451,Y=300},centreX,centreY,50),
        "FOV circle includes its boundary and rejects the nearest outside pixel")
    State.Config.TriggerbotFOV=0
    check(State.TriggerbotInFOV({X=0,Y=0},centreX,centreY,0),
        "zero FOV retains automatic full-screen acquisition")
    State.Config.TriggerbotFOV=math.huge
    local _,_,safeRadius=State.TriggerbotScreenPolicy(camera)
    check(safeRadius==0,"nonfinite saved trigger radius falls back safely to full screen")
    State.Config.TriggerbotFOV=99999
    local _,_,clampedRadius=State.TriggerbotScreenPolicy(camera)
    check(clampedRadius==600,"oversized trigger radii remain within the supported pixel range")
    State.Config.TriggerbotFOV=-10
    local _,_,minimumRadius=State.TriggerbotScreenPolicy(camera)
    check(minimumRadius==0,"negative trigger radii cannot exclude visible opponents")
    State.Config.TriggerbotFOV=0
    local _,missing=visibleBodySamples(char,"Gun",vec(0),nil,nil,{Core=false},true,true)
    check(#missing.Torso.Samples==0,"screen-only selection cannot acquire without a camera")
    local _,realBody=visibleBodySamples(char,"Gun",vec(0),camera,nil,{Core=true},true)
    check(realBody.HumanoidRootPart==nil and realBody.Torso~=nil,
        "gun aim cannot treat the native fully transparent root as a shootable body target")
    table.insert(hitPartNames.Gun,"RightUpperArm")
    local _,centralOnly=visibleBodySamples(char,"Gun",vec(0),camera,nil,{Core=false},true)
    check(centralOnly.Torso~=nil and centralOnly.RightUpperArm==nil,
        "gun aim does not spend scans or assisted shots on narrow moving arm targets")
    part.Transparency=1
    local _,invisible=visibleBodySamples(char,"Gun",vec(0),camera,nil,{Core=true},true)
    check(invisible.Torso==nil and invisible.HumanoidRootPart==nil,
        "fully transparent avatar parts cannot supply false-positive gun hitbox samples")
end

do
    local State={Config={ConservativeGun=true}}
    local Vector3={zero=vec(0)}
    local blockedX=nil
    local blockedMany={}
    local rays=0
    local function sampleRayHitsBody(origin)
        rays+=1
        return origin.X~=blockedX and not blockedMany[origin.X]
    end
    -- INSERT_TIMING
    local shifts=State.GunTimingShifts(function(t) return vec(t*100) end,.04,vec(0))
    check(#shifts==5 and math.abs(shifts[1].X-2.4)<.00001 and math.abs(shifts[3].X-4)<.00001
        and math.abs(shifts[5].X-5.6)<.00001,
        "conservative mode tests a centered bounded arrival window instead of an implausible double-latency sample")
    local coverage,passes=gunTimingCoverage(vec(0),vec(10),shifts,{})
    check(coverage==1 and passes==5,"conservative mode accepts all five intersecting timing samples")
    blockedX=-shifts[5].X
    coverage,passes=gunTimingCoverage(vec(0),vec(10),shifts,{})
    check(coverage==0 and passes==4,"one failed timing hypothesis rejects conservative aim point")
    blockedX=-shifts[1].X; rays=0
    coverage,passes=gunTimingCoverage(vec(0),vec(10),shifts,{},3)
    check(coverage>0 and passes==4 and rays==5,
        "automatic timing still accepts a body hit when the earliest arrival ray misses")
    check(gunTimingCoverage(vec(0),vec(10),shifts,{},5)==0,
        "manual conservative gun still refuses one failed arrival ray")
    blockedX=nil
    blockedMany[-shifts[1].X],blockedMany[-shifts[2].X]=true,true
    rays=0
    coverage,passes=gunTimingCoverage(vec(0),vec(10),shifts,{},3)
    check(coverage==0 and passes==3 and rays==5,
        "automatic gun rejects two early misses when the central arrival window is incomplete")
    blockedMany={}
    blockedMany[-shifts[1].X],blockedMany[-shifts[5].X]=true,true
    rays=0
    coverage,passes=gunTimingCoverage(vec(0),vec(10),shifts,{},3)
    check(coverage>0 and passes==3 and rays==5,
        "automatic gun accepts central three intersecting rays despite two extreme misses")
    blockedMany={[-shifts[1].X]=true,[-shifts[2].X]=true}
    blockedMany[-shifts[3].X]=true
    rays=0
    coverage,passes=gunTimingCoverage(vec(0),vec(10),shifts,{},3)
    check(coverage==0 and rays==3,
        "impossible automatic timing solutions stop without scanning remaining rays")
    blockedMany={}
    blockedX=-shifts[5].X
    State.Config.ConservativeGun=false
    coverage,passes=gunTimingCoverage(vec(0),vec(10),shifts,{})
    check(coverage>0 and coverage<1 and passes==4,"standard mode retains partial coverage ranking")
    check(#State.GunTimingShifts(function(t) return vec(t) end,.04,vec(0))==3,
        "standard mode retains the original three timing samples")
    local normal=State.GunTimingShifts(function(t) return vec(t*100) end,.04,vec(0))
    check(math.abs(normal[2].X-4)<.00001 and normal[1].X<normal[2].X and normal[3].X>normal[2].X,
        "standard aim samples around estimated arrival, not the outdated current target position")
    State.Config.ConservativeGun=true; blockedX=nil
    shifts=State.GunTimingShifts(function() return vec(0) end,0,vec(0))
    rays=0
    check(gunTimingCoverage(vec(0),vec(10),shifts,{})==1,"stationary targets remain eligible")
    check(rays==1,"five identical timing samples reuse one ray test")
    rays=0; blockedX=0
    check(gunTimingCoverage(vec(0),vec(10),shifts,{})==0 and rays==1,
        "conservative mode stops after its first failed hypothesis")
    local latest=0
    State.GunTimingShifts(function(t) latest=math.max(latest,t); return vec(t) end,.15,vec(0))
    check(latest<=.2,"high-ping timing hypotheses remain bounded")
    local high=State.GunTimingShifts(function(t) return vec(t*100) end,.2,vec(0))
    check(#high==5 and math.abs(high[5].X-20)<.000001 and high[1].X<high[2].X
        and high[2].X<high[3].X and high[3].X<high[4].X and high[4].X<high[5].X,
        "high-ping conservative shots test five distinct arrival times instead of duplicate capped rays")
    local low=State.GunTimingShifts(function(t) return vec(t*100) end,0,vec(0))
    check(low[1].X==0 and low[1].X<low[2].X and low[2].X<low[3].X,
        "near-zero lead times slide forward without duplicating the first arrival ray")
    check(gunPartAimPriority("Gun","UpperTorso",{}) > gunPartAimPriority("Gun","LeftLowerArm",{})
        and gunPartAimPriority("Gun","Torso",{}) > gunPartAimPriority("Gun","LeftUpperLeg",{}),
        "assisted gun shots favor exposed center mass over small limb targets")
    check(gunPartAimPriority("Gun","HumanoidRootPart",{Core=true})
        > gunPartAimPriority("Gun","UpperTorso",{Core=true})
        and gunPartAimPriority("Gun","Head",{}) > gunPartAimPriority("Gun","RightFoot",{}),
        "validated core and head are preferred to limbs in their eligible cases")
    check(gunPartAimPriority("Knife","UpperTorso",{})>gunPartAimPriority("Knife","Head",{})
        and gunPartAimPriority("Knife","Head",{})>gunPartAimPriority("Knife","RightFoot",{})
        and gunPartAimPriority("Knife","RightLowerLeg",{})==0,
        "knife target selection prioritizes torso and head instead of feet and floor-level limbs")
    local original={"UpperTorso","Head","LeftUpperArm","LowerTorso","RightLowerLeg"}
    local movingRoot={AssemblyLinearVelocity={Y=48}}
    check(State.GunAutoPartNames(original,movingRoot,true)[1]=="UpperTorso"
        and #State.GunAutoPartNames(original,movingRoot,true)==3
        and State.GunAutoPartNames(original,movingRoot,true)[3]=="Head",
        "automatic jumping shots prefer broad torso but retain a ray-validated head peek")
    movingRoot.AssemblyLinearVelocity={Y=0}
    check(State.GunAutoPartNames(original,movingRoot,true)==original,
        "grounded automatic targets retain all candidate body parts")
    movingRoot.AssemblyLinearVelocity={Y=-35}
    check(State.GunAutoPartNames(original,movingRoot,false)==original,
        "manual aim keeps its existing partial-body targeting during jumps")
end

do
    local State={Performance={MotionSweeps=0},Motion={}}
    local Players={GetPlayers=function() return {} end}
    -- INSERT_MOTION
    sampleMotion(10)
    for i=1,5 do sampleMotion(10+i*.003) end
    check(State.Performance.MotionSweeps==1,"motion sampling skips redundant high-FPS roster walks")
    sampleMotion(10.021)
    check(State.Performance.MotionSweeps==2,"motion sampling resumes at the recording interval")
    sampleMotion(10.022,true)
    check(State.Performance.MotionSweeps==3,"attack-time sampling bypasses the throttle")
    sampleMotion(1)
    check(State.Performance.MotionSweeps==4,"clock rollback cannot freeze motion sampling")
    State.WeaponHandlers={}
    sampleMotion(2)
    local idleSweeps=State.Performance.MotionSweeps
    for i=1,9 do sampleMotion(2+i*.01) end
    check(State.Performance.MotionSweeps==idleSweeps,
        "no managed weapons limits idle motion roster sweeps to a tenth of a second")
    sampleMotion(2.101)
    check(State.Performance.MotionSweeps==idleSweeps+1,
        "idle motion history still receives periodic refreshes")
    State.WeaponHandlers[{}]={Active=true}
    sampleMotion(2.124)
    check(State.Performance.MotionSweeps==idleSweeps+2,
        "equipping a managed weapon immediately restores active 20 ms motion sampling")
    sampleMotion(2.125,true)
    check(State.Performance.MotionSweeps==idleSweeps+3,
        "attack-time forced motion sampling never waits for the idle budget")
    State.WeaponHandlers={}
    State.GunCameraLock={Active=true}
    sampleMotion(2.148)
    check(State.Performance.MotionSweeps==idleSweeps+4,
        "active camera lock retains 20 ms motion updates even when no weapon is managed")
    check((State.Performance.IdleMotionScansAvoided or 0)>=9,
        "idle motion scan skip counter records saved full-roster walks")
end

do
    local State={Config={ConservativeGun=true,KnifeAllDirections=true,KnifeAim=true},
        Performance={PreviewCacheHits=0},Stats={AimCalls=0,Redirects=0,KnifeRedirects=0},ExclusionsRevision=0}
    local player={Character={}}
    local targetPlayer={Character={},Role="Murderer",Name="Target"}
    local function alive(p) return not p.Dead end
    local function roleFor(p) return p.Role end
    State.IsCombatTarget=function(kind,p) return kind=="Gun" and roleFor(p)=="Murderer" or kind=="Knife" and roleFor(p)~="Murderer" end
    State.CanUseCombatWeapon=function(kind) return kind=="Knife" and roleFor(player)=="Murderer" end
    State.IsPlayerExcluded=function(p) return p.Excluded end
    State.RememberAimTarget=function() end
    local selected,scans=nil,0
    local seenScreenPolicy
    local function chooseTarget(_,_,_,_,_,onScreenOnly) scans+=1; seenScreenPolicy=onScreenOnly; return selected end
    local item={}
    local function snapshot() return {Player=targetPlayer,Character=targetPlayer.Character,Position=vec(10)} end
    selected=snapshot()
    -- INSERT_PREVIEW
    State.GetCachedAimPreview("Gun",item,vec(0))
    now+=.2; State.GetCachedAimPreview("Gun",item,vec(0))
    now+=.2; State.GetCachedAimPreview("Gun",item,vec(0))
    check(scans==1 and State.Performance.PreviewCacheHits==2,"gun HUD reuses preview across status ticks")
    now+=.2; State.GetCachedAimPreview("Gun",item,vec(0))
    check(scans==2,"expired preview performs a fresh scan")
    targetPlayer.Character={}; selected=snapshot(); State.GetCachedAimPreview("Gun",item,vec(0))
    check(scans==3,"target respawn invalidates preview")
    State.ExclusionsRevision+=1; State.GetCachedAimPreview("Gun",item,vec(0))
    check(scans==4,"exclusion changes invalidate preview")
    State.Config.ConservativeGun=false; State.GetCachedAimPreview("Gun",item,vec(0))
    check(scans==5,"timing policy changes invalidate preview")
    player.Character={}; State.GetCachedAimPreview("Gun",item,vec(0))
    check(scans==6,"own respawn invalidates preview")
    targetPlayer.Dead=true; selected=nil; State.GetCachedAimPreview("Gun",item,vec(0))
    check(scans==7,"dead target invalidates preview")
    State.GetCachedAimPreview("Gun",item,vec(0))
    check(scans==7,"no-target previews also avoid repeated expensive scans")
    targetPlayer.Dead=false; selected=snapshot()
    local CFrame={new=function(p) return {Position=p} end}
    local forced=false
    local function sampleMotion(_,force) forced=force end
    local function shotOrigin() return vec(0) end
    -- INSERT_AIMPOINT
    local _,name=aimPoint({Kind="Gun",Item=item})
    check(scans==8 and name=="Target" and forced,"attack bypasses stale empty HUD cache and forces fresh motion")
    State.Config.PerformancePreset="Low effects"; State.PreviewCache=nil
    State.GetCachedAimPreview("Gun",item,vec(0)); local before=scans
    now+=.6; State.GetCachedAimPreview("Gun",item,vec(0))
    check(scans==before,"low effects reuses visual previews beyond the normal half-second lifetime")
    aimPoint({Kind="Gun",Item=item})
    check(scans==before+1,"actual aim remains fresh under the low-effects preset")
    aimPoint({Kind="Gun",Item=item},nil,false,vec(0),true)
    check(seenScreenPolicy==true,"aim point forwards screen-only selection policy")
    State.PreviewCache=nil;selected=nil
    State.GetCachedAimPreview("Gun",item,vec(0))
    local mode="Classic"
    State.GameContext={Mode=function() return mode end}
    mode="Infection"; local beforeMode=scans
    State.GetCachedAimPreview("Gun",item,vec(0))
    check(scans==beforeMode+1,"mode change invalidates a cached empty target immediately")
    -- Triggerbot and aura have their own fresh attack-time acquisition. Their
    -- passive HUD preview previously added a full raycast scan every 0.5 s,
    -- including expensive P/M mode geometry when an opponent was moving.
    State.Config.PerformancePreset="Balanced"
    State.Config.Triggerbot=true
    State.PreviewCache={Until=now+100,Poison=true}
    local baseline=scans
    for _=1,20 do now+=.2; State.GetCachedAimPreview("Gun",item,vec(0)) end
    check(scans==baseline and State.PreviewCache==nil
        and State.Performance.PreviewScansAvoided>=20,
        "gun trigger suppresses redundant passive HUD ray scans while firing logic remains independent")
    State.Config.Triggerbot=false
    State.GetCachedAimPreview("Gun",item,vec(0))
    check(scans==baseline+1,"disabling gun trigger immediately restores ordinary HUD acquisition")
    State.PreviewCache=nil
    State.Config.KnifeTriggerbot=true
    baseline=scans
    for _=1,20 do now+=.2; State.GetCachedAimPreview("Knife",item,vec(0)) end
    check(scans==baseline and State.PreviewCache==nil,
        "knife trigger suppresses duplicate passive knife full-body scans")
    State.Config.KnifeTriggerbot=false
    State.GetCachedAimPreview("Knife",item,vec(0))
    check(scans==baseline+1,"knife HUD preview resumes when its trigger is disabled")
    State.Config.Aim=true
    State.KillAura={Enabled=true}
    State.PreviewCache=nil
    baseline=scans
    for _=1,20 do now+=.2; State.GetCachedAimPreview("Knife",item,vec(0)) end
    check(scans==baseline,"active aura avoids duplicate HUD knife predictions")
    State.KillAura.Enabled=false
    State.GetCachedAimPreview("Knife",item,vec(0))
    check(scans==baseline+1,"aura stop restores the standalone HUD preview immediately")
    now=10
end

do
    local State={Config={StabAssist=true,KnifeAim=true,RequireClearKnifeTarget=true},
        Stats={StabRequests=0,SkippedKnifeThrows=0,KnifeRequests=0},IsPlayerExcluded=function(p) return p.Excluded end}
    local function character(x)
        local char={}
        local part={Position=vec(x),Size={X=2,Y=2,Z=1},Name="UpperTorso",
            CanQuery=true,Transparency=0,IsA=function(_,k) return k=="BasePart" end,
            CFrame={PointToObjectSpace=function(_,p) return vec(p.X-x) end}}
        part.Parent=char
        function char:FindFirstChild(name)
            if name=="HumanoidRootPart" or name=="UpperTorso" then return part end
        end
        return char
    end
    local player={Character=character(0),Role="Murderer"}
    local near={Name="Near",Character=character(3)}
    local far={Name="Far",Character=character(6)}
    local Players={GetPlayers=function() return {player,far,near} end}
    local function alive(p) return not p.Dead end
    local function roleFor(p) return p.Role end
    State.IsCombatTarget=function(kind,p) return kind=="Gun" and roleFor(p)=="Murderer" or kind=="Knife" and roleFor(p)~="Murderer" end
    State.CanUseCombatWeapon=function(kind) return kind=="Knife" and roleFor(player)=="Murderer" end
    local blocked={}
    local function clearPath(_,_,char) return not blocked[char] end
    local weaponReady=true
    local function ready() return weaponReady end
    local failRemote,failAnimation=false,false
    local sends=0
    local lastOrigin
    local remote={IsA=function(_,k) return k=="RemoteEvent" end,
        FireServer=function(_,origin)
            if failRemote then error("mock send failure") end
            sends+=1; lastOrigin=origin
        end}
    local handle={CFrame=frame(0),Position=vec(0),IsA=function(_,k) return k=="BasePart" end,
        FindFirstChild=function() return nil end}
    local events={FindFirstChild=function() return remote end}
    local item={FindFirstChild=function(_,name) return name=="Events" and events or name=="Handle" and handle end,
        GetAttribute=function() return 1 end}
    local function stopTracks() end
    local function playTrack(_,animation)
        if failAnimation==true
            or failAnimation=="AfterThrow" and animation=="ThrowKnife" then
            error("mock animation failure")
        end
    end
    local function record()
        return {Item=item,Kind="Knife",LastStab=-math.huge,LastThrow=-math.huge,ThrowToken=0,StabbingUntil=0}
    end
    -- INSERT_STAB
    check(State.SelectStabAssistTarget()==near,"clicked stab chooses nearest eligible opponent")
    near.Excluded=true
    check(State.SelectStabAssistTarget()==far,"clicked stab skips excluded opponents")
    near.Excluded=false; blocked[near.Character]=true
    check(State.SelectStabAssistTarget()==far,"clicked stab skips blocked opponents")
    blocked[near.Character]=nil; near.Dead=true
    check(State.SelectStabAssistTarget()==far,"clicked stab skips dead opponents")
    near.Dead=false; near.Character=character(7); far.Character=character(8)
    check(State.SelectStabAssistTarget()==nil,"clicked stab does not exceed 6.5 studs")
    State.Config.HitboxExtend,State.Config.HitboxRange=true,30; near.Character=character(25)
    check(State.StabReach()==30 and State.SelectStabAssistTarget()==far,"the hitbox extension makes a click reach further")
    far.Character=character(31)
    check(State.SelectStabAssistTarget()==near,"up to the chosen reach"); blocked[near.Character]=true
    check(State.SelectStabAssistTarget()==nil,"and never through a wall")
    blocked[near.Character]=nil; State.Config.HitboxExtend=false
    check(State.SelectStabAssistTarget()==nil,"switching it off restores the normal reach")
    near.Character=character(3); far.Character=character(6)
    player.Role="Sheriff"
    check(State.SelectStabAssistTarget()==nil,"clicked stab assist requires murderer role")
    player.Role="Murderer"; State.Config.StabAssist=false
    check(State.SelectStabAssistTarget()==nil,"clicked stab assist toggle works")
    State.IsAimPointOnScreen=function(point) return point.X==6 end
    check(State.SelectStabAssistTarget(true,true)==far,"automatic stab selects a visible target without requiring the click-assist toggle")
    far.Role="Murderer"
    check(State.SelectStabAssistTarget(true,true)==nil,"automatic stab skips other murderers instead of blocking eligible selection")
    far.Role=nil
    State.IsAimPointOnScreen=function() return false end
    check(State.SelectStabAssistTarget(true,true)==nil,"automatic stab never selects an offscreen body part")
    State.Config.StabAssist=true
    local r=record()
    failRemote=true
    check(not stabKnife(r,near) and r.LastStab==-math.huge and State.Stats.StabRequests==0,
        "failed stab request does not consume cooldown")
    failRemote=false; failAnimation=true
    check(stabKnife(r,near) and r.StabTarget==near,"animation failure does not prevent accepted stab")
    check(not stabKnife(r,far) and r.StabTarget==near and sends==1,
        "cooldown click preserves active stab target and sends no duplicate")
    failAnimation=false
    r=record(); r.LastThrow=now-1.99
    check(not stabKnife(r,near) and sends==1 and r.LastStab==-math.huge,
        "released knife cooldown prevents premature stab without consuming stab cooldown")
    r.LastThrow=now-2
    check(stabKnife(r,near) and sends==2,"stab becomes available at native throw cooldown boundary")
    r=record(); r.LastThrow=now; r.Charging=true
    check(stabKnife(r,near) and not r.Charging and r.LastThrow==-math.huge,
        "click can still cancel an unsent charge and stab")

    local jobs={}
    local task={spawn=function(f) table.insert(jobs,f) end,wait=function() end}
    local acquired,releaseTarget,releaseLost=near,near,false
    local seenStrict,seenOrigin,seenOnScreen,throwMove,throwAimCalls
    local function chooseTarget()
        return acquired and {Player=acquired,Character=acquired.Character}
    end
    local weapon={GetMouseTargetCFrame=function() return frame(30) end}
    local function aimPoint(_,preferred,strict,origin,onScreenOnly)
        seenStrict,seenOrigin,seenOnScreen=strict,origin,onScreenOnly
        throwAimCalls=(throwAimCalls or 0)+1
        if throwMove then
            local shift=type(throwMove)=="table" and table.remove(throwMove,1) or throwMove
            if shift then
                handle.CFrame=frame(shift)
                handle.Position=vec(shift)
            end
            if type(throwMove)~="table" or #throwMove==0 then throwMove=nil end
        end
        if not State.Config.KnifeAim then return frame(30) end
        if releaseLost then return nil end
        local target=strict and preferred or releaseTarget
        if not target then return nil end
        local torso=target.Character:FindFirstChild("UpperTorso")
        local bodyPoint=torso.Position
        return frame(bodyPoint.X),target.Name,{Player=target,Character=target.Character,
            AimPart="UpperTorso",BodyPoint=bodyPoint,Position=bodyPoint}
    end
    local excludedPath=false
    State.ExcludedPlayerInShotPath=function() return excludedPath end
    local contacts=0
    local function reportStabContact(_,_,source)
        assert(source=="ClickedStabAssist"); contacts+=1
    end
    local floorHit
    local workspace={Raycast=function(_,_,_,params)
        if floorHit=="error" then error("map is streaming") end
        if params and params.FilterType=="Include" then
            local hitPart=params.FilterDescendantsInstances
                and params.FilterDescendantsInstances[1]
            return hitPart and {Instance=hitPart} or nil
        end
        return floorHit
    end}
    local RaycastParams={new=function() return {} end}
    local Enum={RaycastFilterType={Exclude="Exclude",Include="Include"}}
    local xyzMeta={}
    local function xyz(x,y,z) return setmetatable({X=x,Y=y,Z=z,Kind="Vector3"},xyzMeta) end
    xyzMeta.__sub=function(a,b) return xyz(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
    xyzMeta.__add=function(a,b) return xyz(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
    xyzMeta.__index=function(a,k)
        if k=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
    end
    local Vector3={new=xyz}
    local CFrame={new=function(point) return {Position=point,Kind="CFrame"} end}
    local function reliableGunPart(name)
        return name=="UpperTorso" or name=="Torso" or name=="LowerTorso"
            or name=="Head" or name=="HumanoidRootPart"
    end
    -- INSERT_M_MODE_POLICY
    -- Planned lines and contacts have their own tests; here nobody has an open spot beside them.
    State.PlanVirtualShot=function() return nil end
    State.SeenTarget=function() return nil end
    State.TrickTarget=function() return nil end
    State.ThrowContact=function() return false end
    -- INSERT_THROW
    local ground=Vector3.new(30,0,0)
    local origin=Vector3.new(0,4,0)
    local corrected,raised=State.KnifeCursorFloorCorrection(origin,ground,0,1)
    check(raised and corrected.Y==3 and corrected.X==30,
        "manual cursor fallback lifts a nearby level-floor hit toward torso height")
    local ledge,ledgeRaised=State.KnifeCursorFloorCorrection(Vector3.new(0,20,0),ground,0,1)
    check(not ledgeRaised and ledge==ground,
        "downward throws from a high ledge stay aligned with the native cursor")
    local slope,slopeRaised=State.KnifeCursorFloorCorrection(origin,ground,0,.2)
    check(not slopeRaised and slope==ground,"steep ground aim is not forced upward")
    local airborne,airborneRaised=State.KnifeCursorFloorCorrection(origin,ground,4,1)
    check(not airborneRaised and airborne==ground,"a non-grounded cursor aim is not changed")
    local function release()
        local f=table.remove(jobs,1)
        assert(f,"missing charge job"); f()
    end
    sends=0; acquired=nil; releaseTarget=nil; releaseLost=true
    r=record()
    check(startThrow(r) and #jobs==1 and r.Charging,
        "manual right-click can charge a knife even without a clear assisted target")
    check(r.ThrowTargetUserId==nil,"manual throw never pins a player during its charge")
    release()
    check(sends==1 and State.LastRequest.ManualFallback and State.LastRequest.Target==nil,
        "manual throw without an assisted target releases toward the player's cursor")
    local beforeFloorSends=sends
    handle.CFrame=CFrame.new(origin);handle.Position=origin;floorHit={Position=ground,Normal=Vector3.new(0,1,0)}
    r=record();startThrow(r);release()
    check(sends==beforeFloorSends+1 and State.LastRequest.FloorCorrected and State.LastRequest.Position.Y==3,
        ("manual throw lifts floor fallback [sends=%s changed=%s y=%s feedback=%s]"):format(sends,tostring(State.LastRequest.FloorCorrected),tostring(State.LastRequest.Position.Y),tostring(State.KnifeFeedback and State.KnifeFeedback.Message)))
    floorHit="error"
    r=record();startThrow(r);release()
    check(sends==beforeFloorSends+2 and State.LastRequest.ManualFallback
        and not State.LastRequest.FloorCorrected,
        "map streaming errors during optional floor check do not cancel a manual throw")
    floorHit=nil;handle.CFrame=frame(0);handle.Position=vec(0)
    sends=beforeFloorSends
    r=record(); startThrow(r); excludedPath=true; release(); excludedPath=false
    check(sends==1 and not r.Charging and r.LastThrow==-math.huge,
        "manual cursor fallback still refuses shots crossing an excluded player")
    r=record(); releaseLost=false; releaseTarget=nil
    startThrow(r); releaseTarget=far; release()
    check(sends==2 and not State.LastRequest.ManualFallback and State.LastRequest.Target==far.Name
        and seenStrict==false and seenOnScreen==true,
        ("manual charge selects release target (sends=%s fallback=%s target=%s screen=%s feedback=%s)")
        :format(sends,tostring(State.LastRequest.ManualFallback),
            tostring(State.LastRequest.Target),tostring(seenOnScreen),
            tostring(State.KnifeFeedback and State.KnifeFeedback.Message)))
    r=record(); throwMove={1,2}; throwAimCalls=0; releaseTarget=near
    startThrow(r); release()
    check(sends==3 and throwAimCalls==3 and not State.LastRequest.ManualFallback
        and State.LastRequest.Target==near.Name and lastOrigin.Position.X==2 and seenOnScreen==true,
        "manual throw re-aims from repeated moving origins and keeps a clear torso target")
    r=record(); throwMove={1,2,3}; throwAimCalls=0
    startThrow(r);release()
    check(sends==4 and throwAimCalls==3 and State.LastRequest.ManualFallback
        and lastOrigin.Position.X==3,
        "continuous movement still falls back to native cursor after bounded re-aims")
    handle.CFrame=frame(0); handle.Position=vec(0)
    sends=0
    r=record()
    check(not startThrow(r,near,true) and #jobs==0 and r.LastThrow==-math.huge,
        "automated target-locked throws still require a clear target before charging")
    acquired=near; releaseTarget=near; releaseLost=true; r=record()
    startThrow(r); release()
    check(sends==1 and State.LastRequest.ManualFallback and not r.Charging,
        "manual charge uses native cursor when a previously selectable target disappears")
    releaseLost=false; releaseTarget=far; r=record()
    startThrow(r); release()
    check(sends==2 and not seenStrict and State.LastRequest.Target==far.Name and seenOrigin==lastOrigin.Position,
        "manual release is not forced to the target present when the charge started")
    sends=0; r=record(); releaseTarget=far
    startThrow(r,near,true); release()
    check(sends==1 and seenStrict and State.LastRequest.Target==near.Name and seenOrigin==lastOrigin.Position,
        "strict automated throw remains locked to its originally selected target")
    r=record(); throwMove=1; throwAimCalls=0; startThrow(r,near,true); release()
    check(sends==2 and throwAimCalls==2 and lastOrigin.Position.X==1 and seenOrigin==lastOrigin.Position,
        "moving thrower reaims once from the real release origin before sending")
    sends=1; handle.CFrame=frame(0); handle.Position=vec(0)
    r=record(); throwMove={1,2}; throwAimCalls=0; startThrow(r,near,true); release()
    check(sends==2 and throwAimCalls==3 and State.LastRequest.Target==near.Name
        and lastOrigin.Position.X==2,
        "target-locked throw reacquires aim after a second legitimate shooter movement")
    handle.CFrame=frame(0); handle.Position=vec(0)
    r=record(); throwMove={1,2,3,4}; throwAimCalls=0; startThrow(r,near,true); release()
    check(sends==2 and throwAimCalls==4 and not r.Charging and r.LastThrow==-math.huge,
        "continuously moving knife handle still cancels rather than using a stale intercept")
    sends=1
    handle.CFrame=frame(0); handle.Position=vec(0)
    r=record(); startThrow(r,near,true); near.Character=character(3); release()
    check(sends==1 and not r.Charging,"target respawn cancels charged throw")
    r=record(); startThrow(r,near,true); near.Dead=true; release(); near.Dead=false
    check(sends==1,"target death cancels charged throw")
    r=record(); startThrow(r,near,true); near.Excluded=true; release(); near.Excluded=false
    check(sends==1,"target exclusion cancels charged throw")
    r=record(); startThrow(r,near,true); blocked[near.Character]=true; release(); blocked[near.Character]=nil
    check(sends==1,"new obstruction cancels charged throw")
    r=record(); startThrow(r,near,true); State.Config.KnifeAim=false; release()
    check(sends==1,"disabling prediction cancels a protected charge")
    r=record()
    check(not startThrow(r,near,true),"selected-target automation requires prediction")
    startThrow(r); release()
    check(sends==2 and State.LastRequest.Target==nil,"prediction off retains manual throwing")
    State.Config.KnifeAim=true; State.Config.RequireClearKnifeTarget=false
    acquired=nil; releaseLost=true; r=record(); startThrow(r); release()
    check(sends==3 and State.LastRequest.ManualFallback,"explicit fallback setting allows cursor throwing")
    State.Config.RequireClearKnifeTarget=true; releaseLost=false; releaseTarget=near
    r=record(); blocked[near.Character]=true; startThrow(r); release(); blocked[near.Character]=nil
    check(sends==4 and State.LastRequest.ManualFallback,
        "manual throw falls back to cursor if the release-time assisted path became obstructed")
    sends=3
    State.Config.RequireClearKnifeTarget=true; acquired=near; releaseLost=false
    r=record(); startThrow(r); excludedPath=true; release(); excludedPath=false
    check(sends==3,"excluded player in path cancels throw")
    r=record(); startThrow(r); weaponReady=false; release(); weaponReady=true
    check(sends==3,"unequip cancels throw")
    r=record(); startThrow(r); r.ThrowToken+=1; release()
    check(sends==3,"cancelled charge token cannot release")
    r=record(); startThrow(r); failRemote=true; release(); failRemote=false
    check(sends==3 and not r.Charging and r.LastThrow==-math.huge,"throw send failure releases charge and cooldown")
    r=record(); startThrow(r,near,true,function() return false end); release()
    check(sends==3 and not r.Charging and r.LastThrow==-math.huge,"stopping automatic action cancels its deferred throw before sending")
    r=record(); clickKnife(r)
    check(contacts==1 and r.StabTarget==near,"manual click requests one selected stab contact")
    clickKnife(r)
    check(contacts==1,"cooldown click does not repeat assisted contact")
    knifeFeedback("Throw cooldown: 1.0s")
    local cooldownFeedback=State.KnifeFeedback
    knifeFeedback("Throw cooldown: 0.8s")
    check(State.KnifeFeedback==cooldownFeedback
        and State.KnifeFeedback.Message=="Throw cooldown: 0.8s",
        "repeated cooldown countdown updates one feedback record rather than flooding logs")
    knifeFeedback("Equip a ready knife to throw")
    check(State.KnifeFeedback~=cooldownFeedback,
        "a new non-cooldown error creates a distinct feedback event")
    -- A deliberately manual E/right-click with M enabled must not disappear
    -- merely because every experimental target-side candidate is blocked.
    -- Automatic selected-player attacks must still refuse cursor fallback.
    local originalMagicSelector=targetSideKnifeThrow
    targetSideKnifeThrow=function()
        State.LastKnifeTargetSideScan={Selected=false}
        return nil
    end
    State.Config.KnifeTargetSideShot=true
    acquired=nil;releaseLost=true;releaseTarget=nil
    sends=0
    r=record();startThrow(r);release()
    check(sends==1 and not r.Charging and State.LastRequest.ManualFallback
        and State.LastRequest.Target==nil,
        "manual M-mode knife releases toward native cursor when no experimental assisted route qualifies")
    check(State.LastKnifeTargetSideScan.DispatchStatus
        =="Manual cursor throw sent; server outcome unknown",
        "an M-mode manual fallback is reported as a cursor shot, not a guaranteed assisted hit")
    excludedPath=true
    r=record();startThrow(r);release()
    excludedPath=false
    check(sends==1 and not r.Charging,
        "manual M-mode cursor fallback still rejects a protected player in the projectile path")
    check(State.LastKnifeTargetSideScan.DispatchStatus=="Cancelled before dispatch",
        "blocked manual M-mode release is correctly diagnosed as never dispatched")
    failAnimation="AfterThrow"
    r=record();startThrow(r);release()
    failAnimation=false
    check(sends==2 and r.LastThrow==now and not r.Charging
        and State.LastKnifeTargetSideScan.DispatchStatus
            =="Request sent; local effects failed",
        "a real native cursor throw remains sent and on cooldown if the final local animation fails")
    r=record();startThrow(r,near,true);release()
    check(sends==2 and not r.Charging and r.LastThrow==-math.huge,
        "strict selected-player M-mode still cannot send an unverified manual cursor fallback")
    targetSideKnifeThrow=originalMagicSelector
    State.Config.KnifeTargetSideShot=false
end

do
    local State={Config={MagicBullet=true},Stats={SkippedGunShots=0,GunRequests=0},PendingGun={},
        Performance={LastSelectionMs=0}}
    local env={}
    local workspace={CurrentCamera={ViewportSize={X=800,Y=600}}}
    State.GunAimAnchor=function() return {X=400,Y=300},"CameraCenter" end
    State.GunRequiredTimingPasses=function(_,onScreenOnly)
        return onScreenOnly and 3 or 5
    end
    State.GunTimingEvidenceValid=function(_,solution,required)
        return solution~=nil and (solution.TimingPassed or 0)>=required
            and (solution.TimingCoverage or 0)>=(required==5 and 1 or .6)
    end
    State.GunFinalCoverRequired=function() return false end
    local function sampleMotion() end
    -- INSERT_MUZZLE
    local attachment={WorldPosition=vec(0),WorldCFrame=frame(0)}
    local root={FindFirstChild=function() return attachment end,AssemblyLinearVelocity=vec(0)}
    local own={FindFirstChild=function(_,name) return name=="HumanoidRootPart" and root end}
    local player={Character=own}
    local targetCharacter={}
    local targetPart={Name="UpperTorso",Parent=targetCharacter,CanQuery=true,
        IsA=function(_,class) return class=="BasePart" end}
    function targetCharacter:FindFirstChild(name)
        return name=="UpperTorso" and targetPart or nil
    end
    local target={Name="Murderer",Character=targetCharacter}
    local Players={FindFirstChild=function() return target end}
    local function alive() return true end
    local function roleFor() return "Murderer" end
    State.IsCombatTarget=function(kind,p) return kind=="Gun" and roleFor(p)=="Murderer" or kind=="Knife" and roleFor(p)~="Murderer" end
    State.CanUseCombatWeapon=function(kind) return kind=="Knife" and roleFor(player)=="Murderer" end
    local function ready() return true end
    local function clearPath() return true end
    local function sampleRayHitsBody() return true end
    local RaycastParams={new=function() return {} end}
    local Enum={RaycastFilterType={Include="Include"}}
    State.IsPlayerExcluded=function() return false end
    State.ExcludedPlayerInShotPath=function() return false end
    local payloadOrigin,predictionOrigin
    local calls,move=0,0
    local movingRig=false
    local function movingFrame(x)
        local result=frame(x)
        function result:PointToObjectSpace(point) return vec(point.X-self.Position.X) end
        function result:PointToWorldSpace(point) return vec(point.X+self.Position.X) end
        return result
    end
    local coverage,passes=1,5
    local seenScreenPolicy
    local assisted,blockedManual=true,false
    local weapon={GetMouseTargetCFrame=function() return frame(13) end}
    local bodyVisible,leadVisible=true,true
    State.IsAimPointOnScreen=function(point) return point and (point.X==9 and bodyVisible or point.X==10 and leadVisible) end
    local function aimPoint(_,_,_,origin,onScreenOnly)
        seenScreenPolicy=onScreenOnly
        calls+=1; predictionOrigin=origin
        if not assisted then return nil,nil,nil end
        attachment.WorldPosition=vec(attachment.WorldPosition.X+move)
        attachment.WorldCFrame=frame(attachment.WorldPosition.X)
        if movingRig then
            now+=.025
            root.Position=attachment.WorldPosition
            root.CFrame=movingFrame(root.Position.X)
            root.AssemblyLinearVelocity=vec(25)
        end
        return frame(10),target.Name,{Player=target,Character=target.Character,
            AimPart="UpperTorso",BodyPoint=vec(9),TimingCoverage=coverage,TimingPassed=passes}
    end
    local remote={IsA=function(_,kind) return kind=="RemoteEvent" end,
        FireServer=function(_,origin) payloadOrigin=origin.Position end}
    local item={Enabled=true,FindFirstChild=function() return remote end}
    local function record() return {Item=item,LastGun=-math.huge} end
    -- INSERT_PENDING_ACCOUNTING
    -- INSERT_P_MODE_POLICY
    State.SeenTarget,State.BulletLineClean=function() return nil end,function() return true end
    -- INSERT_GUN
    move=.1
    local firstGunSent=sendGun(record())
    check(firstGunSent and payloadOrigin==predictionOrigin
        and State.PendingGun[1] and State.PendingGun[1].Origin==payloadOrigin,
        ("gun prediction, pending record and payload share the sampled origin (sent=%s origin=%s predicted=%s reason=%s)")
            :format(tostring(firstGunSent),tostring(payloadOrigin and payloadOrigin.X),
                tostring(predictionOrigin and predictionOrigin.X),
                tostring(State.LastGunSkip and State.LastGunSkip.Message)))
    move=1; calls=0; payloadOrigin=nil
    check(not sendGun(record()) and calls==2 and payloadOrigin==nil,
        "repeated muzzle movement cancels after one recalculation")
    move=.4; movingRig=true; calls=0; payloadOrigin=nil
    root.Position=attachment.WorldPosition; root.CFrame=movingFrame(root.Position.X)
    root.AssemblyLinearVelocity=vec(25)
    check(sendGun(record()) and calls==2 and payloadOrigin==attachment.WorldPosition
        and State.PendingGun[#State.PendingGun].Origin==payloadOrigin,
        "moving and jumping shooter uses the final real muzzle while retaining only two aim scans")
    movingRig=false
    move=0; target.Excluded=true
    State.IsPlayerExcluded=function(p) return p.Excluded end
    check(not sendGun(record()),"gun still refuses excluded targets")
    target.Excluded=false; State.Config.ConservativeGun=true; coverage=.8
    payloadOrigin=nil
    check(not sendGun(record()) and payloadOrigin==nil,"final firing gate rejects partial timing coverage")
    check(State.GunSkipReasons and
        (State.GunSkipReasons["Shot skipped: uncertain target timing; reposition and fire again"] or 0)>=1,
        "gun rejection diagnostics preserve the exact timing failure reason")
    State.LastGunFeedback={Message="Recent server ray result",SentAt=os.clock(),TargetHit=false}
    check(not sendGun(record()) and State.LastGunFeedback.Message=="Recent server ray result"
        and State.LastGunSkip and State.LastGunSkip.Message:find("Shot skipped",1,true),
        "rejected aim checks do not erase a recent correlated gun reply in the HUD")
    State.LastGunFeedback={Message="Late correlated server reply",
        SentAt=os.clock()-5,UpdatedAt=os.clock(),TargetHit=true}
    check(not sendGun(record()) and State.LastGunFeedback.Message=="Late correlated server reply",
        "a late server reply stays visible based on receipt time, not the older request time")
    State.LastGunFeedback.UpdatedAt=os.clock()-3
    check(not sendGun(record()) and State.LastGunFeedback.Message:find("Shot skipped",1,true),
        "an outdated server reply yields to the next actual aim-rejection reason")
    coverage=1; passes=3
    check(not sendGun(record()),"final firing gate rejects incomplete conservative sampling")
    passes=5
    check(sendGun(record()),"fully sampled conservative gun solution sends")
    check(sendGun(record(),nil,false,true) and seenScreenPolicy==true and State.LastRequest.Mode=="OnScreenAssist",
        "screen-only shot uses the assisted pipeline and records its policy")
    State.GunPathClear=function()
        State.LastGunPathBlock={Kind="OtherAvatar"}
        return false
    end
    payloadOrigin=nil
    check(not sendGun(record(),nil,false,true) and payloadOrigin==nil
        and State.LastGunSkip.Message=="Shot skipped: another player may cross the firing path",
        "automatic gun skips a lane somebody else may cross with a specific reason")
    State.GunPathClear=nil
    coverage=.8; passes=4; payloadOrigin=nil
    check(sendGun(record(),nil,false,true) and payloadOrigin~=nil,
        "automatic on-screen gun fires with four verified timing hypotheses")
    payloadOrigin=nil
    check(not sendGun(record()) and payloadOrigin==nil,
        "manual conservative gun still requires full timing coverage")
    coverage=.4; passes=2; payloadOrigin=nil
    check(not sendGun(record(),nil,false,true) and payloadOrigin==nil,
        "automatic gun still rejects uncertain two-of-five timing hypotheses")
    coverage=1; passes=5
    bodyVisible=false; payloadOrigin=nil
    check(not sendGun(record(),nil,false,true) and payloadOrigin==nil,"final send cancels when body point leaves the screen")
    bodyVisible=true; leadVisible=false
    check(not sendGun(record(),nil,false,true) and payloadOrigin==nil,"final send cancels when predicted lead point leaves the screen")
    leadVisible=true; assisted=false; State.Config.ConservativeGun=true; payloadOrigin=nil
    check(sendGun(record()) and State.LastRequest.ManualFallback and State.LastRequest.Target==nil
        and State.LastRequest.Position.X==13,
        "manual gun click falls back to the native cursor if assisted targeting fails")
    payloadOrigin=nil
    check(not sendGun(record(),nil,false,true) and payloadOrigin==nil,
        "automatic triggerbot still refuses all cursor fallback shots")
    State.LastGunScan={Eligible=0,OnScreen=0}
    check(not sendGun(record(),nil,false,true)
        and State.LastGunSkip.Message=="Shot skipped: no eligible gun opponent",
        "gun skip reason distinguishes no eligible opponent from a failed timing check")
    State.LastGunScan={Eligible=1,OnScreen=0}
    check(not sendGun(record(),nil,false,true)
        and State.LastGunSkip.Message=="Shot skipped: no eligible opponent visible on screen",
        "gun skip reason distinguishes an offscreen opponent from an inaccurate prediction")
    State.LastGunScan={Eligible=1,OnScreen=1}
    check(not sendGun(record(),nil,false,true)
        and State.LastGunSkip.Message=="Shot skipped: visible target did not pass cover and timing checks",
        "visible targets have a distinct covered-or-uncertain rejection reason")
    State.LastGunScan={Eligible=1,OnScreen=1,Failure="TimingUncertain"}
    check(not sendGun(record(),nil,false,true)
        and State.LastGunSkip.Message=="Shot skipped: target timing rays did not agree",
        "a timing-specific rejected scan surfaces its real timing reason")
    State.LastGunScan={Eligible=1,OnScreen=1,Failure="PredictedOffscreen"}
    check(not sendGun(record(),nil,false,true)
        and State.LastGunSkip.Message=="Shot skipped: predicted shot point left the screen",
        "screen-edge prediction rejection is not mislabeled as failed timing")
    State.LastGunScan={Eligible=1,OnScreen=1,Failure="NoBodyIntersection"}
    check(not sendGun(record(),nil,false,true)
        and State.LastGunSkip.Message=="Shot skipped: predicted ray missed visible body",
        "predicted body-ray miss is surfaced without firing blindly")
    check(not sendGun(record(),target,true) and payloadOrigin==nil,
        "explicit locked target refuses cursor fallback")
    State.ExcludedPlayerInShotPath=function() return blockedManual end
    blockedManual=true
    check(not sendGun(record()) and payloadOrigin==nil,
        "manual cursor fallback cannot fire through a protected player's body")
    blockedManual=false
    check(sendGun(record()) and State.LastRequest.ManualFallback,
        "screen-only rejection does not change manual cursor fallback behavior")
end
print(string.format("%d combat assertions passed",passed))
