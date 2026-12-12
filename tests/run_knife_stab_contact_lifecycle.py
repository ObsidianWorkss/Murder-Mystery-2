"""Test the production knife sweep under respawn and weapon-loss transitions."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
fixture=(ROOT/"tests"/"knife_stab_contact_lifecycle.luau").read_text(encoding="utf-8")
begin=source.index("local function scanStabContacts(record)")
end=source.index("-- A transient physics-query error",begin)
test=fixture.replace("-- INSERT_STAB_SCAN",source[begin:end])
assert "-- INSERT_STAB_SCAN" not in test
with tempfile.TemporaryDirectory(prefix="mm2-stab-lifecycle-") as folder:
    path=Path(folder)/"stab_lifecycle.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=40)
