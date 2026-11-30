-- Extracted production summary: distinguish server rays from missing responses.
local State={ShotLog={
    {ShotId=1,Outcome="TargetHit",TargetHit=true,ShooterSpeedAtFire=25,TargetSpeedAtFire=14,ResponseSeconds=.08,TargetTravel=1.3,SelectionMs=2,
        JumpPhase="Rising",JumpRepeats=3,CeilingRise=.91,
        Latency={OwnRTT=.04,TargetAge=.08,PeerRTT=.12,ServerReplyRTT=.1}},
    {ShotId=2,Outcome="OtherAvatar",TargetHit=false,ShooterSpeedAtFire=2,TargetSpeedAtFire=20,ResponseSeconds=.12,SelectionMs=3},
    {ShotId=3,Outcome="CoverOrObject",TargetHit=false,ShooterSpeedAtFire=18,TargetSpeedAtFire=4,ResponseSeconds=.1},
    {ShotId=4,Outcome="NoReportedHit",TargetHit=false,ShooterSpeedAtFire=0,TargetSpeedAtFire=0,ResponseSeconds=.2},
    {ShotId=5,Outcome="TargetEquipment",TargetHit=false,ShooterSpeedAtFire=0,TargetSpeedAtFire=0,ResponseSeconds=.1},
    {ShotId=6,Status="NoCorrelatedResponse"}
}}
-- INSERT_DIAGNOSTICS
local d=State.GetGunMissDiagnostics()
assert(d.Hits==1 and d.Misses==4 and d.Unknown==1,
    "unmatched server replies are unknown, not gun misses")
assert(d.OtherAvatar==1 and d.CoverOrObject==1
    and d.NoReportedHit==1 and d.TargetEquipment==1,
    "wrong avatar, cover, blank ray and equipment contacts remain distinct")
assert(d.MissesWhileMoving==2,
    "moving-shooter and moving-target misses are measurable without claiming causation")
assert(d.Responses==5 and math.abs(d.MeanResponseMs-120)<.0001,
    "only correlated response durations contribute to mean round-trip feedback")
assert(#d.Recent==6 and d.Recent[1].ShooterSpeed==25 and d.Recent[1].TargetTravel==1.3,
    "recent rows preserve movement and displacement observations")
assert(d.Recent[1].OwnPingMs==40 and d.Recent[1].TargetAgeMs==80
    and d.Recent[1].OtherPlayerPingMs==120 and d.Recent[1].ServerReplyEstimateMs==100,
    "per-shot diagnostics retain separate local, target-age, peer, and server-feedback latency inputs")
assert(d.Recent[1].JumpPhase=="Rising" and d.Recent[1].JumpRepeats==3
    and math.abs(d.Recent[1].CeilingRise-.91)<.000001,
    "per-shot diagnostics preserve observed jump spam and collision-limited headroom")
assert(d.Recent[6].Outcome=="Unknown" and d.Recent[6].ResponseMs==nil,
    "unanswered requests are not given invented latency or hit outcome")
State.ShotLog={}
d=State.GetGunMissDiagnostics()
assert(d.Responses==0 and d.MeanResponseMs==0 and d.Hits==0 and d.Unknown==0,
    "new session without gun feedback does not invent metrics")
print("8 gun diagnostics assertions passed")
