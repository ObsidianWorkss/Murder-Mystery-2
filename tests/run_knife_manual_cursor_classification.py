"""Verify both production cursor-fallback branches retain manual semantics."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
start=source.index("            if targetFrame and not solution and not strict and not manual then")
end=source.index("            if not targetFrame then",start)
initial=source[start:end]
retry_start=source.index("                    if not targetFrame or not solution then",end)
retry_end=source.index("                end\n            end\n            -- A final movement check",retry_start)
retry=source[retry_start:retry_end]
assert "manual=true" in initial and "manual=true" in retry
fixture=(ROOT/"tests"/"knife_manual_cursor_classification.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_KNIFE_INITIAL_CURSOR_CLASSIFICATION")==1
assert fixture.count("-- INSERT_KNIFE_RETRY_CURSOR_CLASSIFICATION")==1
fixture=fixture.replace("-- INSERT_KNIFE_INITIAL_CURSOR_CLASSIFICATION",initial)
fixture=fixture.replace("-- INSERT_KNIFE_RETRY_CURSOR_CLASSIFICATION",retry)
with tempfile.TemporaryDirectory(prefix="mm2-knife-cursor-classification-") as directory:
    harness=Path(directory)/"knife_cursor_classification.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
