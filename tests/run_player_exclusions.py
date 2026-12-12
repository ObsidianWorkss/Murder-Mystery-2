"""Validate permanent MM2 player exclusions against the bundled Luau code."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()
source = (ROOT / "main.lua").read_text(encoding="utf-8")
template = (ROOT / "tests" / "player_exclusions.luau").read_text(encoding="utf-8")
start = source.index("local installPlayerExclusions = function(C)")
end = source.index("installPlayerExclusions({", start)
assert template.count("-- INSERT_EXCLUSIONS") == 1
with tempfile.TemporaryDirectory(prefix="mm2-exclusion-") as directory:
    test = Path(directory) / "exclusions.luau"
    test.write_text(template.replace("-- INSERT_EXCLUSIONS", source[start:end]), encoding="utf-8")
    subprocess.run([args.luau, str(test)], check=True, timeout=30)
