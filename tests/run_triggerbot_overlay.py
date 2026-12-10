"""Exercise the real gun-trigger FOV UI policy separately from combat actions."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
begin=source.index("    function mobile.UpdateGunTriggerOverlay()")
end=source.index("    mobile.UpdateGunTriggerOverlay()",begin)
fixture=(ROOT/"tests"/"triggerbot_overlay.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_TRIGGER_OVERLAY_POLICY")==1
fixture=fixture.replace("-- INSERT_TRIGGER_OVERLAY_POLICY",source[begin:end])
with tempfile.TemporaryDirectory(prefix="mm2-trigger-overlay-") as directory:
    harness=Path(directory)/"trigger_overlay.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
