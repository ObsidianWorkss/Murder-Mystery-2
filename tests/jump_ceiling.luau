local State={}
local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end
local vectorMeta={}
local function vec(x,y,z) return setmetatable({X=x,Y=y,Z=z},vectorMeta) end
vectorMeta.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vectorMeta.__index=function(v,key)
    if key=="Magnitude" then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) end
end
local Vector3={new=vec}
local calls=0
local hit={Distance=.95,Normal={Y=-1}}
local workspace={Blockcast=function(_,frame,size,direction,params)
    calls+=1
    assert(frame and size.X>0 and size.Y>0 and size.Z>0 and direction.Y>0)
    return hit
end}
-- INSERT_CEILING_CAST
local root={Position=vec(0,0,0)}
local head={CFrame={},Size=vec(2,1,1)}
local first=State.GunJumpCeilingRise(root,head,{},50,196.2,10)
check(math.abs(first-.91)<1e-6 and calls==1,
    "jump head Blockcast computes physical rise from the collision distance")
check(State.GunJumpCeilingRise(root,head,{},50,196.2,10.01)==first and calls==1,
    "unchanged headroom is cached rather than recast for every aim sample")
root.Position=vec(.5,0,0)
hit={Distance=2,Normal={Y=-1}}
check(math.abs(State.GunJumpCeilingRise(root,head,{},50,196.2,10.02)-1.96)<1e-6
    and calls==2,"target movement invalidates a previously cached ceiling")
hit={Distance=.2,Normal={Y=0}}
check(State.GunJumpCeilingRise(root,head,{},50,196.2,10.07)==nil and calls==3,
    "vertical wall contacts are not falsely classified as overhead ceilings")
hit=nil
check(State.GunJumpCeilingRise(root,head,{},50,196.2,10.12)==nil and calls==4,
    "open sky preserves the normal ballistic jump model")
check(State.GunJumpCeilingRise(root,head,{},-30,196.2,10.15)==nil and calls==4,
    "falling targets do not launch unnecessary upward collision casts")
check(State.GunJumpCeilingRise(root,nil,{},50,196.2,10.16)==nil and calls==4,
    "streamed-out head safely retains the previous airborne predictor")
State.LastAimMotionPolicy={JumpPhase="Rising",RepeatedJumps=3,CeilingRise=.91,
    Fast=false,ControlledVertical=false}
State.LastMotionPrediction={Kind="Steering",Confidence=.75}
local diagnostic=State.GetJumpPredictionDiagnostics()
check(diagnostic.Phase=="Rising" and diagnostic.RecentJumpSequence==3
    and diagnostic.CeilingLimited and diagnostic.CeilingRiseStuds==.91
    and diagnostic.HorizontalModel=="Steering" and diagnostic.ModelConfidence==.75,
    "jump diagnostics expose observed spam cadence, physical ceiling and steering confidence")
print(string.format("%d ceiling collision assertions passed",passed))
