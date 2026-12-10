#!/usr/bin/env python3
"""Create a reproducible source-shaped line counting input."""
import pathlib
import sys

path = pathlib.Path(sys.argv[1])
path.write_bytes(b"local value = value + 1\n" * 47135)
