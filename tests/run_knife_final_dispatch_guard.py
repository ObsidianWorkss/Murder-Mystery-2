"""Exercise the actual last-step knife release conditions without firing."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
marker=source.index('cancel("Throw cancelled: automatic action stopped during final aim")')
begin=source.rfind("            if canRelease and not canRelease() then",0,marker)
assert begin>=0
end_marker="            remote:FireServer(originFrame,targetFrame)"
end=source.index(end_marker,marker)+len(end_marker)
code=source[begin:end]
assert "handle.Position-sourceAtCheck" in code
assert "record.ThrowToken~=token" in code
fixture=(ROOT/"tests"/"knife_final_dispatch_guard.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_KNIFE_FINAL_DISPATCH")==1
fixture=fixture.replace("-- INSERT_KNIFE_FINAL_DISPATCH",code)
with tempfile.TemporaryDirectory(prefix="mm2-knife-dispatch-") as directory:
    harness=Path(directory)/"knife_dispatch.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
