-- Source-extracted full-body knife motion sampling. Each changed part uses a
-- fresh, immutable local-frame anchor, not the original selected body's age.
local mt={}
local function vec(x) return setmetatable({X=x or 0,Kind="Vector3"},mt) end
mt.__sub=function(a,b) return vec(a.X-b.X) end
mt.__index=function(a,k) if k=="Magnitude" then return math.abs(a.X) end end
local function typeof(x) return getmetatable(x)==mt and "Vector3" or type(x) end
local State={}
local seen={}
local missing=false
local function predict(part,root,origin,kind,item,anchor)
    seen[#seen+1]={Part=part,Root=root,Origin=origin,Kind=kind,Item=item,Anchor=anchor}
    if missing then return nil,nil,false,"Missing",nil,nil,nil end
    return anchor,1,false,"CurrentPart",
        function(t) return vec(anchor.X+5*t) end,20,0
end

-- INSERT_KNIFE_PART_MOTION

local passed=0
local function check(ok,description)
    assert(ok,description)
    passed+=1
    print("PASS: "..description)
end
local first={CFrame={Position=vec(2)}}
local nextPart={CFrame={Position=vec(10)}}
local root={}
local gunOrigin=vec(0)
local tool={}
local model=State.KnifeBodyPartMotion(nextPart,root,gunOrigin,tool)
check(model and model.Anchor.X==10 and model.PositionAt(1).X==15,
    "corrected target part uses its own present pose rather than an old part anchor")
check(seen[1].Part==nextPart and seen[1].Root==root
    and seen[1].Kind=="Knife" and seen[1].Item==tool,
    "resampling uses actual selected body, target root, and equipped knife")
local frozen={Position=vec(12)}
nextPart.CFrame={Position=vec(99)}
local frozenModel=State.KnifeBodyPartMotion(nextPart,root,gunOrigin,tool,frozen)
check(frozenModel.Anchor.X==12 and seen[2].Anchor.X==12,
    "the captured part frame cannot mix with later movement during one scan")
missing=true
check(State.KnifeBodyPartMotion(first,root,gunOrigin,tool)==nil,
    "missing motion or projectile evidence cannot invent a replacement solution")
missing=false
local third={CFrame={Position=vec(18)}}
local newModel=State.KnifeBodyPartMotion(third,root,gunOrigin,tool)
check(newModel and newModel.Anchor.X==18 and seen[4].Part==third,
    "a later body-part scan refreshes its own independent motion model")
print(("Knife fresh part motion passed: %d"):format(passed))
