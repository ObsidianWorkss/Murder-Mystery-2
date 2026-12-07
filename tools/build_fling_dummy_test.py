"""Build the isolated Roblox dummy physics test from the current fling controller."""

from pathlib import Path
import argparse


ROOT = Path(__file__).resolve().parent.parent
DEFAULT_OUTPUT = Path.home() / ".cc-scratch" / "test-mm2-fling-dummy-runtime.luau"
MARKER = "-- INSERT_FLING_CONTROLLER"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path, default=DEFAULT_OUTPUT)
    args = parser.parse_args()

    source = (ROOT / "main.lua").read_text(encoding="utf-8")
    start = source.index("local installPlayerFling = function(C)")
    end = source.index("\ninstallPlayerFling({State", start)
    template = (ROOT / "tests" / "fling_dummy_simulation.luau").read_text(encoding="utf-8")
    assert template.count(MARKER) == 1, "Expected exactly one fling controller placeholder"

    output = template.replace(MARKER, source[start:end])
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(output, encoding="utf-8")
    print(f"Built client-local dummy test: {args.output}")


if __name__ == "__main__":
    main()
