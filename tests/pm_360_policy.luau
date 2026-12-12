-- Mode-scoped 360-degree acquisition policy. Normal F7/knife controls unchanged.
local State={Config={TargetSideShot=false,KnifeTargetSideShot=false,
    KnifeAllDirections=false,SheriffPScreenOnly=true,GunTriggerMode="Center FOV",
    TriggerbotFOV=110}}
local vector2Meta={}
vector2Meta.__sub=function(a,b)
    return setmetatable({X=a.X-b.X,Y=a.Y-b.Y},vector2Meta)
end
vector2Meta.__index=function(a,key)
    if key=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y) end
end
local Vector2={new=function(x,y) return setmetatable({X=x,Y=y},vector2Meta) end}

-- INSERT_PM_SCREEN_POLICY
-- INSERT_TRIGGER_FULL_SCREEN_POLICY
-- INSERT_PM_SCORE_POLICY

local passed=0
local function check(ok,why)
    assert(ok,why)
    passed+=1
    print("PASS: "..why)
end
check(State.PModeScreenOnly(true)==true,
    "normal gun trigger retains its on-screen restriction when P is off")
check(State.PModeScreenOnly(false)==false,
    "normal manual gun shot stays manual when P is off")
State.Config.TargetSideShot=true
check(State.PModeScreenOnly(true)==false,
    "P-mode trigger can select an opponent outside the camera frame")
check(State.PModeScreenOnly(false)==false,
    "manual P-mode can select an opponent behind the camera")
check(State.Config.SheriffPScreenOnly==true and State.PModeScreenOnly(true)==false,
    "outdated saved Sheriff P screen-only preference cannot defeat P's 360-degree behavior")
check(State.GunSelectionScore(false,false,nil,nil,42)==42,
    "offscreen P selection ranks by world distance with no cursor available")
check(State.GunSelectionScore(false,true,{X=100,Y=100},nil,57)==57,
    "P selection ignores screen position even when the target is visible")
State.Config.TargetSideShot=false
check(State.GunSelectionScore(true,false,nil,{X=0,Y=0},42)==1000042,
    "ordinary gun selection retains its offscreen cursor penalty")
check(State.GunSelectionScore(true,false,nil,nil,42)==nil,
    "ordinary gun selection still rejects an unavailable reticle")
local okMalformed,missingScreen=pcall(State.GunSelectionScore,
    true,true,nil,{X=100,Y=100},42)
check(okMalformed and missingScreen==nil,
    "ordinary gun selection rejects a missing viewport projection without interrupting the scan")
local okNonfinite,invalidScreen=pcall(State.GunSelectionScore,
    true,true,{X=0/0,Y=100},{X=100,Y=100},42)
check(okNonfinite and invalidScreen==nil,
    "gun selection rejects nonfinite projected coordinates rather than corrupting target ranking")
local okCursor,invalidCursor=pcall(State.GunSelectionScore,
    true,true,{X=100,Y=100},{X=math.huge,Y=100},42)
check(okCursor and invalidCursor==nil,
    "gun selection rejects nonfinite cursor coordinates")
local okInvalidType,invalidType=pcall(State.GunSelectionScore,
    true,true,{X=100,Y=100},{X="corrupt",Y=100},42)
check(okInvalidType and invalidType==nil,
    "gun selection rejects malformed nonnumeric cursor coordinates without an exception")
okInvalidType,invalidType=pcall(State.GunSelectionScore,
    true,true,{X="corrupt",Y=100},{X=100,Y=100},42)
check(okInvalidType and invalidType==nil,
    "gun selection rejects malformed nonnumeric projection coordinates without an exception")
State.GunSelectionAnchor=function() return nil end
local viewport={ViewportSize={X=640,Y=480}}
State.Config.GunTriggerMode="Full screen"
local cx,cy,radius=State.TriggerbotScreenPolicy(viewport)
check(cx==320 and cy==240 and radius==0
    and State.TriggerbotInFOV({X=5,Y=6},cx,cy,radius),
    "full-screen trigger accepts a visible body when the free mouse is outside the viewport")
check(State.GunSelectionScore(true,true,{X=5,Y=6},nil,42)==42
    and State.GunSelectionScore(true,false,{X=5,Y=6},nil,42)==nil,
    "full-screen trigger selects the nearest visible body without a cursor, never an offscreen one")
State.Config.GunTriggerMode="Center FOV"
cx,cy,radius=State.TriggerbotScreenPolicy(viewport)
check(cx==nil and cy==nil and not State.TriggerbotInFOV({X=320,Y=240},cx,cy,radius)
    and State.GunSelectionScore(true,true,{X=320,Y=240},nil,42)==nil,
    "center-FOV trigger still fails closed with no cursor and P mode off")
check(State.PModeScreenOnly(true)==true,
    "turning P off immediately restores the normal trigger viewport rule")
check(State.MModeScreenOnly(false)==true,
    "normal manual knife throw still uses its configured visible-screen policy")
State.Config.KnifeTargetSideShot=true
check(State.MModeScreenOnly(false)==false,
    "M-mode allows off-screen knife prediction even when normal all-direction aim is off")
check(State.MModeScreenOnly(true)==false,
    "strict locked M-mode remains independent of camera direction")
check(State.KnifeSelectionScore(false,false,nil,nil,24)==24,
    "M-mode can select a target behind the camera without any free mouse cursor")
check(State.KnifeSelectionScore(false,true,{X=1,Y=2},{X=500,Y=500},42)==42,
    "M-mode ranks valid targets by world distance instead of favoring an unrelated reticle")
check(State.KnifeSelectionScore(true,true,{X=1,Y=2},nil,42)==nil,
    "manual screen-only knife aim never invents cursor input")
check(State.KnifeSelectionScore(true,true,nil,{X=10,Y=20},42)==nil,
    "malformed on-screen knife projection safely rejects a missing screen point")
check(State.KnifeSelectionScore(true,true,{X=0/0,Y=5},{X=0,Y=0},42)==nil,
    "knife selection safely rejects nonfinite viewport projection")
okInvalidType,invalidType=pcall(State.KnifeSelectionScore,
    true,true,{X="corrupt",Y=5},{X=0,Y=0},42)
check(okInvalidType and invalidType==nil,
    "knife selection rejects malformed nonnumeric viewport coordinates without an exception")
State.Config.KnifeTargetSideShot=false
check(State.KnifeSelectionScore(false,false,{X=10,Y=20},{X=10,Y=20},24)==1000024,
    "turning M off restores normal offscreen knife cursor ranking")
check(State.KnifeSelectionScore(true,true,{X=10,Y=20},{X=10,Y=20},24)==0,
    "normal screen-only knife aim keeps its original reticle center")
check(State.MModeScreenOnly(false)==true,
    "turning M off restores normal knife direction rules")
State.Config.KnifeAllDirections=true
check(State.MModeScreenOnly(false)==false,
    "normal knife all-directions option continues to work independently")

local vector
local vectorMeta={}
function vectorMeta.__index(a,key)
    if key=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
end
function vectorMeta.__add(a,b) return vector(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
function vectorMeta.__sub(a,b) return vector(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
function vectorMeta.__mul(a,b)
    if type(b)=="number" then return vector(a.X*b,a.Y*b,a.Z*b) end
    return vector(a.X*b.X,a.Y*b.Y,a.Z*b.Z)
end
vector=function(x,y,z) return setmetatable({X=x,Y=y,Z=z},vectorMeta) end
local Vector3={zero=vector(0,0,0)}
local hitOffsets={Vector3.zero}
local hitPartNames={Gun={"UpperTorso"},Knife={"UpperTorso"}}
local COMBAT_QUERY_LIMIT=1000
local player={Character={FindFirstChild=function() return nil end}}
local function clearPath() return true end
State.IsGhostMurderer=function() return false end
State.GunTargetBodyEligible=function() return true end
State.TriggerbotScreenPolicy=function() return 500,400,0 end
State.Config.UnlimitedCombatRange=true
local part={Size=vector(2,2,2),Position=vector(0,0,10),CanQuery=true,Transparency=0}
part.CFrame={Position=part.Position,VectorToWorldSpace=function(_,offset) return offset end}
function part:IsA(class) return class=="BasePart" end
local character={FindFirstChild=function(_,name)
    if name=="UpperTorso" then return part end
    return nil
end}
local camera={WorldToViewportPoint=function() return vector(500,400,-5),false end}
-- INSERT_PM_BODY_SAMPLES

State.Config.TargetSideShot=true
State.Config.KnifeTargetSideShot=false
State.Config.KnifeAllDirections=false
local gunDistance,gunBody=visibleBodySamples(character,"Gun",Vector3.zero,camera,nil,nil,nil,false)
check(gunDistance==10 and #gunBody.UpperTorso.Samples==1,
    "production gun sampler includes a target behind the camera without a cursor in P-mode")
State.Config.TargetSideShot=false
local ordinaryDistance,ordinaryBody=visibleBodySamples(character,"Gun",Vector3.zero,camera,
    {X=500,Y=400},nil,nil,true)
check(ordinaryDistance==nil and #ordinaryBody.UpperTorso.Samples==0,
    "production normal gun sampler still excludes a target behind the camera")
State.Config.KnifeTargetSideShot=true
local knifeDistance,knifeBody=visibleBodySamples(character,"Knife",Vector3.zero,camera,
    {X=500,Y=400},nil,true,false)
check(knifeDistance==10 and #knifeBody.UpperTorso.Samples==1,
    "production M-mode knife sampler ranks offscreen targets by world distance rather than one million cursor pixels")
local mNoCursor,mBody=visibleBodySamples(character,"Knife",Vector3.zero,camera,nil,nil,true,false)
check(mNoCursor==10 and mBody.UpperTorso.Samples[1].CursorScore==10,
    "production M-mode sampler retains a behind-camera opponent without a mouse cursor")
State.Config.KnifeTargetSideShot=false
local ordinaryKnifeDistance=visibleBodySamples(character,"Knife",Vector3.zero,camera,
    {X=500,Y=400},nil,false,false)
check(ordinaryKnifeDistance==nil,
    "normal knife sampler still excludes an offscreen target with all-directions disabled")
print(("P/M direction-policy tests passed: %d"):format(passed))
