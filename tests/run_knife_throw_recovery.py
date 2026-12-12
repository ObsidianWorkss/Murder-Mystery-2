"""Test exact production knife charge and retry policy with the pinned Luau CLI."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
args = parser.parse_args()
source = (ROOT / "main.lua").read_text(encoding="utf-8")
fixture = (ROOT / "tests" / "knife_throw_recovery.luau").read_text(encoding="utf-8")

start = source.index("    local experimental=State.Config.KnifeTargetSideShot and State.Config.KnifeAim")
end = source.index("    if not chosen and strict and not deferred then", start)
fixture = fixture.replace("-- INSERT_CHARGE_PRESELECTION", source[start:end])
start = source.index("local function knifeThrowRetrySeconds(")
end = source.index("local function startThrow(", start)
fixture = fixture.replace("-- INSERT_THROW_RETRY_POLICY", source[start:end])
start = source.index("    local function cancel(message)", source.index("local function startThrow("))
end = source.index("    local ok,message=pcall(function() stopTracks", start)
fixture = fixture.replace("-- INSERT_REAL_CANCEL", source[start:end])
start = source.index("    if strict and os.clock()<(record.ThrowRetryAt or 0) then return false end",
                     source.index("local function startThrow("))
end = source.index("\n", start)
fixture = fixture.replace("-- INSERT_REAL_RETRY_GUARD", source[start:end])
assert "-- INSERT_" not in fixture

with tempfile.TemporaryDirectory(prefix="mm2-knife-recovery-") as directory:
    harness = Path(directory) / "knife_recovery.luau"
    harness.write_text(fixture, encoding="utf-8")
    subprocess.run([args.luau, str(harness)], check=True, timeout=60)
