"""Run the complete source-extracted knife throw, with every remote mocked."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
test=(ROOT/"tests"/"gun_target_side_cli_primitives.luau").read_text(encoding="utf-8")
test+="\n"+(ROOT/"tests"/"knife_wall_send.luau").read_text(encoding="utf-8")
for token,begin,finish in (
    ("-- INSERT_THROW_CONTACT","function State.ThrowContact(","-- Called during a trick on Y."),
    ("-- INSERT_START_THROW","local function startThrow(record, preferred","\nend\n"),
):
    start=source.index(begin)
    end=source.index(finish,start)+(len(finish) if finish=="\nend\n" else 0)
    test=test.replace(token,source[start:end])
assert "-- INSERT_" not in test
with tempfile.TemporaryDirectory(prefix="mm2-knife-send-") as folder:
    path=Path(folder)/"knife_send.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=60)
