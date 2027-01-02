# Matched runtime comparison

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

## Three runtime pairs

Each pair runs the same source with the runtime alone and with the
matching Nelibc archive. The glibc 2.36 build uses GCC 12.2 and shared
libraries. Zig cc with musl and CosmoCC both link statically. The consumer
uses `-O2 -fno-builtin`. The Zig/musl link uses the same 26 wrapper flags
as the tested archive. See [manifest.json](manifest.json) for exact
commands, compiler versions, binary sizes and hashes.

```sh
make lib-gcc lib-zig-musl lib-cosmo
export LC_ALL=C
export ZIG_GLOBAL_CACHE_DIR="$PWD/build/comparison-zig-cache"
python3 -B benchmarks/comparison/conformance.py \
  --source "$LIBC_TEST" --out build/runtime-tests \
  --zig "$ZIG" --cosmocc "$COSMOCC" --ape-loader "$TMPDIR/.ape-1.10"
python3 -B benchmarks/comparison/run.py --out build/pairs \
  --zig "$ZIG" --cosmocc "$COSMOCC" --pairs 7 --cpu 0
```

The APE loader supplied by Cosmopolitan was checked against its packaged
`ape-x86_64.elf`. The [test outcomes](conformance.json) record the status
of all 343 planned programs for each build. Compilation failures, link
failures, timeouts and other failures all stay in the denominator.
The native supervisor runs with a 100 KiB stack limit and five-second
timeout per test. [deltas.json](deltas.json) lists programs whose pass
status changed. These pairs use the underlying runtime's headers. The
[standalone outcomes](standalone.json) use Nelibc's own headers and
include all 78 API files as well as the separate runtime results.

The [C consumer](https://github.com/Spaceghost/nelibc/blob/6138a501110859166af571f349f3aa043da7944b/benchmarks/comparison/consumer.c)
runs its [correctness checks](checks.json) before timing. The driver rotates
the three profiles and alternates the order within each pair. The
[raw file](raw.csv) records every pair. In the [summary](summary.csv)
the two time columns are separate medians in nanoseconds per operation.
Speedup is the median of the seven baseline-to-Nelibc ratios. The range
is their observed minimum and maximum. A range entirely above one means
all seven comparisons favored the linked program. Both timings include
any wrapper overhead. A delegated function still comes from the runtime.

## Name coverage

The census compares global archive definitions with the 1,502 function
names in the musl 1.2.5 inventory. Rebuild all three standalone archives
with `make lib-standalone-gcc lib-standalone-zig lib-standalone-tcc`.
Use the patched mob TinyCC 0.9.28rc for the last target. With `SITE`
pointing to [the site checkout](https://github.com/Spaceghost/nelua-site),
run these commands before moving or sanitizing the original artifacts.

```sh
python3 -B "$SITE/scripts/nelibc-runtime-census.py" --root "$PWD" \
  --results build/pairs --zig-cache "$ZIG_GLOBAL_CACHE_DIR" \
  --cosmo-library "${COSMOCC%/bin/*}/x86_64-linux-cosmo/lib/libcosmo.a" \
  --standalone
python3 -B "$SITE/scripts/coverage.py" "$PWD" --comparison build/pairs \
  --public-census /nelua/assets/comparison-20270102/coverage.json \
  --out build/pairs/nelibc-coverage-profiles.json
```

[coverage.json](coverage.json) includes direct exports, active linker
wrappers and the union with each runtime. Companion archives supply
some math symbols. All three standalone archives must agree on the
reference names. This census measures presence only. The downloadable
index rewrites its relative site prefix for the two public addresses.
The manifest records the digest of the original index under `/nelua/`.

The [standalone formatting comparison](format-15.csv) uses 15 alternating
samples and a separate harness. Its [method and source revisions](https://github.com/Spaceghost/nelibc/blob/main/benchmarks/results/2027-01-02-bak/README.md)
also cover diagnostics, catalogs, paths and signals.
See the [FTLC comparison](../ftlc-20270102/reproduce.md) for the fourth
runtime pair and the six compiler builds.
