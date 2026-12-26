local passed=0
local function check(ok,message) assert(ok,message); passed+=1 end
local mt={}
local function vector(x,y,z) return setmetatable({X=x,Y=y,Z=z},mt) end
mt.__add=function(a,b) return vector(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
mt.__sub=function(a,b) return vector(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
mt.__div=function(a,b) return vector(a.X/b,a.Y/b,a.Z/b) end
mt.__index=function(a,key) if key=="Magnitude" then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end end
local Vector3={new=vector}
local function node(name,class,parent)
    local n={Name=name,ClassName=class,Parent=parent,Children={},Attributes={}}
    if parent then table.insert(parent.Children,n) end
    function n:IsA(kind) return self.ClassName==kind end
    function n:FindFirstChild(name) for _,c in ipairs(self.Children) do if c.Name==name then return c end end end
    function n:FindFirstChildOfClass(kind) for _,c in ipairs(self.Children) do if c:IsA(kind) then return c end end end
    function n:GetChildren() return self.Children end
    function n:GetAttribute(key) return self.Attributes[key] end
    function n:IsDescendantOf(root)
        local p=self.Parent; while p do if p==root then return true end; p=p.Parent end; return false
    end
    function n:GetBoundingBox()
        if self.FailBounds then error("streaming unavailable") end
        self.BoundsCalls=(self.BoundsCalls or 0)+1
        local center=self.Center or vector(0,0,0)
        return {PointToObjectSpace=function(_,p) return p-center end},self.Size or vector(100,40,100)
    end
    return n
end
-- INSERT_CONTEXT
local function fixture(mode)
    local f={Now=0}
    local world=node("Workspace","Workspace"); world.Attributes.GameMode=mode or "Classic"
    local map=node("MapOne","Model",world)
    node("Spawns","Model",map); local base=node("Base","Model",map)
    local lobby=node("Lobby","Model",world); node("Spawns","Model",lobby); local lobbyBase=node("Base","Model",lobby)
    lobbyBase.Center=vector(1000,0,0)
    local own={Name="Own",UserId=1,Tools={}}; local enemy={Name="Other",UserId=2,Tools={}}
    for _,p in ipairs({own,enemy}) do
        p.Attributes={}
        function p:FindFirstChild(name) return nil end
        function p:GetAttribute(name) return self.Attributes[name] end
        p.Character=node(p.Name,"Model",world)
        node("Humanoid","Humanoid",p.Character).Health=100
        node("HumanoidRootPart","BasePart",p.Character).Position=vector(0,0,0)
    end
    local round={PlayerData={Own={Role="Sheriff"},Other={Role="Murderer"}}}
    local ctx=createGameContext({World=world,Round=round,Player=own,Players={GetPlayers=function() return {own,enemy} end},Clock=function() return f.Now end,ToolFor=function(p,kind) return p.Tools[kind] end})
    f.World,f.Map,f.Base,f.Lobby,f.Own,f.Other,f.Round,f.Context=world,map,base,lobby,own,enemy,round,ctx
    function f.Roles(a,b) round.PlayerData.Own={Role=a};round.PlayerData.Other={Role=b} end
    function f.Refresh() f.Now+=3.1 end
    return f,ctx
end
do
    local f,c=fixture()
    check(c.Contains(vector(0,0,0)) and c.Alive(f.Own),"classic Base map is active")
    check(not c.Contains(vector(1000,0,0)),"lobby rejected even when it contains a Base")
    check(#c.Maps()==1 and c.Maps()[1]==f.Map,"only round map is returned")
    for _=1,100 do c.Alive(f.Own) end
    check(f.Base.BoundsCalls==1,"hot-path role and alive checks reuse cached geometry")
    check(c.Target(f.Own,f.Other,"Gun") and not c.Target(f.Own,f.Own,"Gun"),"classic gun only selects another eligible player")
    check(f.Other.Tools.Knife==nil and c.Role(f.Other)=="Murderer"
        and c.Target(f.Own,f.Other,"Gun"),
        "replicated Murderer role can be targeted before knife is equipped")
    f.Roles("Sheriff","Innocent")
    check(not c.Target(f.Own,f.Other,"Gun"),"classic gun cannot target innocent players")
    f.Roles("Murderer","Innocent")
    check(c.Target(f.Own,f.Other,"Knife") and c.CanThrow(f.Own),"classic murderer retains knife assistance and throws")
    f.Roles("Murderer","Murderer")
    check(not c.Target(f.Own,f.Other,"Knife"),"same attacking role is excluded")
    f.Roles("Innocent","Murderer")
    f.Own.Tools.Gun={FindFirstChild=function(_,name)
        return name=="Shoot" and {IsA=function(_,kind) return kind=="RemoteEvent" end} or nil
    end}
    check(c.Role(f.Own)=="Hero" and c.Target(f.Own,f.Other,"Gun"),
        "a real dropped Sheriff's gun identifies Hero without relabeling innocent opponents")
    f.Own.Tools.Gun=nil;f.Own.Tools.Knife={}
    check(c.Role(f.Own)=="Innocent",
        "explicit innocent metadata is not spoofed merely by a knife prop")
    f.Round.PlayerData.Own=nil
    check(c.Role(f.Own)=="Murderer",
        "real knife ownership is a role fallback only when replicated metadata is missing")
    f.Round.PlayerData.Other={Dead=true,Role="Innocent"}
    check(c.Visible(f.Other) and not c.Alive(f.Other),"visual readiness does not inherit stale combat death flags")
    local root=f.Other.Character:FindFirstChild("HumanoidRootPart")
    root.Name="Head"
    check(c.Visible(f.Other) and not c.Alive(f.Other),"head-only temporary rig remains visible while combat still requires its canonical root")
end
do
    local f,c=fixture(); f.Base.Name="Map";f.Refresh()
    check(c.Contains(vector(0,0,0)),"Map geometry works without Base, matching observed Spaceship hierarchy")
    f.Map.Name="SeasonalArena";f.Base.Name="Geometry";f.Refresh()
    check(c.Contains(vector(0,0,0)),"Spawns-only model does not require a specific geometry child")
    f.Map:FindFirstChild("Spawns").Name="SpawnPoints";f.Refresh()
    check(c.InRound(f.Other),"SpawnPoints layout supported")
    local container=node("RoundContainer","Folder",f.World)
    f.Map.Parent=container;f.World.Children={f.Lobby,f.Own.Character,f.Other.Character,container};container.Children={f.Map};f.Refresh()
    check(c.Maps()[1]==f.Map and c.Alive(f.Other),"nested round map is discovered")
    f.Map.Parent=nil
    check(not c.Contains(vector(0,0,0)),"removed map stops qualifying before the scan interval")
    f.Refresh(); check(#c.Maps()==0,"removed map cache is pruned")
end
do
    local f,c=fixture()
    f.Base.FailBounds=true
    check(not c.Alive(f.Own),"unreadable map geometry refuses round qualification")
    f.Base.FailBounds=false;f.Refresh()
    check(c.Alive(f.Own),"streamed geometry recovers")
    f.Base.Size=vector(0,0,0);f.Refresh()
    check(not c.Contains(vector(0,0,0)),"empty streamed map cannot create a usable box")
    check(not c.Contains(vector(0/0,0,0)) and not c.Contains(vector(math.huge,0,0)),"nonfinite points rejected")
end
for _,case in ipairs({
    {"Infection","Survivor","Zombie","Gun",true},
    {"Infection","Survivor","Survivor","Gun",false},
    {"Infection","Zombie","Survivor","Knife",true},
    {"Infection","Zombie","Zombie","Knife",false},
    {"Infection","Zombie","Survivor","Gun",false},
    {"Infection","Survivor","Zombie","Knife",false},
    {"FreezeTag","Freezer","Runner","Gun",true},
    {"FreezeTag","Freezer","Runner","Knife",true},
    {"FreezeTag","Freezer","Freezer","Gun",false},
    {"FreezeTag","Freezer","Freezer","Knife",false},
    {"FreezeTag","Runner","Freezer","Gun",false},
    {"FreezeTag","Runner","Freezer","Knife",false},
}) do
    local f,c=fixture(case[1]); f.Roles(case[2],case[3])
    check(c.Target(f.Own,f.Other,case[4])==case[5],table.concat({case[1],case[2],case[3],case[4]}," / "))
end
do
    local f,c=fixture("Infection");f.Roles("Survivor","Survivor")
    f.Other.Character.Attributes.Zombie=true
    check(c.Role(f.Other)=="Zombie" and c.Target(f.Own,f.Other,"Gun"),"replicated conversion overrides previous Survivor role")
    f.Own.Character.Attributes.Zombie=true
    check(not c.Target(f.Own,f.Other,"Gun") and not c.Target(f.Own,f.Other,"Knife"),"conversion immediately rejects the new teammate")
    f.Other.Character.Attributes.Zombie=false
    check(c.Target(f.Own,f.Other,"Knife"),"converted local zombie selects survivors")
    check(not c.CanThrow(f.Own),"zombie throws remain blocked like native KnifeClient")
    f.Roles("Zombie","Survivor");f.Own.Tools.Knife={}
    check(c.Role(f.Own)=="Zombie","holding knife does not relabel an event role")
    f.Round.PlayerData.Own=nil;f.Own.Character.Attributes.Zombie=false;f.Own.Tools.Gun={}
    check(c.Role(f.Own)=="Survivor","missing Infection row can use observed owned gun fallback")
end
do
    local f,c=fixture("FreezeTag");f.Roles("Freezer","Runner")
    f.Round.PlayerData.Other.Frozen=true
    check(c.Alive(f.Other) and c.Frozen(f.Other) and not c.Target(f.Own,f.Other,"Gun"),"frozen runner stays visible but is not a new attack target")
    f.Round.PlayerData.Other.Frozen=false;f.Other.Character.Attributes.Frozen=true
    check(not c.Target(f.Own,f.Other,"Knife"),"replicated frozen state also cancels targeting")
    f.Own.Character.Attributes.Frozen=true
    check(not c.CanUse(f.Own,"Gun"),"frozen local player cannot automate a weapon")
    f.Own.Character.Attributes.Frozen=false
    check(c.CanThrow(f.Own),"freezer may use a normally supported owned knife throw")
end
do
    local f,c=fixture()
    f.Round.PlayerData.Other.Dead=true
    check(not c.Alive(f.Other) and not c.Target(f.Own,f.Other,"Gun"),"round death metadata rejects a healthy-looking corpse")
    f.Round.PlayerData.Other={Killed=true,Role="Murderer"}
    check(not c.Alive(f.Other),"Killed metadata respected")
    f.Round.PlayerData.Other=nil
    check(c.Alive(f.Other),"living in-map character can render while role data arrives")
    check(c.Role(f.Other)=="Unknown" and not c.Target(f.Own,f.Other,"Gun"),"missing role cannot make an unknown player a gun target")
    f.Other.Character:FindFirstChild("HumanoidRootPart").Position=vector(1000,0,0)
    check(not c.Alive(f.Other),"healthy lobby character does not become a combat target")
    f.Round.PlayerData.Other={Role="Murderer"}
    check(c.Alive(f.Other) and c.Target(f.Own,f.Other,"Gun"),"a Murderer standing outside the map is still a gun target")
    check(not c.InRound(f.Other) and c.Visible(f.Other),"and is shown, although they are not inside the map")
    f.Round.PlayerData.Other.Dead=true
    check(not c.Alive(f.Other),"someone who died this round is not a target in the lobby")
    f.Round.PlayerData.Other={Role="Murderer"}
    f.Own.Character:FindFirstChild("HumanoidRootPart").Position=vector(1000,0,0);f.Now+=.3
    check(not c.Alive(f.Other),"with nobody inside the map, last round's roles do not count")
    f.Own.Character:FindFirstChild("HumanoidRootPart").Position=vector(0,0,0);f.Now+=.3
    check(c.Alive(f.Other),"a new round counts again")
    f.Round.PlayerData.Other=nil
    f.Other.Character:FindFirstChild("HumanoidRootPart").Position=vector(0,0,0)
    f.Other.Character:FindFirstChildOfClass("Humanoid").Health=0
    check(not c.Alive(f.Other),"native death respected without a row")
end
do
    local f,c=fixture("Infection");f.Roles("Survivor","Zombie")
    check(c.Target(f.Own,f.Other,"Gun"),"setup infection target")
    check(c.ResolveRole("Murderer")=="Zombie" and c.ResolveRole("Sheriff")=="Survivor","role action groups resolve infection teams")
    check(c.ResolveRole("Opponent")=="Zombie","survivor opponent group is zombies")
    f.World.Attributes.GameMode="FreezeTag";f.Roles("Runner","Freezer")
    check(not c.CanUse(f.Own,"Gun") and not c.Target(f.Own,f.Other,"Gun"),"mode change immediately invalidates old gun policy")
    check(c.Threat(f.Own,f.Other),"runner threat is a freezer")
    check(c.ResolveRole("Murderer")=="Freezer" and c.ResolveRole("Sheriff")=="Runner","role action groups resolve freeze teams")
    f.World.Attributes.GameMode="OtherMode";f.Roles("private-text","Murderer")
    check(not c.CanUse(f.Own,"Gun") and not c.Target(f.Own,f.Other,"Knife"),"unknown mode cannot inherit classic attack rules")
    check(c.ResolveRole("Opponent")==nil,"unknown modes do not inherit role-action targets")
    local snapshot=c.Snapshot()
    check(snapshot.Mode=="Unknown" and snapshot.Role=="Unknown" and not snapshot.Supported and not snapshot.Token and not snapshot.Players,"diagnostics are bounded and omit arbitrary names/role text")
    f.World.Attributes.GameMode="Classic";f.Roles("Hero","Murderer")
    snapshot=c.Snapshot()
    check(snapshot.Supported and snapshot.Role=="Hero" and snapshot.Maps==1 and snapshot.PlayerRows==2,"supported diagnostics expose mode and aggregate readiness")
    snapshot.Mode="changed";check(c.Mode()=="Classic","snapshot cannot mutate runtime")
    f.Round.PlayerData={[1]={Role="Sheriff"},["2"]={Role="Murderer"}}
    check(c.Role(f.Own)=="Sheriff" and c.Role(f.Other)=="Murderer","numeric and string user ID row keys supported")
    f.Round.PlayerData=false
    check(c.Role(f.Own)=="Unknown","malformed role table handled without errors")
end
do
    -- Limited-time modes: GameMode stays "Classic", the map carries the name and team maps have no "Spawns".
    local f,c=fixture(); f.Roles("Blue Team","Red Team")
    f.Map:FindFirstChild("Spawns").Name="Blue TeamSpawns"; local red=node("Red TeamSpawns","Folder",f.Map)
    local custom=node("CustomGameMode","StringValue",f.Map); custom.Value="SnowballFight"; f.Refresh()
    f.Own.Tools.Knife,f.Other.Tools.Knife={},{}
    check(c.Mode()=="SnowballFight" and c.InRound(f.Own) and c.Alive(f.Other),"the snowball map counts as a round")
    check(c.Role(f.Own)=="Blue Team" and c.Role(f.Other)=="Red Team","holding a knife there does not make anybody the Murderer")
    check(c.Target(f.Own,f.Other,"Knife") and c.CanThrow(f.Own) and c.Threat(f.Own,f.Other),"the other team can be attacked and is a threat")
    check(not c.CanUse(f.Own,"Gun"),"a weapon you do not have stays unusable")
    check(c.SpawnsOf(f.Map).Name=="Blue TeamSpawns","your own team's spawns are used"); f.Roles("Red Team","Red Team")
    check(c.SpawnsOf(f.Map)==red and not c.Target(f.Own,f.Other,"Knife") and not c.Threat(f.Own,f.Other),"teammates are never targets")
    f.Roles("Red Team","Spectator"); check(not c.Target(f.Own,f.Other,"Knife"),"spectators are never targets")
    f.Roles("Red Team","Blue Team"); check(c.ResolveRole("Opponent")=="Blue Team","the opponent group is the other team")
    local snapshot=c.Snapshot(); check(snapshot.Supported and snapshot.Mode=="SnowballFight" and snapshot.Role=="Red Team","support details name the mode")
    custom.Value="ToyShop"; f.Refresh(); f.Roles("Murderer","Innocent"); f.Other.Tools.Knife=nil
    check(c.Mode()=="ToyShop" and c.Target(f.Own,f.Other,"Knife"),"the Toy Shop murderer can attack innocents")
    f.Roles("Innocent","Murderer"); f.Own.Tools.Knife=nil
    check(c.Threat(f.Own,f.Other) and not c.CanUse(f.Own,"Knife"),"Toy Shop innocents are warned about the murderer")
    f.Roles("Sheriff","Murderer"); f.Own.Tools.Gun={}; check(c.Target(f.Own,f.Other,"Gun"),"a gun there aims at the murderer")
    custom.Value="NextYearMode"; f.Refresh(); f.Roles("Red Team","Blue Team"); f.Own.Tools.Knife={}
    check(c.Snapshot().Supported and c.Target(f.Own,f.Other,"Knife"),"a new team mode works from the roles alone")
    f.Roles("Murderer","Innocent"); check(c.Target(f.Own,f.Other,"Knife"),"and so does a new murderer mode")
    f.Roles("Elf","Reindeer"); check(not c.Snapshot().Supported and not c.CanUse(f.Own,"Knife"),"roles that mean nothing yet are not guessed")
    custom.Parent.Name="ToyShop"; custom.Name="Unused"; f.Refresh(); f.Roles("Sheriff","Murderer")
    check(c.Mode()=="Classic" and c.Target(f.Own,f.Other,"Gun"),"the same Toy Store map without the mode value is a normal round")
end
local Color3={fromRGB=function(r,g,b) return {r,g,b} end}
-- INSERT_COLORS
local function roleFor(p) return p.Role end
local State,workspace,player={},nil,nil
-- INSERT_VISUAL_ROLE
do
    -- ESP in a team round: the enemy team only, however far away and also before anybody draws a knife.
    local f,c=fixture(); State.GameContext,workspace,player=c,f.World,f.Own
    f.Roles("Murderer","Innocent")
    check(not c.TeamRound() and not c.Teammate(f.Own,f.Other) and visualCharacterReady(f.Other),"a normal round has no teams")
    f.Roles("Innocent","Innocent"); check(visualCharacterReady(f.Other),"and innocents still see each other")
    f.Roles("Red Team","Blue Team")
    local custom=node("CustomGameMode","StringValue",f.Map); custom.Value="SnowballFight"; f.Refresh()
    check(c.TeamRound() and not c.Teammate(f.Own,f.Other) and visualCharacterReady(f.Other),"the enemy team is shown")
    f.Roles("Red Team","Red Team"); check(c.Teammate(f.Own,f.Other) and not visualCharacterReady(f.Other),"your own team is not")
    f.Roles("Spectator","Red Team"); check(not c.Teammate(f.Own,f.Other) and visualCharacterReady(f.Other),"without a team you see both")
    custom.Value="NextYearMode"; f.Refresh(); f.Roles("Red Team","Blue Team"); check(c.TeamRound(),"a new team mode is recognised")
    custom.Value="ToyShop"; f.Refresh(); f.Roles("Murderer","Innocent"); check(not c.TeamRound(),"Toy Shop is not a team round")
end
for _,role in ipairs({"Zombie","Survivor","Freezer","Runner","Murderer","Sheriff","Hero","Innocent","Red Team","Blue Team"}) do
    check(visualRoleFor({Role=role})==role and colors[role]~=nil,"ESP retains role and color: "..role)
end
check(visualRoleFor({Role="unrecognized"})=="Unknown","unknown ESP stays neutral")
-- INSERT_TACTICAL
do
    local policy=createTacticalPolicy()
    local own={Active=true,Mode="Infection",Role="Zombie",Position=vector(0,0,0),Players={},Destinations={}}
    local ally={Id=1,Name="ally",Role="Zombie",Position=vector(2,0,0),Enemy=false}
    local enemy={Id=2,Name="enemy",Role="Survivor",Position=vector(20,0,0),Enemy=true,Visible=true}
    own.Players={ally,enemy}
    local decision=policy.Decide(own)
    check(decision.Target==enemy and decision.Goal==enemy.Position,"event guidance approaches an opponent and skips a closer ally")
    enemy.Position=vector(4,0,0);decision=policy.Decide(own)
    check(decision.Goal==nil and decision.Instruction:find("Stab",1,true),"nearby zombie guidance does not suggest throwing")
    own.Role="Survivor";own.Weapon="Gun";own.Enabled=true;enemy.Role="Zombie";enemy.Position=vector(20,0,0)
    decision=policy.Decide(own)
    check(decision.Target==enemy and decision.Instruction:find("aim",1,true),"survivor guidance uses visible zombie target")
    own.Mode="FreezeTag";own.Role="Runner";enemy.Role="Freezer";enemy.Enemy=false;enemy.Threat=true
    own.Destinations={{Name="clear",Position=vector(-40,0,0)}}
    decision=policy.Decide(own)
    check(decision.Kind=="Retreat" and decision.DestinationName=="clear","runner guidance chooses a destination farther from the freezer")
    own.Frozen=true
    check(policy.Decide(own).Instruction:find("Frozen",1,true),"frozen runner guidance waits for a teammate")
    own.Frozen=false;own.Mode="unsupported"
    check(policy.Decide(own).Goal==nil,"unknown-mode guidance cannot plan a classic route")
end
-- INSERT_LEARNED_POLICY
do
    local marker={Instruction="event rule"}
    local state={Config={LearnedSheriffGuide=true}}
    local model={Metadata={},Infer=function() error("event must not invoke Classic actor") end}
    local policy=createLearnedPolicy({State=state,Model=model,BasePolicy={Decide=function() return marker end,RouteAllowed=function() return true end}})
    check(policy.Decide({Active=true,Mode="Infection",Role="Sheriff"})==marker
        and state.LearnedSheriff.Reason=="Event mode uses rule guidance","event modes use rule guidance without invoking the Classic trained actor")
end
local function nativeVisualFixture(layout)
    local f=fixture()
    local workspace,player=f.World,f.Own
    local State={Config={ESP=true,CleanVisuals=false},Visuals={},GameContext=f.Context,
        IsGhostMurderer=function() return false end}
    f.State=State; f.Roster={f.Own,f.Other};f.Created=0
    workspace.CurrentCamera={CFrame={Position=vector(0,0,0)}}
    for _,p in ipairs(f.Roster) do
        for _,name in ipairs({"Head","UpperTorso"}) do
            local part=node(name,"BasePart",p.Character)
            part.Position=vector(0,0,0);part.Size=vector(2,2,1);part.Transparency=0;part.LocalTransparencyModifier=0
        end
        local root=p.Character:FindFirstChild("HumanoidRootPart");root.Size=vector(2,2,1);root.Transparency=1
        p.Character:FindFirstChildOfClass("Humanoid").HipHeight=2
    end
    if layout=="Map" then f.Map.Name="Spaceship";f.Base.Name="Map"
    elseif layout=="SpawnsOnly" then f.Map.Name="HalloweenArena";f.Base.Name="UnspecifiedGeometry"
    elseif layout=="Nested" then
        f.Map.Name="ArbitrarySeasonalName"
        local folder=node("RoundContainer","Folder",workspace)
        f.Map.Parent=folder;folder.Children={f.Map}
        workspace.Children={f.Lobby,f.Own.Character,f.Other.Character,folder}
    else f.Map.Name="MilBase" end
    local Players={GetPlayers=function() return f.Roster end,PlayerRemoving={}}
    local function connect(_,callback) f.RemovePlayer=callback end
    local function alive(p) return f.Context.Alive(p) end
    local function roleFor(p) return f.Context.Role(p) end
    local Enum={HighlightDepthMode={AlwaysOnTop="AlwaysOnTop"},FontWeight={SemiBold="SemiBold"}}
    local Font={new=function() return {} end}
    local UDim2={fromOffset=function(x,y) return {X=x,Y=y} end,fromScale=function(x,y) return {X=x,Y=y} end}
    local Instance={new=function(class)
        f.Created+=1
        local instance=node("",class)
        instance.Enabled=true
        function instance:Destroy() self.Parent=nil;self.Destroyed=true end
        return instance
    end}
    local hitPartNames={Gun={"Head","UpperTorso"}}
    local function hiddenBodyPart(part) return part.Transparency>=.95 or part.LocalTransparencyModifier>=.95 end
    -- INSERT_ESP_RUNTIME
    f.Update=updateESP;f.Colors=colors
    return f
end
for _,layout in ipairs({"Base","Map","SpawnsOnly","Nested"}) do
    local f=nativeVisualFixture(layout);f.Update()
    local visual=f.State.Visuals[f.Other]
    check(visual and visual.Highlight.Enabled and visual.Label.Enabled and visual.Highlight.Adornee==f.Other.Character,
        "shipped ESP creates attached visible objects on layout "..layout)
    local snapshot=f.State.GetESPSnapshot()
    check(snapshot.Maps==1 and snapshot.Eligible==1 and snapshot.Drawn==1 and snapshot.ViewerInMap,
        "ESP diagnostic counts match actual adornments on "..layout)
end
do
    local f=nativeVisualFixture();f.Update();local original=f.State.Visuals[f.Other]
    local created=f.Created;f.Update()
    check(f.Created==created and f.State.Visuals[f.Other]==original,"unchanged ESP reuses its highlight and label")
    f.State.Config.ESP=false;f.Update()
    check(f.State.Visuals[f.Other]==nil and original.Highlight.Destroyed and original.Label.Destroyed,"ESP off removes native adornments")
    f.State.Config.ESP=true;f.Update()
    check(f.State.GetESPSnapshot().Drawn==1,"ESP re-enables cleanly")
    f.State.StreamerActive=true;f.Update()
    check(f.State.GetESPSnapshot().Drawn==0,"streamer mode suppresses native role adornments")
    f.State.StreamerActive=false;f.Update()
    f.Own.Character:FindFirstChild("HumanoidRootPart").Position=vector(1000,0,0)
    check(f.State.GetESPSnapshot().ViewerInMap and f.State.GetESPSnapshot().Drawn==1,"spectator camera in a map keeps ESP while own rig is in the lobby")
    f.World.CurrentCamera.CFrame.Position=vector(1000,0,0);f.Update()
    check(f.State.GetESPSnapshot().Drawn==1,"a running round is shown from the lobby and from far away too")
    f.Other.Character:FindFirstChild("HumanoidRootPart").Position=vector(1000,0,0);f.Now=(f.Now or 0)+3.1;f.Update()
    check(f.State.GetESPSnapshot().Drawn==0,"with nobody inside the map there is no round to show")
    f.Other.Character:FindFirstChild("HumanoidRootPart").Position=vector(0,0,0);f.Now+=3.1;f.Update()
    f.World.CurrentCamera.CFrame.Position=vector(0,0,0);f.Update()
    f.Map.Parent=nil;f.Update()
    check(f.State.GetESPSnapshot().Drawn==0,"removed map immediately clears native role adornments")
end
do
    local f=nativeVisualFixture("Map");f.Update()
    local char=f.Other.Character
    local head=char:FindFirstChild("Head")
    local torso=char:FindFirstChild("UpperTorso")
    local root=char:FindFirstChild("HumanoidRootPart")
    local v=f.State.Visuals[f.Other]
    check(v and not v.Hidden and not v.HiddenRootBox,"visible rig has no fake invisibility outline")
    head.Transparency=1;torso.Transparency=1;f.Update()
    v=f.State.Visuals[f.Other]
    check(v.Hidden and v.HiddenRootBox and v.HiddenRootBox.Adornee==root
        and v.HiddenRootBox.AlwaysOnTop and v.HiddenRootBox.Visible,
        "fully transparent Ghost rig gets a visible root outline independent of body Highlight")
    check(v.HiddenRootBox.Color3==f.Colors.Murderer and v.Label.Enabled and v.Text.Text:find("invisible",1,true),
        "Ghost outline retains Murderer color and the always-on-top player name")
    local outlined=v.HiddenRootBox
    f.Update()
    check(v.HiddenRootBox==outlined,"unchanged invisible rig does not create duplicate root outlines")
    head.Transparency=0;torso.Transparency=0
    head.LocalTransparencyModifier=1;torso.LocalTransparencyModifier=1
    f.Update()
    check(v.Hidden and v.HiddenRootBox==outlined,"local-only invisible body still gets root outline")
    head.LocalTransparencyModifier=0;torso.LocalTransparencyModifier=0;f.Update()
    check(not v.Hidden and v.HiddenRootBox==nil and outlined.Destroyed,
        "outline is removed immediately when Ghost transparency ends")
    head.Transparency=1;torso.Transparency=1;f.Update()
    local last=v.HiddenRootBox
    f.State.Config.ESP=false;f.Update()
    check(f.State.Visuals[f.Other]==nil and last.Destroyed,
        "disabling ESP destroys the invisible outline without leaving artifacts")
    f.State.Config.ESP=true;f.Update()
    last=f.State.Visuals[f.Other].HiddenRootBox
    f.State.StreamerActive=true;f.Update()
    check(last.Destroyed and f.State.GetESPSnapshot().Drawn==0,
        "streamer mode removes invisible outlines as well as normal labels")
end
do
    local f=nativeVisualFixture("Map")
    for _,case in ipairs({{"Infection","Survivor","Zombie"},{"Infection","Zombie","Survivor"},{"FreezeTag","Runner","Freezer"},{"FreezeTag","Freezer","Runner"}}) do
        f.World.Attributes.GameMode=case[1];f.Roles(case[2],case[3]);f.Update()
        local visual=f.State.Visuals[f.Other]
        check(visual.Highlight.FillColor==f.Colors[case[3]] and visual.Text.Text:find(case[3],1,true),"native role color and label update for "..case[3])
    end
    f.Round.PlayerData.Other.Frozen=true;f.Round.PlayerData.Other.Dead=true;f.Update()
    check(f.State.Visuals[f.Other]~=nil and f.State.Visuals[f.Other].Text.Text:find("frozen",1,true),"living frozen rig stays labelled even when combat metadata excludes it")
    local root=f.Other.Character:FindFirstChild("HumanoidRootPart");root.Name="AlternateRoot";f.Update()
    check(f.State.Visuals[f.Other]~=nil and not f.Context.Alive(f.Other),"ESP head fallback does not make incomplete rigs valid aim targets")
    f.Other.Character:FindFirstChildOfClass("Humanoid").Health=0;f.Update()
    check(f.State.Visuals[f.Other]==nil,"native humanoid death still clears ESP")
end
do
    local now,warnings=0,0
    local guard=createFeatureGuard({Clock=function() return now end,Warn=function() warnings+=1 end})
    local failed=guard.Run("Weapons",function() error("private diagnostic") end)
    local rendered=0;local ok=guard.Run("PlayerESP",function() rendered+=1 end)
    check(not failed and ok and rendered==1,"weapon update failure does not prevent a separate ESP update")
    guard.Run("Weapons",function() error("private diagnostic") end)
    check(warnings==1,"repeated update failures do not flood the console")
    local snapshot=guard.Snapshot()
    check(not snapshot.Weapons.OK and snapshot.Weapons.Errors==2 and snapshot.Weapons.Consecutive==2 and snapshot.PlayerESP.OK,"health snapshot distinguishes failing and healthy updates")
    check(snapshot.Weapons.Error==nil and guard.GetError("Weapons"):find("private diagnostic",1,true),"public health omits raw error text while local diagnosis retains it")
    snapshot.Weapons.Errors=999
    check(guard.Snapshot().Weapons.Errors==2,"health snapshots are independent")
    now=11;guard.Run("Weapons",function() error("private diagnostic") end)
    check(warnings==2,"persistent errors can be reported again after the warning interval")
    guard.Run("Weapons",function() end)
    check(guard.Snapshot().Weapons.OK and guard.Snapshot().Weapons.Consecutive==0 and guard.GetError("Weapons")==nil,"successful retry clears the active failure without resetting history")
end
print(string.format("%d game-mode assertions passed",passed))
