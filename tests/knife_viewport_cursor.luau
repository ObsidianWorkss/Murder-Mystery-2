-- Knife candidate ranking compares viewport samples to a viewport reticle.
local mt={}
local function vec2(x,y) return setmetatable({X=x,Y=y},mt) end
mt.__sub=function(a,b) return vec2(a.X-b.X,a.Y-b.Y) end
mt.__mul=function(a,b)
    if type(a)=="number" then a,b=b,a end
    return vec2(a.X*b,a.Y*b)
end
local Vector2={new=vec2}
local function typeof(v) return getmetatable(v)==mt and "Vector2" or type(v) end
local pointerReads=0
local UIS={GetMouseLocation=function()
    pointerReads+=1
    return vec2(420,340)
end}
local State={GunViewportOffset=function() return vec2(20,40) end}
local isTouch=false
local function touchInput() return isTouch end
-- INSERT_KNIFE_VIEWPORT_CURSOR
local passed=0
local function check(ok,desc)
    assert(ok,desc)
    passed+=1
    print("PASS: "..desc)
end
local camera={ViewportSize=vec2(800,600)}
local pointer=knifeAimCursor(camera,nil,nil)
check(pointer.X==400 and pointer.Y==300 and pointerReads==1,
    "mouse location is converted from GUI screen coordinates into body viewport coordinates")
local focus=knifeAimCursor(camera,160,110)
check(focus.X==160 and focus.Y==110 and pointerReads==1,
    "locked focus already in viewport coordinates is not offset again")
isTouch=true
local centered=knifeAimCursor(camera,nil,nil)
check(centered.X==400 and centered.Y==300 and pointerReads==1,
    "touch aiming uses camera viewport center without reading the mouse")
isTouch=false
State.GunViewportOffset=nil
local fallback=knifeAimCursor(camera,nil,nil)
check(fallback.X==420 and fallback.Y==340,
    "old test contexts without a viewport-offset provider retain cursor behavior")
print(("Knife viewport cursor passed: %d"):format(passed))
