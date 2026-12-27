"""Run the production sheriff kill aura against a stub gun."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()

source = (ROOT / "main.lua").read_text(encoding="utf-8")
start = source.index("State.SheriffAura={Status=")
end = source.index("connect(UIS.TouchTapInWorld,", start)
fixture = (ROOT / "tests" / "sheriff_aura.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_AURA") == 1
with tempfile.TemporaryDirectory(prefix="mm2-aura-") as temporary:
    script = Path(temporary) / "sheriff_aura.luau"
    script.write_text(fixture.replace("-- INSERT_AURA", source[start:end]), encoding="utf-8")
    subprocess.run([args.luau, str(script)], timeout=60, check=True)
