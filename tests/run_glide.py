"""Run the production speed estimate for bodies that move while the game reports no speed."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()

source = (ROOT / "main.lua").read_text(encoding="utf-8")
start = source.index("function State.GlideVelocity(")
end = source.index("local function motionPredictor(", start)
fixture = (ROOT / "tests" / "glide.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_GLIDE") == 1
with tempfile.TemporaryDirectory(prefix="mm2-glide-") as temporary:
    script = Path(temporary) / "glide.luau"
    script.write_text(fixture.replace("-- INSERT_GLIDE", source[start:end]), encoding="utf-8")
    subprocess.run([args.luau, str(script)], timeout=60, check=True)
