import { readFileSync } from 'node:fs'
export const title = "nelibc · A C library written in Nelua"
export const description = "Build Linux programs with Nelibc for x86-64, AArch64 or ARMv7-A. Explore C API coverage, libc-test outcomes and measurements against glibc, musl and Cosmopolitan."

const tested = 'https://github.com/Spaceghost/nelibc/blob/bd50cd8ea92f3a560065ea6f0fc795bfb7307ff9'
const gate = tested + '/docs/integration-gate-20261227.md'
const quickstart = tested + '/docs/quickstart.md'
const standaloneReport = tested + '/benchmarks/results/2026-12-27-bak/README.md'
const standaloneCsv = '/nelua/assets/comparison-20261227/standalone-15.csv'
const standaloneSamples = readFileSync('public' + standaloneCsv, 'utf8').trim().split(/\r?\n/).slice(1).map(do(line)
	const [name, profile, cpu, sample, calls, elapsed] = line.split(',')
	{ name, profile, cpu, sample, ns: Number(elapsed) / Number(calls) })

def standaloneMedian name, profile
	const rows = standaloneSamples.filter(do(row) row.name == name and row.profile == profile)
	const values = rows.map(do(row) row.ns).sort(do(a,b) a - b)
	if rows.length != 15 or new Set(rows.map(do(row) row.sample)).size != 15 or rows.some(do(row) row.cpu != '0' or !Number.isFinite(row.ns))
		throw new Error("Incomplete standalone timings for {name} / {profile}")
	values[7].toFixed(2)

const standaloneCases = [
	['dn_expand_long', 'dn_expand · 255-byte name']
	['getauxval_execfn', 'getauxval(AT_EXECFN)']
	['strtol_decimal', 'strtol · decimal']
	['pthread_getspecific', 'pthread_getspecific']
	['fgetc', 'fgetc']
]

const nelibcPassRows = [
	["strstr · ab / aa", "39.00", "3.58", "2.39"]
	["strstr · 63 / 64 a bytes", "1.62", "1.70", "5.83"]
	["strstr · One interior b", "116.86", "1.30", "268.19"]
	["memmem · ab / aa", "217.42", "2.86", "43.11"]
	["memmem · 63 / 64 a bytes", "0.98", "1.05", "7.91"]
	["memmem · One interior b", "115.01", "0.68", "269.24"]
]

const udpBatchRows = [
	["1", "1,518.27", "2,601.82", "1,609.66", "2,585.77", "1,609.39"]
	["8", "1,201.41", "1,355.30", "1,215.35", "1,346.46", "1,210.80"]
	["32", "1,179.85", "1,220.01", "1,190.36", "1,227.59", "1,187.63"]
]

export def body comparison, stats, coveragePath
	<div className="page-content">
		<section className="hero">
			<p className="eyebrow"> "Core · Experimental"
			<h1> "nelibc"
			<p className="tagline"> "A C library, rebuilt piece by piece in Nelua."
			<p className="blurb">
				"Use Nelibc for selected C functions and let Cosmopolitan, glibc or musl handle the rest. For a static Linux program, the standalone runtime starts at "
				<code> "_start"
				" and runs without another libc. Linux x86-64 has the broadest support, with smaller builds for AArch64 and ARMv7-A."
			<div className="actions">
				<a className="button" href="#build"> "Build Nelibc"
				<a className="button button-ghost" href="#coverage"> "Find a function"
				<a className="button button-ghost" href="#performance"> "Compare runtimes"
			<p className="stats" innerHTML=stats>
			<nav className="upstream-links" aria-label="On this page">
				<a href="#profiles"> 'Profiles'
				<a href="#linux-armv7"> 'ARMv7-A'
				<a href="#linux-arm64"> 'AArch64'
				<a href="#integration-gate"> 'Build checks'
				<a href="#standalone-results"> 'Standalone timings'
				<a href="#conformance"> 'libc-test'
				<a href="#evidence"> 'Raw results'
		<div className="page-details">
			<h2 className="section" id="build"> "Build a C program"
			<p className="lead">
				'Install '
				<a href="https://github.com/Spaceghost/nelua"> 'the Nelua compiler fork'
				' and the '
				<a href=(tested + '/docs/cosmopolitan.md#build')> 'Cosmopolitan toolchain'
				'. On Linux x86-64, this builds the default archive, links a C program, runs it and checks which symbols came from Nelibc.'
			<pre><code> 'git clone https://github.com/Spaceghost/nelibc.git\ncd nelibc\nmake dogfood-cosmo'
			<p> 'For your own program, use the Cosmopolitan headers. Disable compiler builtins so calls reach the library.'
			<pre><code> 'x86_64-unknown-cosmo-cc -fno-builtin app.c build/libnelibc-cosmo.a -o app'
			<p className="upstream-links">
				<a href="https://github.com/Spaceghost/nelibc"> 'Source on GitHub'
				<a href=quickstart> 'Build and link guide'
				<a href=(tested + '/docs/api-coverage.md')> 'API coverage notes'
				<a href="https://github.com/Spaceghost/nelibc/blob/main/docs/core-roadmap.md"> 'Roadmap'
			<h2 className="section" html:id="profiles"> "Choose a runtime"
			<p className="lead"> "A hybrid program keeps the underlying libc for the functions Nelibc leaves to it. Standalone programs use Nelibc headers and startup code. The host profile lets an embedding program provide system services."
			<div className="table-wrap">
				<table>
					<caption> "Profiles and runtime dependencies"
					<thead>
						<tr>
							<th scope="col"> "Profile"
							<th scope="col"> "Nelibc owns"
							<th scope="col"> "Underlying runtime"
					<tbody>
						<tr>
							<td> "glibc hybrid"
							<td> "The selected Nelua implementations and adapters"
							<td> "GNU libc supplies uncovered APIs and runtime support"
						<tr>
							<td> "musl hybrid"
							<td> "The selected Nelua implementations, with musl-specific adapters"
							<td> "musl supplies uncovered APIs and runtime support"
						<tr>
							<td> "Cosmopolitan hybrid (default)"
							<td> "Memory, strings, nine narrow integer parsers, floating and IP conversions, real and complex math"
							<td> "Cosmopolitan provides startup, allocation, streams, threads, file access and name resolution"
						<tr>
							<td> "Standalone"
							<td> "Startup, allocation, stdio, pthreads, C11 threads and a resolver on x86-64"
							<td> "Linux kernel services. The AArch64 and ARMv7-A subsets have separate build targets."
						<tr>
							<td> "Host"
							<td> "The standalone implementations over a callback dispatcher"
							<td> "A kernel or embedding host supplies console, memory, clocks, TLS and exit. Host pthreads are cooperative lanes on one hardware thread"
			<p className="note">
				'The default archive now includes '
				<code> 'strtol'
				', '
				<code> 'strtoumax'
				' and seven related conversions. Use the '
				<a href=(tested + '/docs/cosmopolitan.md#ownership')> 'Cosmopolitan ownership guide'
				' to check which runtime manages streams, allocations and thread state.'
			<h2 className="section" id="standalone"> 'What standalone programs can use'
			<p className="lead">
				'The '
				<a href=(gate + '#coverage-with-a-common-scanner')> '27 December 2026 comparison'
				' found 99 additional names in each x86-64 standalone build, 12 in each glibc and musl hybrid and nine in the default Cosmopolitan build. Both revisions used the same header scanner.'
			<dl className="kv">
				<dt> <a href=(quickstart + '#use-c11-threads')> 'C11 threads'
				<dd>
					'On x86-64 and AArch64, the 25 functions in '
					<code> 'threads.h'
					' share the pthread implementation. They cover thread creation and joining, mutexes, condition variables, one-time initialization and thread-specific storage.'
				<dt> <a href=(quickstart + '#read-an-existing-dns-reply')> 'DNS names and records'
				<dd>
					'Compress and expand names or inspect a reply with '
					<code> 'ns_initparse'
					' and '
					<code> 'ns_parserr'
					'. The records refer to the original packet. Keep that buffer alive until you finish reading them.'
				<dt> <a href=(quickstart + '#run-a-child-on-a-pseudo-terminal')> 'Terminal sessions'
				<dd>
					<code> 'forkpty'
					' starts a child with a controlling terminal. The parent waits for setup and receives the error if it fails. '
					<code> 'login_tty'
					' attaches an existing terminal to a session.'
				<dt> <a href=(quickstart + '#convert-utf-8-in-standalone-programs')> 'Character conversion'
				<dd> 'Convert UTF-8 to UTF-16 code units or UTF-32 scalar values with the restartable functions in uchar.h.'
				<dt> <a href=(quickstart + '#flush-output-and-finish-a-process')> 'Streams and exit'
				<dd>
					'Inspect buffering and pending output with '
					<code> 'stdio_ext.h'
					'. Normal exit flushes streams. '
					<code> 'quick_exit'
					' runs only the registered quick-exit callbacks.'
			<section aria-labelledby="linux-armv7">
				<h2 className="section" id="linux-armv7"> 'Linux ARMv7-A'
				<p className="lead">
					'The new hard-float archive targets small, single-threaded Linux programs with 32-bit pointers. It builds on '
					<a href="https://github.com/Spaceghost/nelibc/pull/1"> 'knewter’s auxiliary vector work'
					' and '
					<a href="https://github.com/Spaceghost/nelibc/pull/2"> 'ARMv7 port'
					'.'
				<pre><code> "make smoke-standalone-armv7-gcc \\\n  ARMV7_CC=arm-linux-gnueabihf-gcc \\\n  AR=arm-linux-gnueabihf-ar NM=arm-linux-gnueabihf-nm \\\n  ARMV7_RUN='qemu-arm-static -cpu cortex-a7'"
				<p> 'On 27 December 2026 five static programs passed under QEMU’s Cortex-A7 model. They exercised startup, thread-local storage and getauxval, integer conversion, DNS names, packet parsing and sockets.'
				<p className="note"> 'The caller supplies storage. This subset has no general allocator, stdio, network resolver or dynamic loader. Its time32 clock needs a time64 port for dates beyond January 2038.'
				<p className="upstream-links">
					<a href=(tested + '/docs/linux-armv7.md')> 'Build and link an armhf program'
					<a href=(gate + '#arm-under-qemu-user-emulation')> 'ARM test records'
			<section className="arm64-results" aria-labelledby="linux-arm64">
				<h2 className="section" id="linux-arm64"> 'Linux AArch64'
				<p className="lead"> 'The native GCC build produces a static archive with AArch64 startup code and Linux system calls. Nebox and nebuild both link against it.'
				<pre><code> 'make lib-standalone-aarch64-gcc'
				<p>
					'The '
					<a href=(gate + '#arm-under-qemu-user-emulation')> '27 December 2026 QEMU run'
					' passed 19 targets, including startup, C11 threads, DNS packet handling, sockets, Unicode conversion, memory comparisons and binary128 I/O. This run used user-mode emulation on x86-64.'
				<dl className="arm64-measurements">
					<div>
						<dt> 'Binary64 remainder operations'
						<dd className="arm64-count"> '50,283'
						<dd> 'Input pairs matched the system math library across '
							<code> 'fmod'
							', '
							<code> 'remainder'
							', and '
							<code> 'remquo'
							'.'
					<div>
						<dt> 'Binary128 input and output'
						<dd className="arm64-count"> '128'
						<dd> 'Decimal round trips matched glibc. Hexadecimal conversions and narrow and wide scanning matched too.'
				<div className="actions arm64-actions">
					<a className="button" href="https://github.com/Spaceghost/nelibc/blob/9af5d79/docs/quickstart.md#aarch64-standalone-archive"> 'Earlier AArch64 checks at 9af5d79'
					<a className="text-link" href="/nelua/compiler/#linux-arm64"> 'Build the AArch64 compiler'
				<details>
					<summary> 'Earlier AArch64 runtime checks'
					<dl className="kv">
						<dt> 'Startup and threads'
						<dd> 'Static startup, constructor and exit order, and pthread creation, join, detach, cancellation, and thread-local storage. The pthread test also passed on a Fedora AArch64 kernel booted through Neboot.'
						<dt> 'Linux interfaces'
						<dd> 'Directory traversal, file metadata, signals, descriptor waits, select timeout writeback, and setjmp register and signal-mask restoration.'
						<dt> 'Memory and characters'
						<dd>
							'The '
							<a href="https://github.com/Spaceghost/nelibc/blob/main/docs/quickstart.md#aarch64-memory-archive"> 'memory archive'
							' passed guard-page and overlapping-move checks. The '
							<a href="https://github.com/Spaceghost/nelibc/commit/4f498d3"> 'character classification module'
							' passed C ABI smoke checks.'
						<dt> 'Floating-point state'
						<dd> 'Rounding modes, exception flags, and saving and restoring state. The stdio test also passed mixed arguments in narrow and wide formatting and scanning.'
			<h2 className="section" id="integration-gate"> 'Build and integration checks'
			<p className="lead">
				'On 27 December 2026 the build on bak used '
				<a href="https://github.com/Spaceghost/nelua/commit/3c6ac0956149655597f67ecad17348a1ae6a1618"> 'Spaceghost’s Nelua fork at 3c6ac095'
				'. The integration suite also checked compatibility with the compiler pinned in CI, '
				<code> 'dabbd9ef'
				'.'
			<dl className="kv">
				<dt> 'Compiler on Nelibc'
				<dd>
					'The Lua interpreter linked against standalone Zig with no undefined symbols. It ran the Nelua compiler, which built a fresh standalone archive and passed the standalone smoke test. '
					<a href=(gate + '#compilers-and-consumers')> 'Compiler and interpreter checks'
				<dt> 'Host profile'
				<dd>
					'Bend’s unmodified runtime ran its hello program and worker pool. The pool returned 65,536 with three worker lanes. The generated C snapshots matched the GCC and Zig host archives by global symbol name and kind.'
				<dt> 'Standalone libc-test'
				<dd>
					'GCC and Zig each passed '
					<strong> '339 of 343 runtime tests'
					' with Nelibc headers. Four tests require a dynamic loader. Three crashed and one returned a failure. Both compilers accepted all 103 public headers in isolation. GCC compiled 67 of 78 API files and Zig compiled 63.'
				<dt> 'Hybrid checks'
				<dd>
					'The GCC and Zig targets recorded 28 and 32 expected failure entries respectively. Those lists include API build failures. The '
					<a href="#conformance"> 'matched libc-test runs'
					' below use the underlying libc’s headers and count each runtime pair separately.'
			<p className="note"> 'The spawn RESETIDS check skipped an unavailable user namespace mapping. QEMU returned ENOSYS for epoll_pwait2, so the AArch64 run could only check the error path.'
			<p className="upstream-links">
				<a href=gate> 'Commands, revisions and limitations'
				<a href="https://github.com/Spaceghost/nelibc/actions/runs/52101710014"> 'Fedora CI at bd50cd8'
				<a href=(tested + '/docs/libc-test.md')> 'How libc-test runs'
			<h2 className="section" id="standalone-results"> 'Standalone performance'
			<p className="eyebrow"> '27 December 2026 · bak · Intel Core i5-10400 · CPU 0'
			<p className="lead" id="gap-reduction">
				'The same C program ran against '
				<a href="https://github.com/Spaceghost/nelibc/commit/6d7ed5b1e65826d129bdc597b873facd0232fb80"> '6d7ed5b'
				' (before) and '
				<a href="https://github.com/Spaceghost/nelibc/commit/1e2230b1644e0702543a215a76bbafe5a33e4217"> '1e2230b'
				' (after). Standalone GCC and Zig had lower median times in all 19 operations. TinyCC improved in 17. Short '
				<code> 'dn_expand'
				' and '
				<code> 'dn_skipname'
				' took 1.9% and 0.3% longer with TinyCC.'
			<div className="table-wrap standalone-timings" html:role="region" html:tabindex="0" aria-label="Selected standalone timing results">
				<table>
					<caption> 'GCC · median ns per call · 15 samples'
					<thead>
						<tr>
							<th scope="col"> 'Operation'
							<th scope="col" className="num"> 'Before'
							<th scope="col" className="num"> 'After'
							<th scope="col" className="num"> 'glibc'
					<tbody>
						for row in standaloneCases
							<tr>
								<th scope="row"> row[1]
								for profile in ['before-gcc','after-gcc','host-gcc']
									<td className="num"> standaloneMedian(row[0], profile)
			<p> 'Caching thread identity in thread-local storage reduced lookup time. Uncontended stream unlocks can now skip the kernel wake. Glibc still took less time for thread-specific lookups and byte reads.'
			<p className="upstream-links">
				<a href=standaloneReport> 'All 19 operations, compilers and both runs'
				<a href=standaloneCsv download> 'Download the 15-sample run'
				<a href="/nelua/performance/#nelibc-memmem"> 'December memmem and terminal benchmarks'
			<div innerHTML=comparison>
			<h2 className="section" html:id="coverage"> "Coverage explorer"
			<p className="lead">
				"Choose a symbol inventory and runtime profile. For the musl header list, the standalone counts match across GCC, Zig and TinyCC. Other inventories use the GCC standalone archive."
			<p className="muted">
				"Download the "
				<a id="coverage-data" html:href=coveragePath> "current inventory and profile data"
				" or open the "
				<a html:href="/nelua/assets/nelibc-coverage.json"> "historical musl coverage snapshot"
				"."
			<div html:id="explorer" className="explorer">
			<noscript>
				<p className="muted">
					"The interactive explorer needs JavaScript. Download the complete "
					<a html:href=coveragePath> "inventory and runtime profile data"
					" as JSON. The older "
					<a html:href="/nelua/assets/nelibc-coverage.json"> "musl coverage snapshot"
					" remains available."
			<section aria-labelledby="standalone-libuv">
				<h2 className="section" id="standalone-libuv"> 'Standalone libuv on Linux x86-64 · 29 November 2026'
				<p className="lead"> 'Libuv 1.51.0 linked against standalone Nelibc. The test runner had no ELF interpreter or undefined symbols and passed 11 selected tests.'
				<p> 'The tests cover forward and reverse hostname lookup, thread creation, child-process exit, pseudoterminals, batched UDP, multicast, and nested epoll. Nelibc also provides network-interface lookup, Unix socket descriptor passing, and inotify. Static loader probes report errors through the per-thread dlerror interface.'
				<p className="upstream-links">
					<a href="https://github.com/Spaceghost/nelibc/blob/main/docs/quickstart.md#resolve-a-hostname-with-standalone-nelibc"> 'Standalone API guide'
					<a href="/nelua/assets/standalone-libuv-20261129/libuv-tests.txt"> 'Link and test results'
				<h3 id="batched-udp"> 'Batched UDP on loopback'
				<p> 'The cancellation check in this run skipped pthread bookkeeping when no cancellation request is pending. In the paired run below, GCC standalone Nelibc used 38% less time per datagram at batch size 1. Glibc had the lowest median for each batch size in that run.'
				<div className="table-wrap">
					<table>
						<caption> 'Median nanoseconds per datagram'
						<thead>
							<tr>
								<th scope="col"> 'Datagrams per batch'
								<th scope="col"> 'glibc'
								<th scope="col"> 'Nelibc GCC before'
								<th scope="col"> 'Nelibc GCC after'
								<th scope="col"> 'Nelibc Zig before'
								<th scope="col"> 'Nelibc Zig after'
						<tbody>
							for row in udpBatchRows
								<tr>
									<th scope="row"> row[0]
									for timing in row.slice(1)
										<td className="num"> timing
				<p className="note"> '29 November 2026, Intel Core i5-10400, logical CPU 3. The shootout ran 31 shuffled rounds after warm-up. Each sample exchanged 64-byte UDP datagrams and checked the message counts, lengths, and payloads.'
				<p> 'The release rerun put both standalone builds within 1% of glibc at batches of 8 and 32.'
				<p className="upstream-links">
					<a href="/nelua/assets/standalone-libuv-20261129/socket-paired-samples.csv"> 'Raw timing samples'
					<a href="/nelua/assets/standalone-libuv-20261129/socket-paired-summary.csv"> 'Medians and quartiles'
					<a href="/nelua/assets/standalone-libuv-20261129/socket-release-samples.csv"> 'Release rerun samples'
					<a href="/nelua/assets/standalone-libuv-20261129/socket-release-summary.csv"> 'Release rerun medians and quartiles'
					<a href="https://github.com/Spaceghost/nelibc/blob/main/docs/quickstart.md#compare-batched-udp-on-loopback"> 'Reproduce the UDP shootout'
			<h2 className="section" id="repeated-byte-search"> "Repeated-byte search · 22 November 2026"
			<p> "Median microseconds for a 64 KiB miss on 22 November 2026. GCC 12.2, glibc 2.36 and Nelibc’s GCC hybrid ran in nine rotating rounds on an i5-10400."
			<div className="table-wrap">
				<table>
					<thead>
						<tr>
							<th scope="col"> "Miss"
							<th scope="col"> "70bcd89 (µs)"
							<th scope="col"> "eef2cef (µs)"
							<th scope="col"> "glibc (\u00b5s)"
					<tbody>
						for row in nelibcPassRows
							<tr>
								<th scope="row"> row[0]
								<td className="num"> row[1]
								<td className="num"> row[2]
								<td className="num"> row[3]
			<h4> "First-match timings"
			<p> "Each cell shows the previous revision, updated revision and glibc medians in microseconds. Early matches begin near the start of the buffer. Late matches end at the last haystack byte."
			<div className="table-wrap">
				<table>
					<thead>
						<tr>
							<th> "Function and input"
							<th> "Early match (µs)"
							<th> "Late match (µs)"
					<tbody>
						<tr>
							<th scope="row"> "strstr · alternating"
							<td> "0.619 / 0.010 / 0.010"
							<td> "38.937 / 3.560 / 2.430"
						<tr>
							<th scope="row"> "strstr · interior"
							<td> "0.994 / 0.999 / 0.331"
							<td> "116.652 / 1.681 / 265.188"
						<tr>
							<th scope="row"> "strstr · runs63"
							<td> "0.853 / 0.035 / 0.038"
							<td> "1.659 / 1.734 / 5.847"
						<tr>
							<th scope="row"> "memmem · alternating"
							<td> "0.029 / 0.004 / 0.008"
							<td> "219.554 / 2.902 / 43.304"
						<tr>
							<th scope="row"> "memmem · interior"
							<td> "0.353 / 0.346 / 0.133"
							<td> "116.126 / 1.061 / 266.417"
						<tr>
							<th scope="row"> "memmem · runs63"
							<td> "0.221 / 0.253 / 0.051"
							<td> "1.063 / 1.057 / 8.031"
			<p> "The same harness covers early and late hits, binary data, text, and seeded random bytes. Each timed call checked the first offset against a bytewise oracle. The two archives used the same consumer with compiler builtins disabled."
			<details id="substring-samples">
				<summary> '22 November substring samples and first offsets'
				<pre> readFileSync('src/content/substring-current.csv', 'utf8').trimEnd()
			<p className="upstream-links">
				<a href="/nelua/assets/ecosystem-20261121/readme-search.csv"> "Searches in the project README"
				<a href="/nelua/assets/ecosystem-20261121/nelibc-gates.csv"> "Manual gate results"
				<a href="https://github.com/Spaceghost/nelibc/actions/runs/44938088906"> "Fedora CI"
				<a href="/nelua/assets/ecosystem-20261121/substring-rounds.sh"> "Replay script"
				<a href="/nelua/assets/ecosystem-20261121/substring-anchor.tar.gz"> "Existing benchmark controls"
				<a href="/nelua/assets/ecosystem-20261121/substring.csv"> "21 November substring samples"
				<a href="/nelua/assets/ecosystem-20261121/summary.csv"> "21 November quartiles and observed ranges"
				<a href="/nelua/assets/ecosystem-20261121/reproduce.txt"> "Versions and reproduction"

export def footerLinks
	<div className="footer-links">
		<a html:href="https://github.com/Spaceghost/nelibc"> "Spaceghost/nelibc"
