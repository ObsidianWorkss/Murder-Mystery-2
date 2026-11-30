local passed=0
local function check(value,message)
    assert(value,message)
    passed+=1
    print("PASS: "..message)
end
local Vector3={}
local vectorMeta={}
local function vec(x,y,z)
    return setmetatable({X=x,Y=y or 0,Z=z or 0},vectorMeta)
end
vectorMeta.__add=function(a,b) return vec(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end
vectorMeta.__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
vectorMeta.__mul=function(a,b)
    if type(a)=="number" then return vec(a*b.X,a*b.Y,a*b.Z) end
    return vec(a.X*b,a.Y*b,a.Z*b)
end
vectorMeta.__index=function(v,k)
    if k=="Magnitude" then return math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z) end
    if k=="Unit" then local m=math.sqrt(v.X*v.X+v.Y*v.Y+v.Z*v.Z);return m>0 and vec(v.X/m,v.Y/m,v.Z/m) or vec(0) end
end
Vector3.zero=vec(0)
Vector3.new=vec
local Enum={UserInputType={Keyboard="Keyboard"},KeyCode={
    F5="F5",Zero="Zero",KeypadZero="KeypadZero",
    Nine="Nine",KeypadNine="KeypadNine",F6="F6"}}
-- INSERT_SPOT_SHUTTLE
local function fixture(restored,previousMode)
    local State={Running=true}
    local now=10
    local scope="Map A"
    local blockedMode
    local blockedDestination=false
    local blockedPath=false
    local blockedDuringFlight=false
    local headroom=nil
    local allowedSide=nil
    local simulatePhysics=false
    local safeCalls,moveCalls,markerUpdates,markerCount,teleports=0,0,0,0,0
    local markerMode
    local routeChecks,segmentChecks=0,0
    local char={}
    local hum={Health=100}
    local root={Position=vec(0,10,0),CFrame={Position=vec(0,10,0)},Anchored=false,
        AssemblyLinearVelocity=vec(0),AssemblyAngularVelocity=vec(0),Parent=char}
    local listeners={}
    local inputSignal,heartbeatSignal,removingSignal={},{},{}
    local notifications={}
    installSpotShuttle({State=State,Clock=function() return now end,
        Input=inputSignal,Heartbeat=heartbeatSignal,CharacterRemoving=removingSignal,
        RestorePoints=restored,
        RestoreMode=previousMode,
        Character=function() return char,hum,root end,
        Scope=function() return scope end,
        Blocked=function() return blockedMode end,
        IsSafe=function() safeCalls+=1;return not blockedDestination end,
        RouteClear=function(_,from,to,height,bend,pointAt)
            routeChecks+=1
            assert(pointAt(from,to,0,height,bend).X==from.X)
            return not blockedPath and (not headroom or height<=headroom)
                and (allowedSide==nil or (allowedSide=="left" and bend>0)
                    or (allowedSide=="right" and bend<0))
        end,
        SegmentClear=function() segmentChecks+=1;return not blockedDuringFlight end,
        PositionFrame=function(point) return {Position=point} end,
        UpdateMarkers=function(points,mode) markerUpdates+=1;markerCount=#points;markerMode=mode end,
        MoveTo=function(_,currentRoot,frame,velocity)
            moveCalls+=1
            if not simulatePhysics or velocity.Magnitude<=.01 then
                currentRoot.Position=frame.Position
                currentRoot.CFrame=frame
            end
            currentRoot.AssemblyLinearVelocity=velocity
            return true
        end,
        TeleportTo=function(_,currentRoot,frame)
            teleports+=1
            currentRoot.Position=frame.Position
            currentRoot.CFrame=frame
            currentRoot.AssemblyLinearVelocity=Vector3.zero
            currentRoot.AssemblyAngularVelocity=Vector3.zero
            return true
        end,
        Connect=function(signal,callback) listeners[signal]=callback end,
        InputBlocked=function() return blockedMode~=nil end,
        Notify=function(message,tone) table.insert(notifications,{message,tone}) end})
    local f={State=State,Shuttle=State.SpotShuttle,Root=root,Hum=hum,Char=char}
    function f.Position(x,y,z)
        root.Position=vec(x,y or 10,z)
        root.CFrame={Position=root.Position}
    end
    function f.Press(key,processed,inputType)
        return listeners[inputSignal]({KeyCode=Enum.KeyCode[key],UserInputType=inputType or Enum.UserInputType.Keyboard},processed)
    end
    function f.Step(dt)
        if simulatePhysics then
            root.Position=root.Position+root.AssemblyLinearVelocity*dt
            root.CFrame={Position=root.Position}
        end
        now+=dt
        listeners[heartbeatSignal]()
    end
    function f.Remove()
        listeners[removingSignal]()
    end
    function f.Scope(nextScope) scope=nextScope end
    function f.Block(reason) blockedMode=reason end
    function f.Obstruct(value) blockedDestination=value end
    function f.PhysicsMode(value) simulatePhysics=value end
    function f.ObstructRoute(value) blockedPath=value end
    function f.ObstructFlight(value) blockedDuringFlight=value end
    function f.Headroom(value) headroom=value end
    function f.OnlySide(value) allowedSide=value end
    function f.RouteChecks() return routeChecks end
    function f.SegmentChecks() return segmentChecks end
    function f.SafeCalls() return safeCalls end
    function f.Moves() return moveCalls end
    function f.Teleports() return teleports end
    function f.Markers() return markerCount,markerUpdates end
    function f.MarkerMode() return markerMode end
    function f.Notifications() return notifications end
    return f
end
do
    local old={{Frame={Position=vec(0,10,0)},Scope="Map A"},
        {Frame={Position=vec(18,10,0)},Scope="Map A"}}
    local f=fixture(old)
    check(f.State.GetSpotShuttleSnapshot().Ready and not f.Shuttle.Active
        and f.Shuttle.Status:find("restored",1,true)~=nil,
        "same-map saved launch spots survive script reloading but are left disarmed")
    check(f.Markers()==2 and f.Moves()==0,
        "restored launch pads are visible without moving the player")
    old[2].Scope="Map B"
    local rejected=fixture(old)
    check(not rejected.State.GetSpotShuttleSnapshot().Ready and rejected.Markers()==0,
        "old launch spots from a different map are not restored after reload")
    local restoredTP=fixture({old[1],{Frame={Position=vec(18,10,0)},Scope="Map A"}},"TP")
    check(restoredTP.State.GetSpotShuttleSnapshot().Mode=="TP"
        and restoredTP.State.GetSpotShuttleSnapshot().Ready
        and not restoredTP.Shuttle.Active and restoredTP.MarkerMode()=="TP",
        "TP mode and saved A/B coordinates persist across safe same-map reload without activating")
end
do
    local f=fixture()
    check(f.State.GetSpotShuttleSnapshot().Mode=="Fling",
        "existing users retain Fling mode as the default")
    check(not f.State.SetSpotShuttleMode("Unknown")
        and f.Shuttle.Mode=="Fling",
        "invalid movement mode cannot change the selected mode")
    check(f.Press("Nine",true)==nil and f.Shuttle.Mode=="Fling",
        "processed 9 key presses are ignored")
    f.Block("Typing")
    check(f.Press("Nine")==nil and f.Shuttle.Mode=="Fling",
        "9 never changes modes while a text field or menu is active")
    f.Block()
    local modeMessage=f.Press("Nine")
    check(modeMessage=="TP mode selected. Press 0 to arm."
        and f.State.GetSpotShuttleSnapshot().Mode=="TP",
        "9 switches directly to TP mode and explains how to activate it")
    check(f.Press("Nine")=="Fling mode selected. Press 0 to arm."
        and f.State.GetSpotShuttleSnapshot().Mode=="Fling",
        "pressing 9 again switches straight back to the curved launch")
    check(f.Press("KeypadNine"):find("TP mode selected",1,true)~=nil
        and f.Shuttle.Mode=="TP",
        "numeric keypad 9 also selects the next movement mode")
    check(f.Press("KeypadNine"):find("Fling mode selected",1,true)~=nil
        and f.Shuttle.Mode=="Fling",
        "numeric keypad 9 cycles back to Fling without changing the saved spots")
    check(f.Press("F6")==nil and f.Shuttle.Mode=="Fling",
        "mode key does not interfere with other gameplay keybinds")
end
do
    local f=fixture()
    f.Press("F5")
    f.Position(20)
    f.Press("F5")
    check(f.MarkerMode()=="Fling","saved pads initially use fling-mode appearance")
    f.Press("Nine")
    check(f.MarkerMode()=="TP" and f.Markers()==2
        and f.State.GetSpotShuttleSnapshot().Ready,
        "changing modes relabels both portal pads but never erases either saved position")
    f.Press("KeypadZero")
    local sameOK,sameMessage=f.State.SetSpotShuttleMode("TP")
    check(sameOK and sameMessage=="TP mode already armed. Press 0 to stop."
        and f.Shuttle.Active and f.Shuttle.Mode=="TP",
        "selecting the already armed mode does not unintentionally stop the portal")
    f.Step(0)
    check(f.Teleports()==0 and not f.Shuttle.Flight and f.Root.Position.X==20,
        "arming TP mode while standing at B does not automatically move")
    f.Position(0)
    f.Step(.02)
    check(f.Teleports()==1 and f.Moves()==0 and not f.Shuttle.Flight
        and f.Shuttle.Hops==1 and f.Root.Position.X==20
        and f.Root.AssemblyLinearVelocity.Magnitude==0,
        "entering A in TP mode instantly arrives at B with no fling momentum")
    check(f.RouteChecks()==0 and f.State.GetSpotShuttleSnapshot().Mode=="TP",
        "direct TP mode does not require a curved-flight route")
    f.Step(.02)
    f.Position(0)
    f.Step(.4)
    check(f.Teleports()==1,"TP mode preserves the contact cooldown and avoids bounce loops")
    f.Step(.5)
    check(f.Teleports()==2 and f.Shuttle.Hops==2 and f.Root.Position.X==20,
        "revisiting A after cooldown triggers another one-way TP")
    f.Press("Nine")
    check(f.Shuttle.Mode=="Fling" and not f.Shuttle.Active
        and f.State.GetSpotShuttleSnapshot().Ready and f.MarkerMode()=="Fling",
        "switching back to Fling mode while armed disarms safely but retains both points")
    f.Press("Zero")
    f.Position(0)
    f.Step(1)
    check(f.Shuttle.Flight~=nil and f.Teleports()==2,
        "re-arming after mode change uses the fling trajectory, not an instant TP")
    f.Step(.06)
    check(f.Root.AssemblyLinearVelocity.Magnitude>0,
        "the launch has active forward velocity before switching modes")
    f.Press("Nine")
    check(not f.Shuttle.Active and f.Shuttle.Flight==nil
        and f.Shuttle.Mode=="TP" and f.Root.AssemblyLinearVelocity.Magnitude==0
        and f.State.GetSpotShuttleSnapshot().Ready,
        "pressing 9 mid-flight safely stops the launch and selects TP without losing points")
end
do
    local f=fixture()
    f.Press("F5")
    f.Position(30)
    f.Press("F5")
    f.Press("Zero")
    f.PhysicsMode(true)
    f.Position(0)
    f.Step(0)
    check(f.Shuttle.Flight~=nil and f.Root.Position.X==0,
        "touching A schedules a velocity-driven flight without teleporting even one frame")
    local highest=10
    local intermediate=0
    for i=1,50 do
        f.Step(.016)
        highest=math.max(highest,f.Root.Position.Y)
        if f.Root.Position.X>2 and f.Root.Position.X<28 then intermediate+=1 end
        if f.Shuttle.Hops>0 or not f.Shuttle.Active then break end
    end
    check(highest>13 and intermediate>=3,
        "physics-integrated fling travels through visible elevated intermediate frames")
    check(f.Shuttle.Hops==1 and f.Root.Position.X>=28.8
        and f.Root.AssemblyLinearVelocity.Magnitude==0,
        "velocity-driven approach completes with a controlled near-B stop")
end
do
    local f=fixture()
    check(not f.State.GetSpotShuttleSnapshot().Ready and not f.Shuttle.Active,
        "two-point shuttle starts off with no saved points")
    check(not f.State.ToggleSpotShuttle() and not f.Shuttle.Active,
        "0 refuses to start until both spots are saved")
    check(f.Press("F6")==nil and not f.State.GetSpotShuttleSnapshot().Point1,
        "dedicated shuttle keys do not intercept unrelated combat keys")
    check(f.Press("F5",true)==nil and not f.State.GetSpotShuttleSnapshot().Point1,
        "processed key presses never record a point")
    f.Block("Typing")
    check(f.Press("F5")==nil and not f.State.GetSpotShuttleSnapshot().Point1,
        "chat and UI input blocks fixed F5 and 0 shortcuts")
    f.Block()
    check(f.Press("F5")=="Spot A saved. Move to spot B and press F5."
        and f.Shuttle.NextSpot==2,
        "F5 saves Point A and explains the destination capture")
    check(f.Markers()==1,"first point creates a visible touch marker")
    f.Position(2)
    check(not f.State.SaveSpotShuttlePoint() and not f.Shuttle.Active
        and #f.Shuttle.Points==1,
        "second point cannot be less than four studs away")
    f.Scope("Map B")
    f.Position(12)
    check(not f.State.SaveSpotShuttlePoint() and #f.Shuttle.Points==1,
        "spot 2 cannot be saved on a different map")
    f.Scope("Map A")
    f.Position(500)
    check(not f.State.SaveSpotShuttlePoint() and #f.Shuttle.Points==1,
        "point B beyond the flight distance limit is rejected at capture time")
    f.Position(12)
    f.Obstruct(true)
    check(not f.State.SaveSpotShuttlePoint() and not f.Shuttle.Active,
        "spot capture refuses solid-map overlap")
    f.Obstruct(false)
    check(f.Press("F5"):find("Spot B saved",1,true)~=nil
        and f.State.GetSpotShuttleSnapshot().Ready,
        "second F5 completes the one-way A to B portal")
    check(f.Markers()==2,"both portal markers are displayed after capturing B")
    local snapshot=f.State.GetSpotShuttleSnapshot()
    check(snapshot.Point1.X==0 and snapshot.Point2.X==12 and snapshot.TriggerRadius==3.25,
        "saved route retains both positions and a bounded physical entry radius")
    local start=vec(0,10,0)
    local finish=vec(12,10,0)
    local curve=f.State.SpotFlingPoint
    local initial=curve(start,finish,0,6,2)
    local middle=curve(start,finish,.5,6,2)
    local ending=curve(start,finish,1,6,2)
    check(initial.X==0 and initial.Y==10 and ending.X==12 and math.abs(ending.Y-10)<.000001,
        "fling trajectory begins at A and finishes exactly on saved landing B")
    check(middle.X>6 and middle.Y>13 and middle.Z>1.9,
        "the path lifts above the ground and makes a visible diagonal sideways arc")
    local early=curve(start,finish,.04,6,2)
    local late=curve(start,finish,.96,6,2)
    check(early.X>12-late.X and math.abs(ending.Y-late.Y)<1,
        "fling launches quickly but reduces horizontal and vertical movement before landing")
    local before=f.SafeCalls()
    check(f.Press("Zero"):find("armed",1,true)~=nil and f.Shuttle.Active,
        "0 arms the launch spot without moving the character")
    f.Step(0)
    check(f.Moves()==0 and f.Root.Position.X==12,
        "arming at Point B never automatically flings back to A")
    f.Position(0,15)
    f.Step(.02)
    check(f.Moves()==0,"passing high above A cannot trigger the ground-level portal")
    f.Position(3.4)
    f.Step(.02)
    check(f.Moves()==0,"touch detection ignores positions beyond Point A trigger radius")
    f.Position(2.2,10,2.2)
    f.Step(.02)
    check(f.Moves()==0 and f.State.GetSpotShuttleSnapshot().Flying
        and not f.Shuttle.TouchReady,
        "diagonal entry inside A begins a real-duration flight instead of an instant teleport")
    local flight=f.State.GetSpotShuttleSnapshot()
    check(flight.Elevation>=6 and flight.LateralBend>0 and flight.FlightDuration>=.29
        and flight.Phase=="Launch",
        "flight chooses high initial elevation, a diagonal bend and bounded duration")
    f.Step(.055)
    check(f.Moves()==1 and f.Root.Position.X>2.2 and f.Root.Position.X<12
        and f.Root.Position.Y>10 and f.Root.Position.Z>0,
        "first flight step follows a visibly raised diagonal route with forward momentum")
    local fast=f.Root.AssemblyLinearVelocity.Magnitude
    check(fast>20 and fast<=650,"fling launch supplies substantial but bounded directed velocity")
    f.Step(.06)
    check(f.Moves()==2 and f.Shuttle.Hops==0 and f.State.GetSpotShuttleSnapshot().Flying,
        "flight moves continuously across multiple heartbeats rather than teleporting")
    f.Step(.28)
    check(f.Shuttle.Hops==1 and not f.State.GetSpotShuttleSnapshot().Flying
        and f.Root.Position.X==12 and math.abs(f.Root.Position.Y-10)<.000001
        and f.Root.AssemblyLinearVelocity.Magnitude==0,
        "flight reaches Point B with zero velocity for a smooth precise landing")
    f.Step(.02)
    check(f.Shuttle.TouchReady and f.Shuttle.Hops==1,
        "arrival at distant Point B rearms only after leaving A")
    f.Position(0)
    f.Step(.2)
    check(f.Shuttle.Hops==1 and not f.State.GetSpotShuttleSnapshot().Flying,
        "touches during the cooldown do not launch or bounce back")
    f.Step(.6)
    check(f.State.GetSpotShuttleSnapshot().Flying and f.Shuttle.Hops==1,
        "returning to A after cooldown starts a second controlled fling")
    f.Step(.35)
    check(f.Shuttle.Hops==2 and f.Root.Position.X==12,
        "second launch also settles at destination B without an automatic return")
    f.Position(12)
    f.Step(.05)
    f.Position(0)
    f.Step(.05)
    check(f.Shuttle.Hops==2 and not f.State.GetSpotShuttleSnapshot().Flying,
        "a rapid second touch is refused during the launch cooldown")
    f.Step(.75)
    check(f.State.GetSpotShuttleSnapshot().Flying,
        "leaving A and entering again after cooldown permits another fling")
    f.Step(.35)
    check(f.Shuttle.Hops==3 and f.Root.Position.X==12,
        "third observed fling lands smoothly at B")
    check(f.SafeCalls()-before==3,
        "destination safety checks run only when starting a flight")
    check(f.Press("Zero"):find("stopped",1,true)~=nil and not f.Shuttle.Active
        and f.Root.AssemblyLinearVelocity.Magnitude==0,
        "pressing 0 again disarms without residual flight momentum")
    local movements=f.Moves()
    f.Step(.5)
    check(f.Moves()==movements and f.State.GetSpotShuttleSnapshot().Ready,
        "disarming preserves saved spots without starting a new flight")
    f.Position(40)
    check(f.Press("F5"):find("Spot A saved",1,true)~=nil
        and f.Shuttle.Points[1].Frame.Position.X==40 and not f.Shuttle.Points[2],
        "third F5 replaces both portal points, starting again at A")
end
do
    local f=fixture()
    f.Press("F5")
    f.Position(15)
    f.Press("F5")
    f.Press("Zero")
    f.Obstruct(true)
    f.Position(0)
    f.Step(0)
    check(not f.Shuttle.Active and f.Moves()==0
        and f.Shuttle.Status=="Destination B blocked; launch stopped",
        "blocked destination B prevents teleport through solid geometry")
    f.Obstruct(false)
    f.Press("Zero")
    f.Scope("New map")
    f.Step(.05)
    check(not f.Shuttle.Active and #f.Shuttle.Points==0,
        "mid-route map change stops and invalidates old map points")
    f.Scope("Map A")
    f.Position(0)
    f.Press("F5")
    f.Position(15)
    f.Press("F5")
    f.Press("Zero")
    f.Remove()
    check(not f.Shuttle.Active and #f.Shuttle.Points==0,
        "respawning clears saved points and stops all fast movement")
    check(f.Markers()==0,"respawning also removes every locally rendered portal marker")
end
do
    local f=fixture()
    f.Press("F5")
    f.Position(25)
    f.Press("F5")
    f.Headroom(3)
    local plan=f.State.FindSpotFlingPlan(vec(0,10,0),vec(25,10,0),f.Char)
    check(plan~=nil and plan.Elevation<=3 and f.RouteChecks()>=7,
        "low-ceiling route finds a lower safe arc rather than clipping through the roof")
    f.Headroom()
    f.OnlySide("right")
    plan=f.State.FindSpotFlingPlan(vec(0,10,0),vec(25,10,0),f.Char)
    check(plan~=nil and plan.Bend<0,
        "route planner switches to the other diagonal when the first angle is blocked")
    f.OnlySide()
    f.ObstructRoute(true)
    local blocked,why=f.State.FindSpotFlingPlan(vec(0,10,0),vec(25,10,0),f.Char)
    check(blocked==nil and why:find("No safe launch arc",1,true)~=nil,
        "impassable wall or roof rejects the route instead of launching through it")
    f.Press("Zero")
    f.Position(0)
    f.Step(0)
    check(not f.Shuttle.Active and f.Moves()==0 and f.Shuttle.Flight==nil,
        "route rejection is checked before any fling momentum is applied")
    f.ObstructRoute(false)
    f.Press("Zero")
    f.Step(1)
    f.Step(.06)
    check(f.Shuttle.Flight~=nil and f.Moves()==1,
        "re-arming a clear route starts a controlled multi-frame launch")
    f.ObstructFlight(true)
    f.Step(.04)
    check(not f.Shuttle.Active and f.Shuttle.Flight==nil
        and f.Shuttle.Hops==0 and f.Root.AssemblyLinearVelocity.Magnitude==0,
        "mid-flight collision cancels the trajectory and clears launch velocity")
end
do
    local f=fixture()
    f.Press("F5")
    f.Position(30)
    f.Press("F5")
    f.Press("Zero")
    f.Position(0)
    f.Step(0)
    f.Step(.06)
    f.Remove()
    check(not f.Shuttle.Active and f.Shuttle.Flight==nil
        and not f.State.GetSpotShuttleSnapshot().Ready
        and f.Root.AssemblyLinearVelocity.Magnitude==0,
        "respawn during a real flight stops momentum and removes the old map's route")
end
do
    local f=fixture()
    f.Press("F5")
    f.Position(15)
    f.Press("F5")
    f.Block("Stop player fling first")
    check(not f.State.ToggleSpotShuttle() and not f.Shuttle.Active,
        "active player fling prevents a conflicting spot shuttle")
    f.Block()
    f.Hum.Health=0
    check(not f.State.ToggleSpotShuttle() and not f.Shuttle.Active,
        "dead characters cannot activate the shuttle")
    f.Hum.Health=100
    f.Root.Anchored=true
    check(not f.State.ToggleSpotShuttle() and not f.Shuttle.Active,
        "anchored character rigs are never force-moved")
    f.Root.Anchored=false
    f.Press("Zero")
    f.State.Running=false
    f.Step(.1)
    check(not f.Shuttle.Active and f.Moves()==0,
        "unloading cancels the route before any additional hop")
    f.State.Running=true
    f.State.ClearSpotShuttle()
    check(not f.Shuttle.Active and not f.State.GetSpotShuttleSnapshot().Ready,
        "clear action resets the route and the active state")
    check(f.Markers()==0,"clear action cleans up all portal visuals")
end
print(string.format("%d spot shuttle assertions passed",passed))
