# FTLC and compiler measurements

Measured on January 2, 2027 UTC in the Debian 12.15 Incus guest
`nelibc-writ` on bak. The timings use logical CPU 0 of an Intel Core
i5-10400 at 2.90 GHz. The host is shared. The programs use
[Nelibc `6138a50`](https://github.com/Spaceghost/nelibc/tree/6138a501110859166af571f349f3aa043da7944b),
[Spaceghost's Nelua fork `3c6ac095`](https://github.com/Spaceghost/nelua/commit/3c6ac0956149655597f67ecad17348a1ae6a1618)
and [libc-test `63e36e9`](https://repo.or.cz/libc-test.git/tree/63e36e934e8f2bedf645303a90b64098e2af6c8f).

Run the commands as an unprivileged user in a clean Nelibc checkout.
Set `NELUA` to the fork with its cache option, `ZIG` to Zig 0.17.0,
`COSMOCC` to Cosmopolitan 4.0.2's `x86_64-unknown-cosmo-cc` driver and
`LIBC_TEST` to the pinned checkout. Use an empty directory for each
result set. Keep other builds off the benchmark CPU during timing.

Use FTLC 0.4.26 for x86-64 Linux. The default runtime needs AVX2.
See the [build guide](https://github.com/Spaceghost/nelibc/blob/6138a501110859166af571f349f3aa043da7944b/docs/ftlc.md)
for the older CPU configuration. These measurements used the default
CPU and explicitly set `FTLCFLAGS=-O3` for all three comparison drivers.

## One runtime pair

```sh
export LC_ALL=C FTLCFLAGS=-O3
make smoke-ftlc dogfood-ftlc
python3 -B benchmarks/comparison/conformance.py --profile ftlc \
  --source "$LIBC_TEST" --out build/ftlc-tests --ftlc "$FTLC"
python3 -B benchmarks/comparison/run.py --profile ftlc --ftlc "$FTLC" \
  --out build/ftlc-pairs --pairs 7 --cpu 0
make int-shootout-ftlc FTLC_BENCH_CPU=0
```

[The two executables](checks.json) use the same C program and FTLC
runtime. Only the second program links the Nelibc archive. The
driver checks the decoded assembly for retained memory, parsing
and string routines. FTLC keeps its own builtins enabled. Timing
differences apply to the linked program as a whole.

The [raw data](raw.csv) contains seven alternating pairs for each
of 57 inputs. The [summary](summary.csv) reports medians in nanoseconds
and the median, minimum and maximum ratios of baseline time divided by
linked time. [integers.csv](integers.csv) is a separate five-sample
mixed-base parser experiment. Each [libc-test result](conformance.json)
uses FTLC's headers and is counted even if the test fails to build.
The native supervisor uses the same timeout and stack limit as the
[other runtime pairs](../comparison-20270102/reproduce.md).

[The inventory](coverage.json) counts only functions in the musl 1.2.5
list that have both a public Nelua declaration and an FTLC definition
in the same archive member. No ELF census of the FTLC runtime was used.
A name outside this archive may still be available from FTLC.

## Compiler builds

Set `TCC` to the patched mob TinyCC 0.9.28rc, `TCC_LIBTCC1` to its
corresponding runtime archive and `FTLC` to the FTLC executable. GCC
12.2 is on the path. Use the same warmed Zig cache as the runtime pairs.

```sh
make lib-gcc lib-zig lib-tcc lib-zig-musl lib-cosmo lib-ftlc
python3 -B benchmarks/comparison/build_times.py --cpu 0 --rounds 12 \
  --zig "$ZIG" --tcc "$TCC" --libtcc1 "$TCC_LIBTCC1" \
  --cosmocc "$COSMOCC" --ftlc "$FTLC" --out build/compiler-times
```

[builds.csv](builds.csv) records 12 rounds after one excluded warm-up
per compiler. Each round starts with a fresh copy of the same source bytes
and rotates the starting compiler. Timing covers compilation and linking
against a prebuilt archive. TinyCC compiles the C and Zig cc links it.
The timer excludes copying the source, generating the archive and checking
the executable. Every executable must pass the same checks. As-built file
sizes reflect different debugging defaults, runtimes and static or dynamic
linkage. The [manifest](manifest.json) records the archive and source
digests, tool versions and commands. FTLC objects can include local build
paths, so a different directory may change the archive hash.
