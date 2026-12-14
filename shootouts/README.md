# Nelua ecosystem shootouts

`catalog.json` defines repeatable outside comparisons for every Core project:
the compiler, Nelibc, Nebox, nsh, necc, nelinker, nebuild and neboot. It also
defines end-to-end contracts for Theseus Init, Cascadia and Compiler Studio. The
[shootouts page](https://nelua.tech/shootouts/) publishes verified runs, timing
samples and a coverage tracker. The [performance page](https://nelua.tech/performance/) lists the tasks. The
November 2026 numbers on that page are historical results, not output from this
runner. The complete 10–11 December UTC run contains 11 verified cases and 264 timed
observations. Its evidence lives under
`public/nelua/assets/shootouts/20261210/full/`; the earlier two-case snapshot
under `20261210/` remains available separately.
The 11 December expansion adds common C, Rust and Unix alternatives to six
native cases. Each outside implementation runs the same case contract, and
the page shows every contender's median and full samples. The fastest outside
median determines the overview ratio. Cross-language process startup is part
of the Nelibc/Rust search comparison.

## Shell loops and line counting on 14 December 2026

The `nsh-counter` fixture increments a variable 2,000 times and prints `2000`. The existing `nsh-catalog` fixture combines case patterns, variable lengths and arithmetic and prints `336`. Both invoke the actual `nebox nsh` entry point. RustBox completed the counter and exited with status 2 on the catalog. [RustBox report and two-line example](https://github.com/evaitl/rustbox/issues/4)

The baseline was Nebox `f8e0406` and the candidate was `2598c06`. Both used the standalone x86-64 build, Nelua `4707e21`, Nelibc `167bab4` and Zig 0.17.0. BusyBox 1.38.0 used its static default configuration. Toybox 0.8.15 included its shell. RustBox `9624647` used its default release build for static x86-64 musl. [Multicall build settings](https://github.com/Spaceghost/nebox/blob/bcaf42c1b72707eb959f231e9b738365efef37a4/docs/MULTICALL-BENCHMARK.md)

The Debian shell packages were bash 5.2.15-2+b13, dash 0.5.12-2, ksh93u+m 1.0.4-3, mksh 59c-28+deb12u1, posh 0.14.1, yash 2.52-2 and zsh 5.9-4+b15. Zsh used sh emulation. Bash and Yash used POSIX mode. The line-count case used GNU coreutils 9.1-1 and rust-coreutils 0.0.17-2 alongside the four multicall binaries.

On one i7-9700K core in a Debian bookworm x86-64 container, each case used two warmups per contender and a whole number of order rotations. The counter used 22 rounds, the catalog 20 and `wc` 24. The shell fixtures were executed from files in fresh processes with a temporary home directory, `HISTFILE=/dev/null` and a shared C locale. Linux pidfds report process exit as it occurs. Earlier runs used Python's timed wait, which can add a polling interval. The runner records the method and the comparison script checks it before reporting trends.

The final 6b5535b build includes mountpoint. Its rerun is in the 6b5535b directory. The current directory preserves the earlier 2598c06 measurements. Raw samples and manifests for the baseline and both candidates are in `public/nelua/assets/shootouts/20261214/`. To replay, bind the executables listed for each case in `catalog.json`, pin the runner to one CPU with `taskset`, and pass `--warmups 2` and the corresponding `--rounds` value. [Dated runner and fixtures](https://github.com/Spaceghost/nelua-site/tree/0c5860bc6cdfa966c9af29fc81ebf73fae9fd48e/shootouts)

## Run a case

Run on one otherwise idle Linux host. Build or install the candidate and its
outside comparison there, then supply executable paths with `--bind`. Put the
result directory on the host's work drive. The runner refuses to overwrite a
previous result directory.

```sh
python3 scripts/shootouts.py --list
python3 scripts/shootouts.py --case nebox-wc \
  --bind NEBOX=/path/to/nebox --bind GNU_WC=/usr/bin/wc \
  --out /path/to/artifacts/nebox-wc-YYYYMMDD
python3 scripts/shootouts.py --case nsh-catalog \
  --bind NEBOX=/path/to/nebox --bind DASH=/usr/bin/dash \
  --out /path/to/artifacts/nsh-catalog-YYYYMMDD
python3 scripts/compare-shootouts.py \
  /path/to/artifacts/previous-set /path/to/artifacts/current-set
```

For regular runs, put the bindings in a host-local JSON object and pass
`--bindings-file /path/to/bindings.json --all --out /path/to/new-run-set`.
The file can point to prebuilt binaries and guest launchers without putting
machine-specific paths in this repository. `--bind` values override entries
from that file. `--all` runs all catalog cases when every binding is supplied. Use `--rounds` and
`--warmups` to change the defaults of 11 measured rounds and one warmup. The
participant order rotates each round. Every process gets `LC_ALL=C`, `LANG=C`,
`TZ=UTC` and `CCACHE_DISABLE=1`. The compile cases use distinct output and
cache paths per round. A benchmark process is timed; its correctness checks
run outside that interval. The ratio is **fastest outside median ÷ fastest
Nelua median**, so values above one favor Nelua.

The runner writes `manifest.json` with the host, tool file hashes, fixture
hashes and exact case commands; `samples.csv` with every timed observation;
and `summary.json` only after every participant produces the expected result.
`failure.json` explains an incomplete run. `index.json` lists verified and
failed cases. Retain the complete directory when publishing a number. A
published summary should link to its raw run and identify the exact tool
revisions or release packages in surrounding notes; binary hashes alone do
not explain how a tool was built.

## Publish verified results

Run `scripts/publish-shootouts.py` from the site repository, passing each case
directory with `--run`. Pass `--provenance shootouts/provenance-20261210.json`
for this suite so guest image and browser compiler bundle hashes are included.
The script verifies sample count, matching output,
exit status, participant identities, medians and ratio, then copies the exact
sample CSV and summary JSON into the chosen `--out` directory. It
also writes a public manifest with CPU, fixture and tool hashes but without
host-local paths, plus `src/content/shootout-results.json` for the visual page.
Keep the original run directory in durable artifact storage. Review the build
provenance before publishing a new case. Render the site with `npm run render`
and deploy after the checks pass.

The comparison report shows the change in the outside/Nelua ratio and which
bound tool hashes changed. It refuses a trend when the case definition, input
hashes, controlled environment, CPU model or platform differs. A ratio change
on its own is not proof that one implementation changed; inspect the paired
medians and tool identities before drawing that conclusion.

## Case contracts

| Project | Bindings | Matched work and outside implementation |
| --- | --- | --- |
| Compiler | `NELUA_FORK`, `NELUA_UPSTREAM`, `CC` | Build the committed Nelua matrix program with the same C compiler and run both outputs. |
| Nelibc | `NELIBC_BENCH`, `GLIBC_BENCH`, `MUSL_BENCH`, `RUST_MEMMEM` | Search the same alternating 65,536-byte haystack 10,000 times for an absent two-byte needle. C implementations use `memmem`; Rust uses `memchr::memmem::find` 2.8.4. |
| Nebox | `NEBOX`, `GNU_WC`, `BUSYBOX`, `TOYBOX`, `RUSTBOX`, `UUTILS_WC` | Count the same generated 47,135-line file with `wc -l`; Rustbox's space-padded count is normalized after timing. |
| nsh | `NEBOX`, `DASH`, `BASH`, `BUSYBOX`, `MKSH` | Run the committed POSIX shell script with all five shells. |
| necc | `NECC`, `TCC`, `GCC`, `ZIG`, `CC` | Compile the same C source to an object; link each object with `CC` and run it outside the timed interval. |
| nelinker | `NELINKER`, `LD_LLD`, `LD_BFD`, `LD_GOLD`, `MOLD`, `CC` | Link the same two static ELF objects and check their exit status. |
| nebuild | `NEBUILD`, `NINJA`, `MAKE`, `TURTLE`, `SAMURAI` | Prime equivalent 2,048-rule graphs, then time an unchanged target and compare its contents. |
| neboot | `NEBOOT_LAUNCH`, `REFERENCE_BOOT_LAUNCH`, `BOOT_FIXTURE` | Reach the same guest-ready marker using two EFI boot paths with the same firmware, kernel, initramfs and VM settings. |
| Theseus Init | `THESEUS_LAUNCH`, `OPENRC_LAUNCH`, `BOOT_FIXTURE` | Boot the same guest to a working shell with Theseus or OpenRC as init. |
| Cascadia | `CASCADIA_WORKFLOW`, `REFERENCE_DEV_WORKFLOW`, `GUEST_FIXTURE` | Boot a fresh developer guest, compile the same Nelua source and run it. |
| Compiler Studio | `STUDIO_BROWSER`, `REFERENCE_BROWSER` | Build the committed Nelua source to Wasm in the same headless browser and browser C toolchain. |

For Nelibc, compile the three C executables from the committed C file. Keep
the loop count and source identical. The volatile function pointer prevents the
C compiler from hoisting the search out of the loop. The Rust fixture uses a
volatile function-pointer read and `black_box` for the same purpose.
`NELIBC_BENCH` must use the standalone Nelibc profile, while the other C
binaries use glibc and musl.
The standard runtime's startup is included in this process-level case; use the
existing Nelibc microbenchmarks when isolating only the call itself.

The added Rust binaries came from Rustbox `96246479e9756ef7dbe0a00557c6f9e731ca2582`,
Rust Coreutils `b11abfd710028f71b078ecd5ae2a6221c368743f`, and
`turtle-build` 0.5.19. The Rust memory search uses `memchr` 2.8.4 as pinned in
`fixtures/rust-memmem/Cargo.lock`. Samurai came from
`b37524dbb762adfd140e5c306fc4b1aa258971bf`. The refreshed necc and
nebuild binaries use `e880398bf744ef32f54460740c364c60de3aed44` and
`83f35eebf291dc98f6ee5b382cc3134b75f67d61`, respectively. The benchmark
host used BusyBox 1.35.0, Toybox 0.8.9, mksh R59 and mold 1.10.1. Public
manifests bind each run to the exact executable hashes; dated raw directories
are retained in `/srv/ai/artifacts/nelua-shootouts/20261211/raw` on Bak.
Nelibc revision `18d978a18faeb31b8cab1a6bfe424ca853559d13` uses an AVX2
two-byte search for inputs with at least 4,096 candidate positions when both
the CPU and operating system support YMM registers. Short inputs and SSE2-only
builds retain the SSE2 path.
The [matched pre-AVX2 run](../public/nelua/assets/shootouts/20261211/baseline/nelibc-memmem/samples.csv)
and [final run](../public/nelua/assets/shootouts/20261211/expanded/nelibc-memmem/samples.csv)
use the same catalog case and host. Their Nelibc medians are 29.885 ms and
20.105 ms across 11 rounds, respectively; the latter is 1.49× faster.

For neboot, the two launcher paths are executable scripts. Each must create a
fresh guest from the same `BOOT_FIXTURE` file, wait for the guest-ready marker,
exit successfully and print only `NELUA_SHOOTOUT_READY` followed by a newline.
The fixture should record firmware, kernel and initramfs hashes, machine type,
memory, CPU and accelerator. This case measures full launch to guest readiness;
EFI handoff is a separate phase and must not be substituted for it. These
launcher implementations are in `shootouts/launchers/`; fixture JSON and boot
images remain host-local and are identified by hashes in the public manifests.

The Theseus launchers use the same guest fixture as neboot but change only the
init path. Cascadia launchers use the same released Core developer kernel and
initramfs, VM settings, Nelua compiler and C backend. One boots Theseus as
PID 1; the control boots a direct Linux shell from that same image. Both
transfer, compile and run `fixtures/matmul.nelua` in each fresh guest, and
print only its result. This measures the cost of the Cascadia developer
workflow, including startup; the control is a direct-shell baseline rather
than a different Linux distribution.
The browser launchers use isolated cold browser profiles, the same Chromium,
Studio frontend and worker, Clang/Wasm assets, source and optimization setting.
The compared compiler bundles are the Spaceghost fork and upstream Nelua.
They require a local HTTP server and browser/toolchain assets on the benchmark
host. The catalog marks a run incomplete until bindings are supplied and
outputs match.

## Refresh cadence

Run on a dedicated self-hosted benchmark machine after a Core release and after
updating outside tools, then at least weekly while those tool versions stay
current. Keep the same host and workload when reporting a trend. Run the
catalog validation in any checkout with `--list`; it needs no toolchain. The
site does not automatically replace a dated number: review the run's inputs,
correctness and individual samples before updating the number and date
together. The browser and guest cases are separate from the native Core cases
because their launchers and artifact requirements differ.
