"""Run the exact settings persistence code with a simulated long-running match."""
import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
template=(ROOT/"tests"/"settings_spike_guard.luau").read_text(encoding="utf-8")
start=source.index("local installSettings=function(C)")
end=source.index("\nfunction State.IsCombatOrSpectating()",start)
assert template.count("-- INSERT_SETTINGS")==1
guard=source[source.index("function State.IsCombatOrSpectating()"):
    source.index("\ninstallSettings({",source.index("function State.IsCombatOrSpectating()"))]
assert "InLiveRound=State.IsCombatOrSpectating" in source
assert "not State.IsCombatOrSpectating()" in source
test=template.replace("-- INSERT_SETTINGS",source[start:end])
test=test.replace("-- INSERT_PHASE_GUARD",guard)
with tempfile.TemporaryDirectory(prefix="mm2-settings-spike-") as folder:
    path=Path(folder)/"settings.luau"
    path.write_text(test,encoding="utf-8")
    subprocess.run([args.luau,str(path)],check=True,timeout=40)
