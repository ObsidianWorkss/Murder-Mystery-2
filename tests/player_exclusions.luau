local passed=0
local function check(value,message)
    assert(value,message)
    passed+=1
    print("PASS: "..message)
end

-- INSERT_EXCLUSIONS

local owner={Name="Owner",UserId=1}
local protectedOne={Name="NotroFable",DisplayName="NotroFable",UserId=11767405934}
local protectedTwo={Name="Chikasid",DisplayName="Nico",UserId=5245130667}
local custom={Name="Example",DisplayName="Example",UserId=345}
local members={owner,protectedOne,protectedTwo,custom}
local cancels={}
local State={Config={ExcludedPlayers={}},PlayerActions={TargetId=nil}}
State.CancelExcludedWeaponActions=function(id) table.insert(cancels,id) end
installPlayerExclusions({State=State,Players={GetPlayers=function() return members end},Player=owner})

check(State.IsPlayerExcluded(protectedOne) and State.IsPlayerExcluded(protectedTwo),
    "both permanent accounts are protected by Roblox UserId")
check(State.IsPlayerExcluded(5245130667) and State.IsPlayerExcluded("5245130667"),
    "Chikasid protection accepts numeric and serialized identity")
check(not State.IsPlayerExcluded({UserId=678,Name="Chikasid"}),
    "lookalike usernames cannot claim the protected account's identity")

local found={}
for _,entry in ipairs(State.GetPlayerExclusions()) do
    if entry.Permanent then found[entry.UserId]=entry.Name end
end
check(found[11767405934]=="NotroFable" and found[5245130667]=="Chikasid",
    "both permanent accounts appear in the protection UI")
check(not State.SetPlayerExcluded(protectedTwo,false) and State.IsPlayerExcluded(protectedTwo),
    "Chikasid cannot be removed from built-in exclusions")
check(not State.SetPlayerExcluded(protectedOne,false) and State.IsPlayerExcluded(protectedOne),
    "existing NotroFable protection is preserved")
check(State.SetPlayerExcluded(custom,true) and State.IsPlayerExcluded(custom) and cancels[1]==345,
    "adding a player cancels their pending weapon actions")
check(State.SetPlayerExcluded(custom,false) and not State.IsPlayerExcluded(custom),
    "custom exclusions can still be removed")
State.SetPlayerExcluded(custom,true)
State.ClearPlayerExclusions()
check(not State.IsPlayerExcluded(custom) and State.IsPlayerExcluded(protectedOne)
    and State.IsPlayerExcluded(protectedTwo),
    "clearing custom exclusions keeps both permanent identities protected")
print(passed.." player exclusion assertions passed")
