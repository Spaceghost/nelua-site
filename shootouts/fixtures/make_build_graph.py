#!/usr/bin/env python3
"""Write equivalent 2,048-edge graphs; each runner primes one target."""
from pathlib import Path
import sys

root = Path(sys.argv[1])
for name in ("nebuild", "ninja"):
    directory = root / name
    (directory / "out").mkdir(parents=True)
    (directory / "source.txt").write_text("answer\n")
nebuild = []
ninja = ["rule copy\n", "  command = cp source.txt $out\n"]
for index in range(2048):
    target = f"out/item{index:04d}"
    nebuild.append(f"build {target} source.txt\n\tcp source.txt {target}\n")
    ninja.append(f"build {target}: copy source.txt\n")
nebuild.append("default out/item1024\n")
ninja.append("default out/item1024\n")
(root / "nebuild" / "build.ne").write_text("".join(nebuild))
(root / "ninja" / "build.ninja").write_text("".join(ninja))
