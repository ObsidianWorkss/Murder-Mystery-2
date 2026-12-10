"""Source-extract production contact reporter to verify trigger opt-out."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
start=source.index("local function reportStabContact(record, hit, source)")
finish=source.index("local function scanStabContacts(record)",start)
fixture=(ROOT/"tests"/"triggerbot_contact_safety.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_REPORT_STAB_CONTACT")==1
fixture=fixture.replace("-- INSERT_REPORT_STAB_CONTACT",source[start:finish])
assert "reportStabContact(record,hit" in fixture
with tempfile.TemporaryDirectory(prefix="mm2-trigger-optout-") as directory:
    harness=Path(directory)/"trigger_contact.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
