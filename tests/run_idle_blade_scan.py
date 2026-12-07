"""Verify idle weapon scans do no work without suppressing active stab checks."""

from pathlib import Path
import argparse
import subprocess
import tempfile

root = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()
source = (root / "main.lua").read_text(encoding="utf-8")
start = source.index("local function scanWeaponContacts()")
end = source.index("-- Select one nearby body point", start)
scan = source[start:end]
fixture = """
local State={WeaponHandlers={},Stats={}}
local calls=0
local function check(value,message)
    assert(value,message)
    print("PASS: "..message)
end
local function scanStabContacts(record)
    calls+=1
    record.BladeFrame=nil
end
""" + scan + """
local idleKnife={Kind="Knife",StabbingUntil=0}
local gun={Kind="Gun",StabbingUntil=os.clock()+10}
State.WeaponHandlers={idleKnife,gun}
for _=1,100 do scanWeaponContacts() end
check(calls==0,"100 idle frames skip all unnecessary blade callbacks")
idleKnife.StabbingUntil=os.clock()+10
scanWeaponContacts()
check(calls==1,"active stabbing still scans the knife")
idleKnife.StabbingUntil=0
idleKnife.BladeFrame={}
scanWeaponContacts()
check(calls==2 and idleKnife.BladeFrame==nil,"completed stab clears its prior blade frame")
scanWeaponContacts()
check(calls==2,"completed cleanup does not repeat every frame")
print("Blade scan idle tests passed: 4")
"""
with tempfile.TemporaryDirectory(prefix="mm2-idle-blade-") as temp:
    file = Path(temp) / "idle_blade.luau"
    file.write_text(fixture, encoding="utf-8")
    subprocess.run([args.luau, str(file)], check=True, timeout=60)
