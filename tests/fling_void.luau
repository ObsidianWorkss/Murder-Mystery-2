-- The fall check is off while a fling runs, and back on only after you stand on your own spot again.
local passed = 0
local function check(ok, what) assert(ok, what); passed += 1 end
local clock = function() return 0 end
local fling = { Status = "Idle" }
local State, returning = { Fling = fling }, nil
local game = { FallHeightEnabled = true, FallenPartsDestroyHeight = -500 }
local C = { Workspace = game }
local you = { Y = 40, Alive = true }
local saved
local function rigRoot() return nil end
local function outsideBounds() return false end
local function finite() return true end
local function describe(message) fling.Status = message end
local restoreFails = false
local function restore() if not restoreFails then you.Y = 40 end end
-- INSERT_FALL_CHECK
-- INSERT_STOP
local function physics(y)
    you.Y = y
    if game.FallHeightEnabled and you.Y < game.FallenPartsDestroyHeight then you.Alive = false end
end
local function begin()
    saved = { Target = { UserId = 1 }, Humanoid = { Health = 100 }, TargetStart = {}, Mode = "Spin" }
    fling.Active = true; pauseFallCheck()
end

begin(); physics(-9000); check(you.Alive, "a bounce below the void does not kill you")
begin(); physics(-9000); check(you.Alive, "nor does one after switching targets")
State.StopFling("Stopped"); physics(you.Y)
check(you.Alive and you.Y == 40, "back on the spot before the check is on again")
check(game.FallHeightEnabled == true, "the check is on again")
State.StopFling(); check(game.FallHeightEnabled == true, "stopping twice changes nothing")
physics(-600); check(not you.Alive, "without a fling the void kills as always")

you.Alive, game.FallHeightEnabled = true, false
begin(); State.StopFling(); check(game.FallHeightEnabled == false, "a game that had it off keeps it off")
game.FallHeightEnabled = true

begin(); saved.Humanoid.Health = 0; State.StopFling()
check(fling.SelfDeaths == 1 and game.FallHeightEnabled == true, "a death while flinging is counted, and the check is on again")

C.Workspace = setmetatable({}, { __index = function(_, key) error(key .. " is not a member") end })
begin(); check(fling.FallCheckError:find("FallHeightEnabled", 1, true) ~= nil, "a client without the setting is named in the report")
State.StopFling(); check(fling.Active == false, "and the fling still ends")
print(("Fling void tests passed: %d"):format(passed))
