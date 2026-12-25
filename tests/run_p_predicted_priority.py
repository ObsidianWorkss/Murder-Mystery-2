"""Run production P candidate priority logic against deterministic alternatives."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()
source = (ROOT / "main.lua").read_text(encoding="utf-8")
start = source.index("    elseif State.Config.TargetSideShot then\n        local scan={At=os.clock()")
end = source.index("    local function selectAim()", start)
fixture = (ROOT / "tests" / "p_predicted_priority.luau").read_text(encoding="utf-8")
marker = "-- INSERT_P_CANDIDATE_SCAN"
assert fixture.count(marker) == 1
fixture = fixture.replace(marker, source[start:end].replace("elseif", "if", 1))
with tempfile.TemporaryDirectory(prefix="mm2-p-priority-") as folder:
    path = Path(folder) / "priority.luau"
    path.write_text(fixture, encoding="utf-8")
    subprocess.run([args.luau, str(path)], check=True, timeout=60)
