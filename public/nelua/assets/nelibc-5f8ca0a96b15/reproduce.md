# Nelibc runtime and compiler measurements · 2 January 2027 UTC

[Revision 5f8ca0a9](https://github.com/Spaceghost/nelibc/tree/5f8ca0a96b154d3bba4a19847e15f496b57069e6)
ran as an unprivileged user on bak, a Debian 12 guest on an Intel Core
i5-10400. The timing process used CPU 0. The [manifest](manifest.json)
lists the compiler versions, archive hashes, Nelua and libc-test revisions
and the checksum of each input to the charts.

## Repeat the run

Use [the comparison guide at the measured revision](https://github.com/Spaceghost/nelibc/blob/5f8ca0a96b154d3bba4a19847e15f496b57069e6/benchmarks/comparison/README.md)
to prepare the toolchains. Start with a clean checkout. Set `NELUA` to
[the compiler fork](https://github.com/Spaceghost/nelua/commit/3c6ac0956149655597f67ecad17348a1ae6a1618),
`LIBC_TEST` to libc-test at `63e36e934e8f2bedf645303a90b64098e2af6c8f`,
and set `ZIG`, `COSMOCC`, `TCC`, `TCC_LIBTCC1` and `FTLC` to the matching
tools. FTLC 0.6.2 ran the static and experimental loader checks.

```sh
export LC_ALL=C FTLCFLAGS=-O3
make -j2 smoke-ftlc smoke-ftlc-dlopen
make int-shootout-ftlc FTLC_BENCH_CPU=0
make -j3 lib-gcc lib-zig lib-zig-musl lib-cosmo lib-tcc
bench=benchmarks/comparison
python3 -B "$bench/conformance.py" --profile ftlc --source "$LIBC_TEST" \
    --out build/ftlc-tests --ftlc "$FTLC"
python3 -B "$bench/run.py" --profile ftlc --ftlc "$FTLC" \
    --out build/ftlc-pairs --pairs 7 --cpu 0
python3 -B "$bench/run.py" --out build/other-pairs --pairs 7 \
    --cpu 0 --zig "$ZIG" --cosmocc "$COSMOCC"
python3 -B "$bench/build_times.py" --cpu 0 --rounds 12 --out build/build-times
```

## Read the results

The [FTLC pairs](raw.csv) and [other three runtime pairs](other-raw.csv)
use the same Nelua program translated to C before timing.
Each case has seven baseline and linked timings
with alternating run order. The chart reports the median of the seven
ratios. A case counts as faster or slower when all seven pairs agree.

The [compiler comparison](builds.csv) records twelve rounds after one
warm-up, including compilation and linking with prebuilt archives.
The [coverage and conformance run](../comparison-20270102-locales/reproduce.md)
has its own revisions for the archive scan and the standalone tests.
