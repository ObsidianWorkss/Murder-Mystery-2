"""Run the production two-sided MM2 trade parser and valuation math offline."""

import argparse
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
parser = argparse.ArgumentParser()
parser.add_argument("--luau", default="luau")
parser.add_argument("--output", type=Path)
parser.add_argument("--native-output", type=Path)
args = parser.parse_args()

source = (ROOT / "main.lua").read_text(encoding="utf-8")
start = source.index("local function tradeValueKey(name)")
end = source.index("local function createTradeValueOverlay()", start)
fixture = (ROOT / "tests" / "trade_offer_values.luau").read_text(encoding="utf-8")
fixture = fixture.replace("-- INSERT_TRADE_VALUE_HELPERS", source[start:end])
if args.native_output:
    native = (ROOT / "tests" / "trade_values_native.luau").read_text(encoding="utf-8")
    final = source.index("State.CancelExcludedWeaponActions = function", end)
    args.native_output.parent.mkdir(parents=True, exist_ok=True)
    args.native_output.write_text(native.replace("-- INSERT_TRADE_VALUE_WIDGET", source[start:final]),
        encoding="utf-8")
elif args.output:
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(fixture, encoding="utf-8")
else:
    with tempfile.TemporaryDirectory(prefix="mm2-trade-values-") as directory:
        file = Path(directory) / "trade_values.luau"
        file.write_text(fixture, encoding="utf-8")
        subprocess.run([args.luau, str(file)], check=True, timeout=60)
