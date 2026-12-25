"""Test combat target eligibility against production game context in isolation."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()
source = (ROOT / "main.lua").read_text(encoding="utf-8")
begin = source.index("local createGameContext=function(C)")
end = source.index("local function toolFor(p, name)", begin)
context = source[begin:end]
fixture = (ROOT / "tests" / "game_modes.luau").read_text(encoding="utf-8")
fixture = fixture.split("\ndo\n    local f,c=fixture()", 1)[0]
fixture = fixture.replace("-- INSERT_CONTEXT", context)
fixture += """
local f,c=fixture()
function f.Own:FindFirstChild() return nil end
function f.Other:FindFirstChild() return nil end
f.Roles("Murderer","Innocent")
assert(c.Target(f.Own,f.Other,"Knife"),"eligible round innocent stays targetable")
f.Roles("Murderer","Spectator")
assert(not c.Target(f.Own,f.Other,"Knife"),"healthy in-map spectator is excluded")
f.Roles("Murderer","Innocent")
f.Round.PlayerData.Other.Spectating=true
assert(not c.Target(f.Own,f.Other,"Knife"),"spectating flag excludes in-map avatar")
f.Round.PlayerData.Other.Spectating=false
f.Round.PlayerData.Other.Spectator=true
assert(not c.Target(f.Own,f.Other,"Knife"),"spectator flag excludes in-map avatar")
f.Round.PlayerData.Other.Spectator=false
assert(c.Target(f.Own,f.Other,"Knife"),"clearing spectator flags restores eligibility")
f.Other.Character:FindFirstChild("HumanoidRootPart").Position=vector(1000,0,0)
assert(c.Target(f.Own,f.Other,"Knife"),"someone with a role this round is a target outside the map too")
f.Round.PlayerData.Other.Spectating=true
assert(not c.Target(f.Own,f.Other,"Knife"),"a spectator in the lobby is not")
f.Round.PlayerData.Other=nil
assert(not c.Target(f.Own,f.Other,"Knife"),"a lobby avatar without a role is not a target")
print("Production spectator eligibility passed: 8")
"""
with tempfile.TemporaryDirectory(prefix="mm2-spectator-") as directory:
    harness = Path(directory) / "spectator.luau"
    harness.write_text(fixture, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
