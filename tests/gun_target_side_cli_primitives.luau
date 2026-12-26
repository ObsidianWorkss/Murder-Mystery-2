-- Minimal value types for isolated Sheriff shot tests in standalone Luau.
local vectorMeta={}
local function v3(x,y,z)
    return setmetatable({X=x or 0,Y=y or 0,Z=z or 0,__vector3=true},vectorMeta)
end
vectorMeta.__index=function(self,key)
    if key=="Magnitude" then
        return math.sqrt(self.X*self.X+self.Y*self.Y+self.Z*self.Z)
    end
    if key=="Unit" then
        local n=math.sqrt(self.X*self.X+self.Y*self.Y+self.Z*self.Z)
        return n>0 and v3(self.X/n,self.Y/n,self.Z/n) or v3(0,0,0)
    end
    if key=="Cross" then
        return function(a,b) return v3(a.Y*b.Z-a.Z*b.Y,a.Z*b.X-a.X*b.Z,a.X*b.Y-a.Y*b.X) end
    end
    if key=="Dot" then
        return function(a,b) return a.X*b.X+a.Y*b.Y+a.Z*b.Z end
    end
end
vectorMeta.__add=function(a,b) return v3(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
vectorMeta.__sub=function(a,b) return v3(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vectorMeta.__unm=function(a) return v3(-a.X,-a.Y,-a.Z) end
vectorMeta.__mul=function(a,b)
    if type(a)=="number" then return v3(a*b.X,a*b.Y,a*b.Z) end
    if type(b)=="number" then return v3(a.X*b,a.Y*b,a.Z*b) end
    error("Vector multiplication requires a scalar")
end
vectorMeta.__div=function(a,b) return v3(a.X/b,a.Y/b,a.Z/b) end
vectorMeta.__eq=function(a,b)
    return a.X==b.X and a.Y==b.Y and a.Z==b.Z
end
local Vector3={new=v3,zero=v3(0,0,0),xAxis=v3(1,0,0),yAxis=v3(0,1,0),zAxis=v3(0,0,1)}
local Vector2={new=function(x,y) return {X=x,Y=y} end}
local CFrame={}
function CFrame.new(x,y,z)
    local p=type(x)=="table" and x.__vector3 and x or v3(x,y,z)
    return {Position=p,__frame=true}
end
function CFrame.lookAt(origin)
    return CFrame.new(origin)
end
local function typeof(value)
    if type(value)=="table" and value.__frame then return "CFrame" end
    if type(value)=="table" and value.__vector3 then return "Vector3" end
    return type(value)
end
local Enum={RaycastFilterType={Exclude="Exclude"}}
Enum.RaycastFilterType.Include="Include"
