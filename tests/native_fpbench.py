#!/usr/bin/env python3
"""Regenerate, compile, and run the CJR FPBench programs using Cangjie 1.0.5."""

from pathlib import Path
import subprocess
import tempfile

from native_printer import ROOT, compile_and_run, toolchain


def main():
    with tempfile.TemporaryDirectory(prefix="cjr-fpbench-") as directory:
        work = Path(directory)
        emitted = work / "emitted.cj"
        subprocess.run(["lake", "exe", "cjr", "--emit", "fpbench", str(emitted)],
                       cwd=ROOT, check=True)
        checked_in = ROOT / "generated/cangjie/fpbench.cj"
        if emitted.read_bytes() != checked_in.read_bytes():
            raise RuntimeError("Regenerate generated/cangjie/fpbench.cj with lake exe cjr --emit")
        compiler, env = toolchain(work)
        print(compile_and_run(compiler, env, work, "fpbench", emitted.read_text(), 0, 0),
              end="")


if __name__ == "__main__":
    main()
