-- Source-extracted M-only major-limb selection policy. No game actions.
local State={Config={KnifeTargetSideShot=false}}
-- INSERT_KNIFE_PART_PRIORITY

local count=0
local function check(ok,description)
    assert(ok,description)
    count+=1
    print("PASS: "..description)
end

local majorArms={"RightUpperArm","LeftUpperArm","Right Arm","Left Arm"}
local majorLegs={"RightUpperLeg","LeftUpperLeg","Right Leg","Left Leg"}
local tinyParts={"RightHand","LeftHand","RightFoot","LeftFoot",
    "RightLowerArm","LeftLowerArm","RightLowerLeg","LeftLowerLeg"}

check(gunPartAimPriority("Knife","UpperTorso")==4
    and gunPartAimPriority("Knife","Head")==2,
    "M-disabled knife keeps the original torso and head priorities")
for _,part in ipairs(majorArms) do
    check(gunPartAimPriority("Knife",part)==0,
        "ordinary knife aiming does not acquire a covered target using "..part)
end
for _,part in ipairs(majorLegs) do
    check(gunPartAimPriority("Knife",part)==0,
        "ordinary knife aiming does not change the leg policy for "..part)
end

State.Config.KnifeTargetSideShot=true
check(gunPartAimPriority("Knife","LeftUpperArm")==0,
    "merely enabling M cannot change ordinary preview or real-handle limb aiming")
check(gunPartAimPriority("Knife","LeftUpperArm",nil,false)==0,
    "M limb target selection is denied without an explicit partial-cover request")
for _,part in ipairs(majorArms) do
    check(gunPartAimPriority("Knife",part,nil,true)==0.9,
        "opt-in M knife can examine a major arm "..part)
end
for _,part in ipairs(majorLegs) do
    check(gunPartAimPriority("Knife",part,nil,true)==0.55,
        "opt-in M knife can examine a major leg "..part)
end
for _,part in ipairs(tinyParts) do
    check(gunPartAimPriority("Knife",part,nil,true)==0,
        "tiny knife collision targets remain excluded: "..part)
end
check(gunPartAimPriority("Knife","Head")>gunPartAimPriority("Knife","LeftUpperArm",nil,true)
    and gunPartAimPriority("Knife","LeftUpperArm",nil,true)>gunPartAimPriority("Knife","LeftUpperLeg",nil,true),
    "partial exposure cannot override core preference without quality evidence")
check(gunPartAimPriority("Gun","LeftUpperArm")==1,
    "experimental knife limb setting does not change gun aiming")
State.Config.KnifeTargetSideShot=false
check(gunPartAimPriority("Knife","LeftUpperArm")==0,
    "turning off M immediately restores ordinary knife aiming behavior")

print(("M knife partial body priority passed: %d"):format(count))
