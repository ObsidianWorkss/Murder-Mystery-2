"""Validate M-mode future origin residuals use immutable seed poses."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT=Path(__file__).resolve().parent.parent
parser=argparse.ArgumentParser()
parser.add_argument("--luau",default="luau")
args=parser.parse_args()
source=(ROOT/"main.lua").read_text(encoding="utf-8")
begin=source.index("local function knifeForecastShift(")
end=source.index("local function targetSideKnifeThrow(",begin)
fixture=(ROOT/"tests"/"knife_forecast_snapshot.luau").read_text(encoding="utf-8")
assert fixture.count("-- INSERT_KNIFE_FORECAST_SHIFT")==1
fixture=fixture.replace("-- INSERT_KNIFE_FORECAST_SHIFT",source[begin:end])
assert 'forward[i].ForecastBaseTorso=forecastBase' in source
assert 'local seedShift=knifeForecastShift(candidate,torso.Position)' in source
with tempfile.TemporaryDirectory(prefix="mm2-m-forecast-") as directory:
    harness=Path(directory)/"knife_forecast.luau"
    harness.write_text(fixture,encoding="utf-8")
    subprocess.run([args.luau,str(harness)],check=True,timeout=60)
