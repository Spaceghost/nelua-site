# Nelibc paired measurements on 2 January 2027

We ran [Nelibc 48e9117](https://github.com/Spaceghost/nelibc/tree/48e9117569c03a3a2e6b4bef686f0497c0275a22)
and [Nelua 3c6ac095](https://github.com/Spaceghost/nelua/commit/3c6ac0956149655597f67ecad17348a1ae6a1618)
as an unprivileged user in the Debian 12 nelibc-writ guest on bak.
The timing loops used logical CPU 0 of an Intel Core i5-10400. The
host was shared. See [manifest.json](manifest.json) for run timestamps,
compiler versions, load averages, archive hashes and data digests.

## Runtime pairs

Use a clean checkout with GCC 12.2, glibc 2.36, Zig 0.17.0, TinyCC
0.9.28rc with Nelibc's x87 patch, CosmoCC 4.0.2 and FTLC 0.6.2 for
x86-64 Linux. Set NELUA, ZIG, TCC, TCC_LIBTCC1, COSMOCC and FTLC to
the corresponding commands or paths. Set LIBC_TEST to a checkout with
commit 63e36e934e8f2bedf645303a90b64098e2af6c8f.

```sh
export FTLCFLAGS=-O3 LC_ALL=C
make -j2 smoke-ftlc smoke-ftlc-dlopen
python3 -B benchmarks/comparison/run.py --profile ftlc --ftlc "$FTLC" \
  --out build/ftlc-pairs --pairs 7 --cpu 0
make int-shootout-ftlc FTLC_BENCH_CPU=0
python3 -B benchmarks/comparison/conformance.py --profile ftlc \
  --source "$LIBC_TEST" --out build/ftlc-tests --ftlc "$FTLC"
make -j3 lib-gcc lib-zig lib-zig-musl lib-cosmo lib-tcc
python3 -B benchmarks/comparison/run.py --out build/other-pairs \
  --pairs 7 --cpu 0 --zig "$ZIG" --cosmocc "$COSMOCC"
```

Each pair runs the same consumer before and after linking the archive.
The driver alternates execution order. Each of the eight executables
passed 1,995 checks. The comparison measures whole programs, including
compiler builtins in FTLC and functions delegated to the host. The
[FTLC pairs](raw.csv) ran separately from the [other pairs](other-raw.csv).
For each case, speedup is the median of seven baseline/linked ratios.
The page converts that ratio into a change in time. A consistent win or
loss requires all seven ratios to fall on the same side of 1.

The [FTLC conformance data](conformance.json) retains every case status,
including tests that did not compile. The [archive inventory](coverage.json)
counts matching Nelua declarations and FTLC definitions against the musl
1.2.5 list. The [mixed-base integer test](integers.csv) is a separate run.

## Compiler builds

```sh
python3 -B benchmarks/comparison/build_times.py --cpu 0 --rounds 12 \
  --zig "$ZIG" --tcc "$TCC" --libtcc1 "$TCC_LIBTCC1" \
  --cosmocc "$COSMOCC" --ftlc "$FTLC" --out build/build-times
```

[Samples](builds.csv) cover the C consumer compile and link using prebuilt
archives. The driver rotates build order after one warm-up round.
The separate libcBench dashboard measures isolated functions on hosted
runners and links to its own machine and run data.
