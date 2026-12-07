"""Run the real anti-fling controller against the isolated Luau regression fixture."""
import argparse
from pathlib import Path
import subprocess
import tempfile


ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()

source = (ROOT / "main.lua").read_text(encoding="utf-8")
release = (ROOT / "tests" / "release.luau").read_text(encoding="utf-8")
start = release.index("do\n    -- Anti-fling on fake characters")
end = release.index("\ndo\n", start + 3)
fixture = release[start:end]
start = source.index("local installAntiFling=function(C)")
end = source.index("installAntiFling({", start)
fixture = fixture.replace("-- INSERT_ANTIFLING", source[start:end])
assert "-- INSERT_ANTIFLING" not in fixture
check = (
    "local passed=0\n"
    "local function check(ok,message) assert(ok,message);passed+=1;print('PASS: '..message) end\n"
)
with tempfile.TemporaryDirectory(prefix="mm2-antifling-") as directory:
    script = Path(directory) / "anti_fling.luau"
    script.write_text(check + fixture + "\nprint('Anti-fling tests passed: '..passed)\n", encoding="utf-8")
    subprocess.run([args.luau, str(script)], check=True, timeout=60)
