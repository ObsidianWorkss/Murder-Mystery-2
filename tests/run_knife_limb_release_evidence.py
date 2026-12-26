"""Source-extracted check of actual charged-knife limb evidence validation."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()
source = (ROOT / "main.lua").read_text(encoding="utf-8")
start = source.index("local function knifeLimbReleaseEvidence(")
finish = source.index("local function startThrow(", start)
fixture = (ROOT / "tests" / "knife_limb_release_evidence.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_KNIFE_LIMB_RELEASE_EVIDENCE") == 1
fixture = fixture.replace("-- INSERT_KNIFE_LIMB_RELEASE_EVIDENCE", source[start:finish])
assert 'knifeLimbReleaseEvidence(originFrame.Position,' in source
assert 'if not eligible and not throwByHand(reason) then return end' in source
with tempfile.TemporaryDirectory(prefix="mm2-knife-release-") as directory:
    harness = Path(directory) / "limb_release.luau"
    harness.write_text(fixture, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
