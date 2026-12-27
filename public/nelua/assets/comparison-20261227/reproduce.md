# Nelibc runtime pairs, 27 December 2026 UTC

This run used bak’s shared Intel Core i5-10400, Debian 12.15, Linux x86-64
and an unprivileged account. The timing driver used logical CPU 0. The
conformance runs finished before timing began.

## Source and tools

- [Nelibc and comparison harness at bd50cd8e](https://github.com/Spaceghost/nelibc/tree/bd50cd8ea92f3a560065ea6f0fc795bfb7307ff9/benchmarks/comparison)
- [Spaceghost’s Nelua fork at 3c6ac095](https://github.com/Spaceghost/nelua/commit/3c6ac0956149655597f67ecad17348a1ae6a1618)
- [libc-test at 63e36e93](https://repo.or.cz/libc-test.git/tree/63e36e934e8f2bedf645303a90b64098e2af6c8f)
- GCC 12.2 with glibc 2.36, Zig 0.17.0 with bundled musl, and the
  [Cosmopolitan 4.0.2 x86-64 toolchain](https://github.com/jart/cosmopolitan/releases/tag/4.0.2).
  The standalone census also used the
  [patched TinyCC build](https://github.com/Spaceghost/nelibc/blob/bd50cd8ea92f3a560065ea6f0fc795bfb7307ff9/tools/toolchains/README.md).

Start with a clean checkout. Set `NELIBC` and `SITE` to the two source
trees, `LIBC_TEST` to the pinned test checkout, and `RESULTS` and
`CONFORMANCE` to new output directories. Export `NELUA`, `ZIG`, `TCC`,
`TCC_LIBTCC1`, `COSMO_ROOT`, `TMPDIR` and `ZIG_GLOBAL_CACHE_DIR` for your
toolchains and scratch directories. Use a fresh Zig cache. Local paths
in the manifest use these variables and `SYSTEM_LIB` for the system
library directory. The archive hashes describe the actual build, including
debug information.

```sh
cd "$NELIBC"
export COSMOCC="$COSMO_ROOT/bin/x86_64-unknown-cosmo-cc"
make -j3 -k lib-gcc lib-zig-musl lib-cosmo \
  lib-standalone-gcc lib-standalone-zig lib-standalone-tcc
cmp "$TMPDIR/.ape-1.10" "$COSMO_ROOT/bin/ape-x86_64.elf"
python3 -B benchmarks/comparison/conformance.py \
  --source "$LIBC_TEST" --out "$CONFORMANCE" --zig "$ZIG" \
  --cosmocc "$COSMOCC" --ape-loader "$TMPDIR/.ape-1.10"
python3 -B benchmarks/comparison/run.py \
  --out "$RESULTS" --zig "$ZIG" --cosmocc "$COSMOCC" --pairs 7 --cpu 0
cd "$SITE"
python3 -B scripts/nelibc-runtime-census.py \
  --root "$NELIBC" --results "$RESULTS" --zig-cache "$ZIG_GLOBAL_CACHE_DIR" \
  --cosmo-library "$COSMO_ROOT/x86_64-linux-cosmo/lib/libcosmo.a" --standalone
python3 -B scripts/coverage.py "$NELIBC" --comparison "$RESULTS" \
  --public-census /nelua/assets/comparison-20261227/coverage.json \
  --out "$RESULTS/nelibc-coverage-profiles.json"
```

## Reading the files

- `manifest.json` identifies the source, compiler commands, archive
  hashes, executable sizes and host load. `checks.json` records the
  benchmark programs’ correctness checks before timing.
- `raw.csv` preserves individual samples and process order. The driver
  alternates the first executable and rotates the runtime order.
  `summary.csv` and `summary.json` contain median nanoseconds per call,
  the median of the paired baseline/Nelibc ratios and their observed
  range. The parser mixes operations. Delegated calls still use the
  underlying library. Each case has the same weight.
- `conformance.json` records every planned test status from `results.json`.
  Each pair used the same runtime headers, a 100 KiB stack limit and
  a five-second timeout. `deltas.json` lists transitions to and from
  passing. The public copy omits build logs and retains the diagnostic
  for the musl regression. Both glibc builds timed out on
  `regression/setvbuf-unget`.
- `coverage.json` uses the 1,502 names in the revision’s
  [header inventory](https://github.com/Spaceghost/nelibc/blob/bd50cd8ea92f3a560065ea6f0fc795bfb7307ff9/docs/musl-1.2.5-api-coverage.csv).
  This supersedes the older denominator in the harness notes. The census
  distinguishes direct exports from enabled linker wrappers. All three
  standalone archives agree on this inventory. Standalone has no fallback.
- `standalone-15.csv` is a separate experiment, copied from the
  [standalone report and samples](https://github.com/Spaceghost/nelibc/tree/bd50cd8ea92f3a560065ea6f0fc795bfb7307ff9/benchmarks/results/2026-12-27-bak).
  That run compared `6d7ed5b` against `1e2230b` over 15 samples on the
  same machine. Divide each elapsed time by its call count before taking
  the median. The [project integration checks](https://github.com/Spaceghost/nelibc/blob/bd50cd8ea92f3a560065ea6f0fc795bfb7307ff9/docs/integration-gate-20261227.md)
  report standalone libc-test and the ARM runs separately.
