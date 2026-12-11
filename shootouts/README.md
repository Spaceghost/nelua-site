# Nelua ecosystem shootouts

`catalog.json` defines one repeatable outside comparison for every Core project:
the compiler, Nelibc, Nebox, nsh, necc, nelinker, nebuild and neboot. It also
defines end-to-end contracts for Theseus Init, Cascadia and Compiler Studio. The
[shootouts page](https://nelua.tech/shootouts/) publishes verified runs, timing
samples and a coverage tracker. The [performance page](https://nelua.tech/performance/) lists the tasks. The
November 2026 numbers on that page are historical results, not output from this
runner. The complete 10–11 December UTC run contains 11 verified cases and 264 timed
observations. Its evidence lives under
`public/nelua/assets/shootouts/20261210/full/`; the earlier two-case snapshot
under `20261210/` remains available separately.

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
| Nelibc | `NELIBC_BENCH`, `GLIBC_BENCH`, `MUSL_BENCH` | Run binaries built from `fixtures/memmem.c` with the same optimization and target settings. Record the build commands beside the run. |
| Nebox | `NEBOX`, `GNU_WC` | Count the same generated 47,135-line file with `wc -l`. |
| nsh | `NEBOX`, `DASH` | Run the committed POSIX shell script with Nebox `sh` and dash. |
| necc | `NECC`, `TCC`, `GCC`, `CC` | Compile the same C source to an object; link each object with `CC` and run it outside the timed interval. |
| nelinker | `NELINKER`, `LD_LLD`, `CC` | Link the same two static ELF objects and check their exit status. |
| nebuild | `NEBUILD`, `NINJA` | Prime equivalent 2,048-rule graphs, then time an unchanged target and compare its contents. |
| neboot | `NEBOOT_LAUNCH`, `REFERENCE_BOOT_LAUNCH`, `BOOT_FIXTURE` | Reach the same guest-ready marker using two EFI boot paths with the same firmware, kernel, initramfs and VM settings. |
| Theseus Init | `THESEUS_LAUNCH`, `OPENRC_LAUNCH`, `BOOT_FIXTURE` | Boot the same guest to a working shell with Theseus or OpenRC as init. |
| Cascadia | `CASCADIA_WORKFLOW`, `REFERENCE_DEV_WORKFLOW`, `GUEST_FIXTURE` | Boot a fresh developer guest, compile the same Nelua source and run it. |
| Compiler Studio | `STUDIO_BROWSER`, `REFERENCE_BROWSER` | Build the committed Nelua source to Wasm in the same headless browser and browser C toolchain. |

For Nelibc, compile all three executables from the committed C file. Keep the
loop count and source identical. The volatile function pointer prevents the C
compiler from hoisting the search out of the loop. `NELIBC_BENCH` must use the
standalone Nelibc profile, while the two outside binaries use glibc and musl.
The standard runtime's startup is included in this process-level case; use the
existing Nelibc microbenchmarks when isolating only the call itself.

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
