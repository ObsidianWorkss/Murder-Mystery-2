local passed=0
local function check(ok,message) assert(ok,message); passed+=1; print("PASS: "..message) end
-- INSERT_VOTING
-- INSERT_EMERGENCY
local function signal()
    local s={Connections={}}
    function s:Connect(fn)
        local c={Callback=fn}
        function c:Disconnect() self.Disconnected=true end
        table.insert(self.Connections,c); return c
    end
    function s:Fire(...)
        for _,c in ipairs(self.Connections) do if not c.Disconnected then c.Callback(...) end end
    end
    return s
end
local function fixture()
    local f={Now=10,Resets=0,Moves=0,Char={},Hum={Health=100},Root={}}
    f.Heartbeat=signal(); f.Pad={Touched=signal()}
    f.Entry={Pad=f.Pad,Map={},Name="Test map",Voting=true,Votes=0}
    f.State={Running=true,Config={MapVoteRepeat=true}}
    installMapVoteRepeat({State=f.State,Clock=function() return f.Now end,Heartbeat=f.Heartbeat,Hold=.12,
        Connect=function(s,fn) return s:Connect(fn) end,Watch=function(s,fn) return s:Connect(fn) end,
        ReadPads=function() return f.Removed and {} or f.ReadOverride and f.ReadOverride() or {f.Entry} end,
        OwnTouch=function(hit) return hit==f.Root end,Blocked=function() return f.Blocked end,
        OnPad=function() return f.InPad==true end,
        Character=function() return f.Char,f.Hum,f.Root end,
        ApproachPad=function(root,pad) f.Moves+=1; f.LastApproach={Root=root,Pad=pad} end,
        Reset=function(hum,char) f.Resets+=1; f.ResetCharacter=char; if f.ResetError then error("reset") end; hum.Health=0 end})
    function f.Advance(dt) f.Now+=dt or .11; f.Heartbeat:Fire() end
    function f.Enable() local ok=f.State.SetMapVoteRepeat(true); f.Advance(); return ok end
    function f.Select() f.Pad.Touched:Fire(f.Root) end
    function f.FirstReset() f.Enable(); f.Entry.Votes+=1; f.Select(); f.Advance(.13) end
    function f.Spawn() f.Char={}; f.Hum={Health=100}; f.Root={}; f.Advance(.01) end
    return f
end

do
    local f=fixture()
    check(not f.State.Config.MapVoteRepeat,"repeated voting always starts off, including after reload")
    f.Enable(); f.Advance(5)
    check(f.Resets==0 and f.Moves==0,"switching it on never moves or respawns you")
    check(f.State.MapVote.Status:find("step on your map",1,true),"the status says what to do")
    f.Pad.Touched:Fire({}); f.Advance()
    check(f.Resets==0,"another player's touch cannot select your map")
    f.Select(); f.Advance(.05)
    check(f.Resets==0 and f.LastApproach.Pad==f.Pad,"you are held on the pad long enough for the server to see you")
    f.Advance(.08)
    check(f.Resets==1 and f.ResetCharacter==f.Char and f.State.MapVote.Phase=="Respawning","then your character respawns")
    f.Advance(.3); check(f.Resets==1,"the old character is never reset twice")
    f.Spawn(); check(f.LastApproach.Root==f.Root and f.Resets==1,"the new character goes straight to the same pad")
    f.Advance(.13); check(f.Resets==2,"and votes again")
end
do
    -- The real timing: voting is open for 15.0 s, a respawn takes 0.55 s.
    local f=fixture(); f.Enable(); f.InPad=true
    local opened,respawnAt,onPad,counted=f.Now,nil,0,nil
    while f.Now-opened<15 do
        f.Now+=1/60; local moves=f.Moves; f.Heartbeat:Fire()
        if f.Hum.Health<=0 then
            respawnAt=respawnAt or f.Now+.55
            if f.Now>=respawnAt then f.Char,f.Hum,f.Root={},{Health=100},{}; respawnAt=nil; onPad=0 end
        elseif f.Moves>moves then
            onPad+=1/60
            if onPad>=.1 and counted~=f.Char then counted=f.Char; f.Entry.Votes+=1 end
        end
    end
    check(f.Entry.Votes>=20 and f.State.MapVote.Votes==f.Entry.Votes,"one voting round gives at least 20 votes ("..f.Entry.Votes..")")
    check(f.Hum.Health>0,"you are alive again when voting closes")
    local resets=f.Resets; f.Entry.Voting=false; f.InPad=false; f.Advance(); f.Advance(3)
    check(f.Resets==resets and f.State.Config.MapVoteRepeat and f.State.MapVote.Status:find(f.Entry.Votes.." votes for Test map",1,true),
        "after voting it says how many votes counted and stays ready")
    f.Entry.Voting,f.Entry.Votes,f.Entry.Name=true,0,"Next map"; f.Advance(); f.InPad=true; f.Advance(); f.Advance(.13)
    check(f.Resets==resets+1,"the next vote works without switching it on again")
end
for _,reason in ipairs({"off","voting ended","maps changed","pad removed","unload"}) do
    local f=fixture(); f.FirstReset(); f.Spawn(); local resets=f.Resets
    if reason=="off" then f.State.SetMapVoteRepeat(false)
    elseif reason=="voting ended" then f.Entry.Voting=false
    elseif reason=="maps changed" then f.Entry.Map={}
    elseif reason=="pad removed" then f.Removed=true
    else f.State.DestroyMapVoteRepeat() end
    for _=1,20 do f.Advance() end
    check(f.Resets==resets,reason.." ends the respawns")
end
do
    local f=fixture(); f.FirstReset(); f.Advance(6.1)
    check(f.Resets==1 and not f.State.Config.MapVoteRepeat,"a respawn that never comes stops it")
    f=fixture(); f.Enable(); f.Entry.Voting=false; f.Select(); f.Advance(2); check(f.Resets==0,"closed pads cannot select a map")
    f=fixture(); f.Enable(); f.Entry.Map=nil; f.Select(); f.Advance(2); check(f.Resets==0,"pads without a map cannot select a map")
    f=fixture(); f.ResetError=true; f.FirstReset(); f.Advance(2)
    check(f.Resets==1 and not f.State.Config.MapVoteRepeat,"a failed respawn request stops it")
    f=fixture(); f.Enable(); f.State.Config.MapVoteRepeat=false; f.Advance(); f.Select(); f.Advance(2)
    check(f.Resets==0 and f.Pad.Touched.Connections[1].Disconnected,"switching it off directly removes the pad listeners")
    f=fixture(); f.FirstReset(); f.Spawn(); installEmergencyStop({State=f.State}); f.State.EmergencyStop(); f.Advance(2)
    check(f.Resets==1 and not f.State.Config.MapVoteRepeat,"emergency stop ends it")
    f=fixture(); f.Entry.Voting=false; f.Enable()
    check(f.State.MapVote.Status=="Waiting for map voting to open" and f.State.MapVote.ActivePads==0,"closed voting has its own message")
    f=fixture(); f.Blocked="you are in the round"; f.Enable(); f.Select(); f.InPad=true; f.Advance(2)
    check(f.Resets==0 and f.State.MapVote.Status:find("in the round",1,true),"it never respawns you during a round")
    f=fixture(); f.Removed=true; f.Enable(); check(f.State.MapVote.Status=="Waiting for the lobby","missing pads have their own message")
end

do
    local function node(kind,children,value)
        return {Value=value,FindFirstChild=function(_,name) return children and children[name] end,
            IsA=function(_,class) return kind==class end}
    end
    local icon=node("BasePart",{Map=node("ObjectValue",nil,{Name="Chosen map"}),
        Voting=node("BoolValue",nil,true),Votes=node("IntValue",nil,2)})
    local detector=node("BasePart")
    local lobby=node("Model",{VoteIcons=node("Model",{VotePad1=icon}),VotePads=node("Model",{Detector1=detector})})
    local entries=readMapVotePads(node("Workspace",{RegularLobby=lobby}))
    check(#entries==1 and entries[1].Pad==detector and entries[1].Pad~=icon,
        "shipped pad adapter selects actual Detector1, not its separate display icon")
    check(entries[1].Map.Name=="Chosen map" and entries[1].Voting and entries[1].Votes==2,
        "actual detector is paired with the same numbered display's server voting metadata")
    check(#readMapVotePads(node("Workspace",{RegularLobby=node("Model",{VoteIcons=node("Model",{VotePad1=icon})})}))==0,
        "display-only geometry cannot become a voting target")
    local label=node("TextLabel"); label.Text="House 2"
    local count=node("TextLabel"); count.Text="Votes: 2"
    local parts={MapName=label,Votes=count}
    local container=node("Frame",parts); container.Visible=true
    local guichildren={Container=container}
    local gui=node("SurfaceGui",guichildren); gui.Enabled=true
    local model=node("Model",{VoteInfoGui=gui,Pad=detector})
    local children={VoteIcons=node("Model",{VotePad1=icon}),VotePads=node("Model",{Detector1=detector}),VotePad1=model}
    local world=node("Workspace",{RegularLobby=node("Model",children)})
    icon:FindFirstChild("Map").Value=nil; icon:FindFirstChild("Voting").Value=false; icon:FindFirstChild("Votes").Value=0
    entries=readMapVotePads(world)
    check(entries[1].Voting and entries[1].Map=="House 2" and entries[1].Votes==2 and entries[1].Source=="VotingBoard",
        "live enabled board overrides legacy false/nil/zero fields observed in the real failure")
    local identity=entries[1].Map
    check(readMapVotePads(world)[1].Map==identity,"board map identity remains stable between adapter reads")
    gui.Enabled=false; icon:FindFirstChild("Voting").Value=true; icon:FindFirstChild("Map").Value={Name="Stale"}
    check(not readMapVotePads(world)[1].Voting,"disabled current board cannot fall back to stale legacy active flags")
    gui.Enabled=true; container.Visible=false
    check(not readMapVotePads(world)[1].Voting,"hidden voting container is not an active vote")
    container.Visible=true; parts.MapName=nil
    check(not readMapVotePads(world)[1].Voting,"partially loaded board never falls back to stale legacy metadata")
    guichildren.Container=nil
    check(not readMapVotePads(world)[1].Voting,"missing current board container waits without crashing or using stale values")
    guichildren.Container=container
    parts.MapName=label; count.Text="Waiting..."
    check(not readMapVotePads(world)[1].Voting,"unreadable current vote count cannot start a reset")
    count.Text="Votes: 2"; children.VoteIcons=nil; children.VotePads=nil
    check(readMapVotePads(world)[1].Pad==detector and readMapVotePads(world)[1].Voting,
        "current board and native Pad work even without legacy icon and detector folders")
    local f=fixture(); model=node("Model",{VoteInfoGui=gui,Pad=f.Pad}); f.Pad.IsA=function(_,class) return class=="BasePart" end
    world=node("Workspace",{RegularLobby=node("Model",{VotePad1=model})})
    f.ReadOverride=function() return readMapVotePads(world) end
    f.FirstReset()
    check(f.Resets==1 and f.State.MapVote.Detection=="Touch" and f.State.MapVote.MetadataSource=="VotingBoard",
        "shipped controller and board adapter start a reset after a genuine map-pad touch")
    count.Text="Votes: 3"; f.Spawn(); f.Advance(.13)
    check(f.Resets==2 and f.State.MapVote.Votes==2,"the board count shows how many votes were added")
    local breaks=0; local char={BreakJoints=function() breaks+=1 end}; local hum={Health=100,Parent=char}
    resetMapVoteCharacter(hum,char)
    check(hum.Health==0 and breaks==1,"reset adapter requests death and breaks the current character's joints")
    check(not pcall(resetMapVoteCharacter,{Parent={}},char) and breaks==1,"reset adapter rejects a replaced character")

    local currentPads={}
    local nestedChildren={}
    for i=1,3 do
        currentPads[i]=node("BasePart")
        nestedChildren["VotePad"..i]=node("Model",{VoteInfoGui=gui,Pad=currentPads[i]})
    end
    local currentLobby=node("Model",{VotePads=node("Model",nestedChildren)})
    world=node("Workspace",{Lobby=currentLobby})
    entries=readMapVotePads(world)
    check(#entries==3 and entries[1].Pad==currentPads[1] and entries[3].Pad==currentPads[3],
        "current Lobby/VotePads/VotePad1-3 uses each model's actual Pad")
    check(entries[1].Layout=="NestedVotePads" and entries[1].Source=="VotingBoard" and entries[1].Slot==1,
        "nested current boards retain slot and layout diagnostics")
    check(entries[2].Voting and entries[2].Map=="House 2" and entries[2].Votes==3,
        "nested boards provide map identity and count without VoteIcons or Detector objects")
    gui.Enabled=false
    entries=readMapVotePads(world)
    check(#entries==3 and not entries[1].Voting and not entries[3].Voting,
        "disabled current nested boards remain available but inactive")
    local legacy=node("Model",{VoteIcons=node("Model",{VotePad1=icon}),VotePads=node("Model",{Detector1=detector})})
    local both=node("Workspace",{Lobby=currentLobby,RegularLobby=legacy})
    entries=readMapVotePads(both)
    check(#entries==3 and not entries[1].Voting and entries[1].Pad==currentPads[1],
        "closed current lobby never falls back to stale active RegularLobby votes")
    gui.Enabled=true
    local loading=node("Workspace",{Lobby=node("Model",{VotePads=node("Model",{})}),RegularLobby=legacy})
    check(#readMapVotePads(loading)==0,"empty current container waits for loading instead of activating old-lobby metadata")
    local decorative=node("Workspace",{Lobby=node("Model",{}),RegularLobby=legacy})
    check(readMapVotePads(decorative)[1].Pad==detector,"legacy lobby is supported when the new lobby has no voting structure")
    nestedChildren.VotePad2=node("Model",{VoteInfoGui=gui})
    check(#readMapVotePads(world)==2,"board without a physical pad is not a target")
    nestedChildren.VotePad2=node("Model",{VoteInfoGui=gui,Pad=node("Model")})
    check(#readMapVotePads(world)==2,"non-part nested pad is rejected")
    local current=fixture()
    current.Pad.IsA=function(_,kind) return kind=="BasePart" end
    local currentWorld=node("Workspace",{Lobby=node("Model",{VotePads=node("Model",{
        VotePad1=node("Model",{Pad=current.Pad,VoteInfoGui=gui})})})})
    current.ReadOverride=function() return readMapVotePads(currentWorld) end
    current.FirstReset()
    check(current.Resets==1 and current.State.MapVote.Detection=="Touch",
        "current nested pad touch reaches the shipped controller's first reset")
    local snapshot=current.State.GetMapVoteSnapshot()
    check(snapshot.Pads==1 and snapshot.ActivePads==1 and snapshot.Layout=="NestedVotePads",
        "support report distinguishes available nested pads from active votes")
    current.State.StopMapVoteRepeat();current.Advance(2)
    check(current.Resets==1,"explicit Off still prevents further resets after a nested-layout selection")
end
print(passed.." voting assertions passed")
