"""Extract the current Magic Throw selector into a pure-Luau regression fixture."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
parser.add_argument("--output", type=Path, help="Write a client-executable mock test instead of running CLI Luau")
args = parser.parse_args()

source = (ROOT / "main.lua").read_text(encoding="utf-8")
start = source.index("local function targetSideKnifeThrow(record,muzzleFrame,chargedTarget,strict)")
end = source.index("local function startThrow(record, preferred, strict, canRelease)", start)
fixture = (ROOT / "tests" / "knife_magic_moving.luau").read_text(encoding="utf-8")
marker = "-- INSERT_MAGIC_THROW_SELECTOR"
assert fixture.count(marker) == 1
fixture = fixture.replace(marker, source[start:end])

if args.output:
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(fixture, encoding="utf-8")
    print(f"Built Magic Throw mock test: {args.output}")
    raise SystemExit(0)

with tempfile.TemporaryDirectory(prefix="mm2-magic-moving-") as directory:
    file = Path(directory) / "magic_throw_moving.luau"
    file.write_text(fixture, encoding="utf-8")
    subprocess.run([args.luau, str(file)], check=True, timeout=60)
