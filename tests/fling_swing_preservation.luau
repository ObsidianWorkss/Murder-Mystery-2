-- Verify that launching fling does not cancel an already-playing knife slash.
local stopped={}
local function track(name)
    local t={Name=name,IsPlaying=true,StopCalls=0}
    function t:Stop()
        self.StopCalls+=1
        self.IsPlaying=false
        stopped[self.Name]=(stopped[self.Name] or 0)+1
    end
    return t
end
local function record(kind,untilTime,charging)
    return {Kind=kind,StabbingUntil=untilTime,Charging=charging,
        ThrowToken=3,AutoSelectedThrow=true,BladeFrame={Position=1},BladeTime=1,
        Tracks={Slash=track("Slash"),Downstab=track("Downstab"),
            ThrowCharge=track("ThrowCharge"),ThrowHold=track("ThrowHold"),
            ThrowKnife=track("ThrowKnife")}}
end
local function stopTracks(r)
    for _,t in pairs(r.Tracks) do t:Stop() end
end

-- INSERT_STOP_WEAPON_ACTIONS_FOR_FLING

local passes=0
local function check(ok,message)
    assert(ok,message)
    passes+=1
    print("PASS: "..message)
end
local active=record("Knife",10.85,false)
stopWeaponActionsForFling({active},10.2)
check(active.Tracks.Slash.IsPlaying and active.Tracks.Downstab.IsPlaying,
    "starting fling preserves a current slash and downstab animation")
check(active.StabbingUntil==0 and active.StabTarget==nil,
    "fling cancels the hit window while preserving the playing slash animation")
check(active.ThrowToken==4 and not active.Charging,
    "fling invalidates old throw callbacks without resetting a swing")
check(active.AutoSelectedThrow==nil and active.BladeFrame==nil
    and active.BladeTime==nil,
    "fling clears stale automated-throw ownership and old blade sweep geometry")
check(active.Tracks.ThrowKnife.IsPlaying,
    "an uncharged swing does not stop unrelated weapon tracks")

local charged=record("Knife",7.85,true)
stopWeaponActionsForFling({charged},7.1)
check(charged.Tracks.Slash.IsPlaying and charged.Tracks.Downstab.IsPlaying
    and charged.StabbingUntil==0,
    "fling preserves a swing animation but cancels its hit window and any charge")
check(not charged.Charging and not charged.Tracks.ThrowCharge.IsPlaying
    and not charged.Tracks.ThrowHold.IsPlaying
    and not charged.Tracks.ThrowKnife.IsPlaying,
    "unfinished throw tracks are stopped when the throw is disarmed")

local finished=record("Knife",5.9,false)
stopWeaponActionsForFling({finished},7)
check(not finished.Tracks.Slash.IsPlaying and finished.StabbingUntil==0,
    "expired swings use ordinary weapon-action cleanup")

local gun=record("Gun",12,false)
stopWeaponActionsForFling({gun},10)
check(not gun.Tracks.Slash.IsPlaying and gun.StabbingUntil==0,
    "gun actions retain their original cleanup semantics")

local safe=record("Knife",12.3,false)
stopWeaponActionsForFling({safe},12)
check(safe.Tracks.Slash.IsPlaying and safe.StabbingUntil==0,
    "concurrent weapon handlers do not interrupt a separate playing slash")

print(("Fling swing preservation checks passed: %d"):format(passes))
