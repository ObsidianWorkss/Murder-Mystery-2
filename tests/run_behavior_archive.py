"""Validate bounded event-archive writes against the production chunk writer."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
template=(ROOT/"tests"/"behavior_archive.luau").read_text(encoding="utf-8")
start=source.index("function State.FlushBehaviorChunk(")
end=source.index("\nfunction State.GetBehaviorMapSnapshot(",start)
test=template.replace("-- INSERT_ARCHIVE_WRITER",source[start:end])
assert "-- INSERT_" not in test
with tempfile.TemporaryDirectory(prefix="mm2-behavior-archive-") as folder:
    path=Path(folder)/"archive.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=40)
