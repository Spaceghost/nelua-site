# Nelibc coverage and behavior on 2 January 2027

The [API inventory](https://github.com/Spaceghost/nelibc/blob/4e203a95f67510c7fae6881bdc29968a13965df7/docs/musl-1.2.5-api-coverage.csv)
lists 1,502 names from musl 1.2.5. The [manifest](manifest.json)
records the archive checksums, toolchains and revisions. The name count
does not measure behavior.

The three standalone builds and the monetary tests ran at
[`a6051ad`](https://github.com/Spaceghost/nelibc/tree/a6051adbff5d3f98466cab26d5cd50c846516596).
The archive scan and paired tests used the same binaries with the
updated inventory at
[`4e203a9`](https://github.com/Spaceghost/nelibc/tree/4e203a95f67510c7fae6881bdc29968a13965df7).
The latter commit added the refreshed API audit, documentation and
an example without changing library code. Both machines used the
[Nelua fork](https://github.com/Spaceghost/nelua/commit/3c6ac0956149655597f67ecad17348a1ae6a1618).

## Inspect a build

Run inside a Linux x86-64 build environment as an unprivileged user.
Use the [quickstart](https://github.com/Spaceghost/nelibc/blob/4e203a95f67510c7fae6881bdc29968a13965df7/docs/quickstart.md)
to set the toolchain paths. Set `SITE` to the nelua-site checkout,
`OUT` to a fresh directory outside the Nelibc checkout, `LIBC_TEST` to
libc-test at `63e36e934e8f2bedf645303a90b64098e2af6c8f`, and
`ZIG_GLOBAL_CACHE_DIR` to a cache dedicated to this comparison.
Set `COSMO_LIB` to the toolchain’s x86-64 libcosmo.a and `APE_LOADER`
to its native APE loader.

```sh
make lib-gcc lib-zig lib-zig-musl lib-tcc lib-cosmo
make lib-standalone-gcc lib-standalone-zig lib-standalone-tcc
python3 -B benchmarks/comparison/run.py --build-only --out "$OUT" \
    --zig "$ZIG" --cosmocc "$COSMOCC" --cpu 0
python3 -B "$SITE/scripts/nelibc-runtime-census.py" --root . \
    --results "$OUT" --zig-cache "$ZIG_GLOBAL_CACHE_DIR" \
    --cosmo-library "$COSMO_LIB" --standalone
python3 -B "$SITE/scripts/coverage.py" . --comparison "$OUT" \
    --public-census /nelua/assets/comparison-20270102-locales/coverage.json \
    --out "$OUT/nelibc-coverage-profiles.json"
python3 -B benchmarks/comparison/conformance.py --source "$LIBC_TEST" \
    --out "$OUT/paired" --zig "$ZIG" --cosmocc "$COSMOCC" \
    --ape-loader "$APE_LOADER"
```

[The paired outcomes](conformance.json) use each runtime’s own headers
on both sides. The comparison keeps the native libc-test supervisor,
100 KiB stack limit and five-second test timeout. Public results retain
the status of every case. [The changes](deltas.json) list results that
crossed the pass threshold.

## Standalone programs

```sh
make -k libc-test-standalone-gcc libc-test-standalone-zig LIBC_TEST="$LIBC_TEST"
make smoke-locale smoke-monetary smoke-catalog-gnu diff-monetary
```

Standalone programs use Nelibc’s own headers. The two sets of
[outcomes from bak](standalone.json) and [Fedora](fedora.json) contain
each runtime result, each API compilation result and isolated-header
counts. The [integration report](https://github.com/Spaceghost/nelibc/blob/4e203a95f67510c7fae6881bdc29968a13965df7/docs/integration-gate-20270102-locales.md)
describes the extra Btrfs failure on Fedora. The [price benchmark](https://github.com/Spaceghost/nelibc/blob/4e203a95f67510c7fae6881bdc29968a13965df7/benchmarks/results/2027-01-02-locales/README.md)
includes commands for collecting the [Fedora](monetary-fedora.csv) and
[bak](monetary-bak.csv) samples.
