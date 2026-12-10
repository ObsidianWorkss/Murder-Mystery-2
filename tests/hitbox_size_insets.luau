-- Both gun and knife interior samples scale their real safety margins to
-- miniature and nonuniform collision parts, without enlarging any part.
local Vector3={new=function(x,y,z) return {X=x,Y=y,Z=z} end}
local State={}
-- INSERT_PRODUCTION_HITBOX_INTERIOR
local passed=0
local function check(ok,desc)
    assert(ok,desc)
    passed+=1
    print("PASS: "..desc)
end
local ordinary=State.InteriorHitboxHalf(Vector3.new(2,2,2),.07)
check(math.abs(ordinary.X-.93)<.00001
    and math.abs(ordinary.Y-.93)<.00001 and math.abs(ordinary.Z-.93)<.00001,
    "standard two-stud torso keeps the original physical safety inset")
local slim=State.InteriorHitboxHalf(Vector3.new(.24,2,.24),.07)
check(math.abs(slim.X-.0912)<.00001 and math.abs(slim.Y-.93)<.00001
    and math.abs(slim.Z-.0912)<.00001,
    "slim R6/R15 part uses its own local X and Z dimensions instead of a fixed subtraction")
check(slim.X>.05 and slim.Z>.05,
    "small but genuine queryable .24-stud part remains eligible for center probing")
local miniature=State.InteriorHitboxHalf(Vector3.new(.1,.1,.1),.07)
check(miniature.X<.05 and miniature.Y<.05 and miniature.Z<.05,
    "tiny sub-threshold parts are still rejected by the existing minimum")
local gun=State.InteriorHitboxHalf(Vector3.new(.2,2,1),.06)
check(math.abs(gun.X-.076)<.00001 and math.abs(gun.Y-.94)<.00001,
    "gun samples adapt to a narrow 0.2-stud limb without reducing torso coverage")
local large=State.InteriorHitboxHalf(Vector3.new(8,2,1),.07)
check(math.abs(large.X-3.93)<.00001,
    "wide body parts keep a bounded absolute inset instead of needlessly shrinking")
local zero=State.InteriorHitboxHalf(Vector3.new(0,-1,0),.07)
check(zero.X==0 and zero.Y==0 and zero.Z==0,
    "degenerate hitbox dimensions cannot create negative interior extents")
print(("Scaled hitbox interiors passed: %d"):format(passed))
