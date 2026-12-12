"""Test the production P/M screen policy without changing normal weapon modes."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()

source=(ROOT/"main.lua").read_text(encoding="utf-8")
start=source.index("function State.PModeScreenOnly(requested)")
end=source.index("local function sendGun(",start)
code=source[start:end]
score_start=source.index("function State.GunSelectionScore(")
score_end=source.index("local function visibleBodySamples(",score_start)
score_code=source[score_start:score_end]
trigger_start=source.index("function State.TriggerbotScreenPolicy(")
trigger_end=source.index("function State.GunSelectionScore(",trigger_start)
trigger_code=source[trigger_start:trigger_end]
samples_start=source.index("local function visibleBodySamples(")
samples_end=source.index("local function sampleRayHitsBody(",samples_start)
samples_code=source[samples_start:samples_end]
assert 'onScreenOnly=State.PModeScreenOnly(onScreenOnly)' in source
assert 'cursorScore=State.GunSelectionScore(onScreenOnly,visible,screen,cursor,worldDistance)' in source
assert 'not cursor and not (State.Config.TargetSideShot and not onScreenOnly)' in source
assert 'local requestedTrigger=onScreenOnly==true' in source
assert 'if not inputAnchor and State.PModeNeedsGunAimAnchor()' in source
assert 'not (requestedTrigger and State.Config.GunTriggerMode=="Full screen")' in source
assert 'if not cursor and onScreenOnly and State.Config.GunTriggerMode=="Full screen" then' in source
assert 'function State.KnifeSelectionScore(onScreenOnly,visible,screen,cursor,worldDistance)' in source
assert 'cursorScore=State.KnifeSelectionScore(onScreenOnly,visible,screen,cursor,worldDistance)' in source
assert 'Request=requestedTrigger and "Trigger" or "ManualOrLocked"' in source
assert 'solution.WorldDistance=score' in source
assert 'solution.CursorDistance=nil' in source
assert 'if not State.Config.TargetSideShot and (State.Config.GunTriggerMode=="Crosshair ray"' in source
assert 'or State.Config.KnifeTargetSideShot)),onScreenOnly)' in source
assert source.count("State.MModeScreenOnly(strict)")>=2
assert 'State.MModeScreenOnly(false)' in source
assert 'not strict and not State.Config.KnifeAllDirections)' not in source[source.index("local function startThrow("):source.index("local function takeOver(")]
fixture=(ROOT/"tests"/"pm_360_policy.luau").read_text(encoding="utf-8")
fixture=fixture.replace("-- INSERT_PM_SCREEN_POLICY",code)
fixture=fixture.replace("-- INSERT_TRIGGER_FULL_SCREEN_POLICY",trigger_code)
fixture=fixture.replace("-- INSERT_PM_SCORE_POLICY",score_code)
fixture=fixture.replace("-- INSERT_PM_BODY_SAMPLES",samples_code)
with tempfile.TemporaryDirectory(prefix="mm2-pm-screen-") as temporary:
    test=Path(temporary)/"pm_360_policy.luau"
    test.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(test)],check=True,timeout=60)

    trigger=(ROOT/"tests"/"triggerbot.luau").read_text(encoding="utf-8")
    trigger_begin=source.index("local installTriggerbot=function(C)")
    trigger_end=source.index("installTriggerbot({",trigger_begin)
    trigger=trigger.replace("-- INSERT_TRIGGERBOT",source[trigger_begin:trigger_end])
    emergency_begin=source.index("local installEmergencyStop = function(C)")
    emergency_end=source.index("installEmergencyStop({",emergency_begin)
    trigger=trigger.replace("-- INSERT_EMERGENCY",source[emergency_begin:emergency_end])
    assert "-- INSERT_" not in trigger
    test.write_text(trigger,encoding="utf-8")
    subprocess.run([args.luau,str(test)],check=True,timeout=60)
