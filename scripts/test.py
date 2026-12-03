"""Run the portable VHDL regression suite: python scripts/test.py [--ghdl PATH]."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parent.parent
BENCHES = ("tb_displays", "tb_alu", "tb_control")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ghdl", default=os.environ.get("GHDL", "ghdl"))
    args = parser.parse_args()
    executable = shutil.which(args.ghdl)
    if not executable:
        parser.error("GHDL was not found. Install GHDL or supply --ghdl PATH.")
    executable = str(Path(executable).resolve())
    sources = sorted((ROOT / "rtl").glob("*.vhd"))
    sources += [ROOT / "tests" / (name + ".vhd") for name in BENCHES]
    # Isolated compilation prevents a stale simulation library from hiding errors.
    with tempfile.TemporaryDirectory(prefix="coe328-ghdl-") as directory:
        subprocess.run([executable, "-a", "--std=08", *map(str, sources)], cwd=directory, check=True)
        for bench in BENCHES:
            subprocess.run([executable, "-r", "--std=08", bench, "--assert-level=error"], cwd=directory, check=True)
    print("All 3 VHDL regression benches passed.")


if __name__ == "__main__":
    main()
