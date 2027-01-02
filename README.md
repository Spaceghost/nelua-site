# nelua-site

The pages at [nelua.tech](https://nelua.tech/) and [spacegho.st/nelua](https://spacegho.st/nelua/) cover the Nelua
compiler fork, nelibc, nebox, necc, nelinker, nebuild, and neboot. Workshop
covers projects built on Core, including Theseus Init and Cascadia's developer
image. World covers the wider Nelua community.

The [Core shootout catalog](shootouts/README.md) defines repeatable comparisons
against outside implementations for every Core project. Run its cases on a
controlled Linux host and retain the raw result directories before updating
performance claims on the site.

## Layout

```
src/site.imba            shared page layout and static HTML renderer
src/navigation.imba      site menu, project shortcuts and repository links
src/styles/navigation.imba  header layout and dropdown styles
src/site-menu.imba       keyboard dismissal and current section highlighting
src/project-guide.imba   project introductions, figures, shortcuts and code samples
src/project-art.imba     SVG project diagrams drawn by the Imba renderer
src/project-results.imba  boot, shell and command inventory measurements
src/project-tools.imba   code copying and keyboard access to scrolling regions
src/nsh-session.imba     optional playback of the shell example
src/pages/               Imba source for every public page
src/content/             compiler documentation snapshots and generated guide fragments
src/community/           community index and account controls in Imba
src/explorer.imba        Nelibc coverage explorer
src/styles/              shared and page styles in Imba
public/nelua/            committed HTML, CSS, JavaScript and recorded data
public/_headers          caching and security headers for the asset route
legacy/                  earlier field-notes site, outside the served directory
```

Cloudflare serves the committed files from `public/` as static assets. The
separate community API is documented below.

## Work on it

```sh
npm ci
npm run build
python3 -m http.server 8080 --directory public   # http://localhost:8080/nelua/
```

Edit pages and browser behavior under `src/`. Run `npm run build` and commit
the source and generated changes together. `npm run render` is enough for
page, style and content-only edits once the browser bundles exist. Run
`npm run ui:build` after editing the smaller browser entry points in `src/`.

Run `npm run check` to stage the site with Wrangler's dry run and check the
navigation in both URL layouts. The Imba checks follow the links in each
header, including section anchors on parent pages. They also check the
project diagrams, workload controls, section links and code samples.

## Project pages

The introductions and charts render in Imba at build time. The workload
selector uses native radio buttons and `src/styles/projects.imba` so the
numbers remain accessible without JavaScript. Keep the machine, date and
workload beside each result. Use the same rows as the detailed table, or
derive the values from the corresponding recorded run.

Use `snippet` for copyable code. It renders the source as text so annotations
such as `<owned>` survive the HTML renderer. The shell replay illustrates
command editing. It runs locally and never executes the displayed commands.

## Compiler Studio

The Studio uses the real Nelua C generator built with Emscripten and a separate
Clang/LLD toolchain built for WebAssembly by YoWASP. Imba renders the page and
runs the editor, styles, and compiler worker. The worker uses an in-memory
filesystem. Running a program uses a separate WASI instance limited to console
I/O. The first Wasm build loads the larger same-origin Clang assets.

```sh
npm run studio:build
npm run render
```

For a toolchain update, build the pinned Spaceghost compiler revision and
browser assets with Emscripten and Zig, then build and render the site.

```sh
examples/studio/build-toolchain.sh ../nelua <compiler-revision>
npm run studio:build
npm run render
```

The Studio accepts one Nelua source file plus the bundled libraries. The
browser target and standard C headers are available. Native platform APIs and
external libraries require a local toolchain. See the published toolchain
notice for licenses, source, and packaging details.

## Refresh the Learn documentation

The Learn section renders the compiler's Markdown guides at the Git revision
recorded in `src/content/learn/REVISION`. The snapshot retains the compiler
license and links to the corresponding upstream pages and pinned fork source.
The site builds the guides, contents lists and search index from local files.

```sh
npm run learn:refresh -- ../nelua <compiler-revision>
npm run render
```

Commit the snapshot and the generated assets together. Check the guide links
and search on `/nelua/learn/` in a local preview.

## Refresh the numbers

- The coverage explorer reads `public/nelua/assets/nelibc-coverage-profiles.json`. After running the runtime census on the build host, run `python3 scripts/coverage.py /path/to/nelibc --comparison /path/to/raw/run --public-census /nelua/assets/comparison-DATE/coverage.json`. Use the raw manifest with accessible archive paths. The generator verifies archive hashes, wrapper flags and symbol counts. The original CSV-based view remains downloadable as `nelibc-coverage.json`.
- nebox: applet list, case count and binary size come from the last recorded
  container run in the nebox repository's commit messages.
- Compiler: the additions list mirrors "Fork additions" in the fork's README.

To refresh the syntax guide and its table of contents from the canonical
compiler checkout, run the following commands and commit both sets of outputs:

```sh
npm run guide -- ../nelua-lang/docs/pages/syntax-extensions.md
npm run render
```

## Theseus browser demo

Use `npx wrangler dev` to preview `/nelua/init/`. QEMU's WebAssembly
threads require the cross-origin isolation headers in `public/_headers`.
The emulator, firmware, kernel and initramfs load when the visitor starts
the VM. The guest has no network device.

The demo controller is in `src/theseus-demo.imba`. The boot assets under
`public/nelua/init/vm/` are served directly, with source and license
references in `NOTICES.txt`. To refresh the guest, build Nebox with Theseus
enabled, package the binary alone with `write_initramfs` from Nebox's
`tests/theseus_boot.py`, then compress the archive with `gzip -n`. Test the
new image by running the mount example from the browser console.

## Deploy

Deploy from a checkout containing the committed static assets:

```sh
npm run check
npm run deploy
```

Wrangler assembles `build/site/` from `public/nelua/` and uploads it to the `nelua-site` Worker. Its custom
domain serves pages at the root of `nelua.tech`, and its two path routes serve `spacegho.st/nelua`
and its subpages. One deploy updates both addresses. The renderer writes both
homepages from the same source. Keep both path routes until the owner retires
the old address. GitHub sign-in still uses that address.

## Refresh the matched libc comparison

The [Nelibc page](https://nelua.tech/nelibc/), coverage explorer and
[performance overview](https://nelua.tech/performance/) read their
measurements through `src/nelibc-data.imba` and `src/nelibc-ftlc.imba`.
The page sources live in `src/pages/nelibc*.imba`. Keep the following
runs independent. A new compiler benchmark should leave the dates and
revision links on older experiments intact.

| Results | Input under `public/nelua/` | How to refresh |
| --- | --- | --- |
| Archive coverage, paired libc-test results and the explorer | `assets/comparison-20270102-locales/` and `assets/nelibc-coverage-profiles.json` | Follow the [coverage recipe](public/nelua/assets/comparison-20270102-locales/reproduce.md) before removing the build directories. |
| Standalone behavior and price formatting | The same directory, with a separate code revision, outcomes and raw samples for Fedora and bak | Rebuild the three standalone archives, run libc-test with GCC and Zig and record the [price samples](https://github.com/Spaceghost/nelibc/blob/4e203a95f67510c7fae6881bdc29968a13965df7/benchmarks/results/2027-01-02-locales/README.md) on each guest. |
| Paired timings, compiler builds and FTLC | `assets/nelibc-current.json` selects a `nelibc-<revision>` directory | Collect all four pairs and six compiler builds from one revision. See the [January commands](public/nelua/assets/nelibc-4cea1be5f9d1/reproduce.md). |
| Message formatting before and after | `assets/comparison-20270102/` | Preserve the [original run](public/nelua/assets/comparison-20270102/reproduce.md), including its explorer and both source revisions. |
| libcBench dashboard | `nelibc/performance/runs.json` and each run’s JSON report | Import a completed report with results for x86-64, AArch64, ARMv7 and FTLC. |

1. Keep each new snapshot in its own directory. Verify the checkout, CPU,
   compiler, archive hashes and libc-test revision. Strip machine paths and
   publish only the data used by the charts. Record headers and runtime
   failures even when the target exits unsuccessfully.
2. For a new census, verify Zig's companion archives and the wrappers enabled
   in the link command. All three standalone builds must supply the same
   names in the reference inventory. [Generate the explorer](#refresh-the-numbers)
   while the real archives are available. Update the coverage directory,
   dated links and evidence references together.
3. For new timings, publish the files and manifest before updating the
   directory in `nelibc-current.json`. The renderer checks hashes, recomputes
   medians and paired ranges, and reconciles symbol and test counts.
4. Run `npm run build` and `npm run check` in the build environment. The Imba
   checks inspect both URL layouts, chart controls, local links, test data
   and the selected inventory. Commit the data, sources and affected
   rendered files together.

## Community source index

[spacegho.st/nelua/community](https://spacegho.st/nelua/community/) ranks indexed
public repository owners by current original `.nelua` source lines. The dated
snapshot includes pinned commits, per-file blob identities, generated/vendor
exclusions, exact deduplication, source totals and failed collection requests.

The page and its profile thumbnails are same-origin static assets. It uses the
site's system-font policy and existing strict CSP; no external browser fetches
or inline styles/scripts are needed. Public source attribution is to repository
owners. Refresh with a task-specific cache directory:

```sh
python3 scripts/community-update.py --candidates scripts/community-candidates.json --output public/nelua/community/data.json --cache-dir "$COMMUNITY_CACHE_DIR"
python3 scripts/community-assets.py --directory public/nelua/community --no-fonts
```

The snapshot is a current indexed sample, not an exhaustive GitHub census.
Numbers and snapshot date travel together in `data.json`.

### Daily refresh

[GitHub Actions](https://github.com/Spaceghost/nelua-site/actions/workflows/community.yml)
refreshes the index daily at **07:17 America/Los_Angeles**, including daylight
saving time. `workflow_dispatch` also provides a Run workflow button. The job
uses the existing admitted `fedora-std` self-hosted pool, with the `nelua-site`
repository label, owner-only actor admission, no fork events, serialized runs,
and no hosted fallback. The former Bak cron entry is removed during migration;
its launcher remains available for attended public-only maintenance.

Refreshes run once daily. A prominent notice above the repository choices
states the 7:17 a.m. Pacific schedule; new projects and saved changes join the
next daily scan. Saving choices does not start a separate refresh. The browser
does not poll for pending totals. Consent changes and opt-out still take effect
immediately.

The workflow validates consent boundaries, collects current public default
branches, checks coverage and deduplication, pushes the dated public snapshot
normally to `main`, deploys static assets, uploads the validated JSON to the R2 bucket
`nelua-community-public` as `data.json`, and verifies its hash on both domains. Failed
public collection or validation keeps the previous published snapshot. A
concurrent source change stops the run. Private counting follows public
publication. The Actions job summary records the public collection status and checksum. The job token supplies repository access; the existing
Cloudflare deploy credential is encrypted in `CLOUDFLARE_API_TOKEN`.

### GitHub sign-in and private project consent

The public site remains assets-only. `community-api/` is a separate Worker at
`/nelua/community/api/*`, with its own D1 database. It also serves the public R2 object
at `nelua.tech/community/data.json` and `spacegho.st/nelua/community/data.json`. Sign-in uses the existing
`spaceghost-auth` GitHub provider, PKCE, a one-use state and nonce, signed
ES256 tokens and an audience-specific immutable GitHub ID. Community session
cookies are Secure, HttpOnly and SameSite=Lax; writes require same-origin CSRF
checks. Other shared-auth clients retain their existing token contract.
URL-bearing invocation logs and automatic trace sampling are disabled because
OAuth callback URLs contain one-use codes. Structured errors omit queries,
private metadata and credentials.

The owner signs in and chooses **Enable private repository access** once to
create the read-only GitHub App using GitHub's manifest approval form. App keys
and webhook secrets stay encrypted in D1 with the Worker's `ENCRYPTION_KEY`
secret. Each person installs it on selected repositories, then explicitly
chooses which owned private, non-fork projects may contribute aggregate totals.
Private organizations are not included by this personal-account opt-in.

Expired installation callbacks offer a same-origin, CSRF-protected confirmation
to finish the existing GitHub installation. The App API verifies its numeric
owner before linking it. Reopening a completed callback preserves saved choices
and consent. GitHub requests use manual redirect handling: Workers does not
support `redirect: "error"`, and redirects must not forward App credentials.

Only the admitted default-branch Actions workflow can request private scan
tasks, using a verified GitHub OIDC identity pinned to the repository ID, owner,
workflow file, branch, event and self-hosted environment. Each task gets a
one-hour, read-only installation token restricted to the selected repository
IDs. The Python collector holds private source in memory: no disk cache,
repository names, paths, source, tokens or blob IDs enter public snapshots,
logs or artifacts. Source hashes, the public lexer, generated/vendor exclusions
and exact deduplication apply. Public blobs count first; private copies are
assigned in stable GitHub account-ID order and then repository creation order.
This deduplication rule does not establish provenance.

Private totals count only current default-branch code lines attributed by
GitHub blame to commits whose **author's immutable GitHub ID** matches the
participating owner. Committers and pushers do not receive author credit.
Other authors and unlinked identities are excluded. The lexer counts nonblank,
non-comment `.nelua` lines at their physical Git line numbers; byte totals cover
the owner's attributed physical source lines, including their comments. Blame
uses the same pinned commit as the verified source and credits each line's
most recent author, rather than proving its original creator. Missing or incomplete
attribution fails the whole account's refresh. The API accepts and displays
only `current-authored-nelua-v1` results, so older repository-size totals cannot
appear as authored counts. This measures surviving code, not historical churn
or every commit ever made.

For an owner-requested personal check of all private, non-fork repositories,
run `python3 scripts/community-private.py --audit-owned` with the owner's
existing `gh` authentication. It scans repository trees regardless of their
primary language, holds all private material in memory, and prints aggregate
coverage and authored totals only. It neither publishes those results nor
changes site consent or repository selections.

The public API returns only opted-in owner identities and combined totals,
which the page labels as private. The downloadable public audit stays separate.
Revoking consent or deleting a community account removes its private totals
immediately. Signed GitHub installation/access-change webhooks invalidate
consent and counts; a version check prevents a scan already in flight from
restoring revoked totals. Private counts expire from display after 36 hours
without a successful refresh. Signing out keeps saved counting preferences.

Validate with `node --test community-api/tests/security.test.mjs` and
`python3 scripts/test-community-private.py`. Deploy API source separately with
`wrangler deploy --config community-api/wrangler.jsonc --strict --keep-vars`;
apply its D1 migrations first when the schema changes. Generate binding types
with `wrangler types --config community-api/wrangler.jsonc` after binding changes.
Never rotate `ENCRYPTION_KEY` without migrating its encrypted records.
