-- Source-extracted P-mode selection, with no actual remote or game state.
local passed=0
local function check(ok,message)
    assert(ok,message)
    passed+=1
    print("PASS: "..message)
end

local CFrame={new=function(position) return {Position=position} end}
local State={LastTargetSideScan={}}
local record={Item={}}
local snapshot={}
local muzzleFrame={Position={Kind="RealMuzzle"}}
local originFrame
local alternateFrame,alternateMuzzleBlocked
local murderer={Name="Murderer"}
local character={}
local virtualSolution={Player=murderer,Character=character,Position={Kind="VirtualPoint"}}
local realSolution={Player=murderer,Character=character,Position={Kind="RealPoint"}}
local chooseTarget
local selectAim=function()
    return CFrame.new(virtualSolution.Position),murderer.Name,virtualSolution
end
local function skip(message) error(message) end

local function decide()
    -- INSERT_PREFER_MUZZLE
    return {Frame=targetFrame,TargetName=targetName,Solution=solution,
        Origin=originFrame,Alternate=alternateFrame}
end
local function reset(blocked)
    alternateFrame=CFrame.new({Kind="AlternateOrigin"})
    originFrame=alternateFrame
    alternateMuzzleBlocked=blocked
    State.LastTargetSideScan={Selected=true}
end

reset(true)
local checks=0
chooseTarget=function(kind,origin,item,preferred,strict,screenOnly)
    checks+=1
    check(kind=="Gun" and origin==muzzleFrame.Position and item==record.Item
        and preferred==murderer and strict==true and screenOnly==false,
        "real-muzzle fallback rechecks the same eligible target")
    return realSolution
end
local chosen=decide()
check(checks==1 and chosen.Alternate==nil and chosen.Origin==muzzleFrame
    and chosen.Frame.Position==realSolution.Position and chosen.Solution==realSolution,
    "clear real-muzzle shot takes precedence over a risky virtual origin")
check(State.LastTargetSideScan.FallbackMuzzle==true,
    "real-muzzle preference is reported in shot diagnostics")

reset(true)
chooseTarget=function() checks+=1;return nil end
chosen=decide()
check(chosen.Alternate~=nil and chosen.Origin==chosen.Alternate
    and chosen.Solution==virtualSolution,
    "blocked real muzzle retains the eligible virtual-origin shot")

reset(true)
chooseTarget=function() checks+=1;return {Player={Name="Other"},
    Character=character,Position={Kind="WrongTarget"}} end
chosen=decide()
check(chosen.Alternate~=nil and chosen.TargetName==murderer.Name,
    "fallback never retargets to a different player")

reset(false)
chooseTarget=function() error("real-muzzle solver must not run") end
chosen=decide()
check(chosen.Alternate~=nil and chosen.Solution==virtualSolution,
    "ordinary clear-corridor P-mode selection remains unchanged")

print(("Gun muzzle preference passed: %d"):format(passed))
