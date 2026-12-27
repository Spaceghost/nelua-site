import { readFileSync } from 'node:fs'
import * as ftlc from './nelibc-ftlc.imba'
export const title = "nelibc · A C library written in Nelua"
export const description = "Build Linux programs with Nelibc for x86-64, AArch64 or ARMv7-A. Compare compiler build times, C API coverage and runtime results with FTLC, glibc, musl and Cosmopolitan."

const tested = 'https://github.com/Spaceghost/nelibc/blob/bd50cd8ea92f3a560065ea6f0fc795bfb7307ff9'
const gate = tested + '/docs/integration-gate-20261227.md'
const quickstart = ftlc.source + '/docs/quickstart.md'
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

const introLinks = [
	['#profiles', 'Why Nelibc']
	['#completion', 'Coverage']
	['#performance', 'Benchmarks']
	['#ftlc', 'FTLC']
	['#platforms', 'Platforms']
]

export def header siteLinks, projectLinks
	<header className="lib-header">
		<div className="lib-brand">
			<a className="wordmark" href="#main" aria-label="Nelibc home">
				<span className="mark" aria-hidden="true"><span>
				'nelibc'
			<details className="site-menu">
				<summary> 'Nelua'
				<nav aria-label="Nelua site">
					for links, i in [siteLinks, projectLinks]
						<div>
							<strong> (i == 0 ? 'Nelua' : 'Projects')
							for item in links
								<a href=item.path aria-current=(item.path == '/nelua/nelibc/' ? 'page' : null)> item.title
		<nav className="local-nav" aria-label="Nelibc">
			for link in introLinks
				<a href=link[0]> link[1]
		<a className="repo-button" href="https://github.com/Spaceghost/nelibc">
			'GitHub'
			<span aria-hidden="true"> '↗'

const samples = [
	['Cosmopolitan', 'Install Nelua and the Cosmopolitan toolchain. The default example links and runs a C program, then checks which functions came from Nelibc.', 'make dogfood-cosmo', tested + '/docs/cosmopolitan.md#build', 'Set up Cosmopolitan']
	['glibc', 'Use Nelua and GCC on Linux x86-64. This example calls memory, string and math functions while glibc still handles the output.', 'make dogfood-gcc', quickstart + '#build-and-run-a-real-c-consumer', 'Read the C example']
	['Standalone', 'Use Nelua and GCC on Linux x86-64. This builds the static runtime and runs the standalone checks without a second libc.', 'make smoke-standalone-gcc', quickstart, 'Standalone build guide']
	['FTLC', 'Use FTLC on Linux x86-64. This runs a static C program linked from source, then from a compiled object. The default FTLC build needs AVX2.', 'make dogfood-ftlc', ftlc.guide, 'Install FTLC and link your program']
]

def quickBuild
	<section className="chapter quickstart" id="build">
		<div>
			<p className="chapter-label"> 'Get started'
			<h2> 'Try it with C'
			<p className="lead">
				'Start on Linux x86-64 with Git, Make and '
				<a href="https://github.com/Spaceghost/nelua"> 'the Nelua compiler'
				'. Pick the runtime you want to try.'
			<a className="arrow-link" href=quickstart> 'Full quickstart →'
		<fieldset className="switcher build-mode">
			<legend className="visually-hidden"> 'Build example'
			for row, i in samples
				<input className="switch-input" type="radio" name="build-mode" html:id="build-{i}" html:checked=(i == 0 ? '' : null) aria-controls="build-{i}-view">
				<label html:for="build-{i}"> row[0]
			for row, i in samples
				<div className="switch-view" html:id="build-{i}-view">
					<div className="terminal">
						<div className="terminal-bar">
							<span> 'Shell'
							<button type="button" className="copy-command" html:hidden="" aria-live="polite"> 'Copy'
						<pre><code> "git clone https://github.com/Spaceghost/nelibc.git\ncd nelibc\n{row[2]}"
					<p>
						row[1]
						' '
						<a href=row[3]> "{row[4]} ↗"
						if i == 3
							' · '
							<a href="#ftlc"> 'See FTLC results ↓'

export def body report
	<div className="lib-guide">
		<section className="intro" aria-labelledby="headline">
			<div className="intro-copy">
				<p className="kicker">
					<span className="state-dot" aria-hidden="true">
					'Experimental'
					<span aria-hidden="true"> '·'
					'Linux'
				<h1 id="headline">
					'A C library,'
					<br>
					'written in '
					<span> 'Nelua.'
				<p className="summary">
					'Keep your C code. Try '
					<a href="#performance" data-select="timing-mode-2"> 'faster integer parsing'
					' alongside glibc, or ship a single Linux executable that runs without a system C library.'
				<div className="intro-actions">
					<a className="primary" href="#build">
						'Get started'
						<span aria-hidden="true"> '→'
					<a className="secondary" href="#performance">
						<svg viewBox="0 0 20 20" width="18" height="18" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round">
							<path d="M4 16v-5M10 16V4M16 16V8">
						'Benchmarks'
			<figure className="layer-art">
				<img src=report.stack width="580" height="440" alt="In a standalone build your C program calls Nelibc, which talks directly to the Linux kernel.">
		<div innerHTML=report.stats>
		<section className="chapter" id="profiles">
			<p className="chapter-label"> 'Why Nelibc'
			<h2> 'How much of libc do you need?'
			<p className="lead"> 'A C library supplies everyday functions that copy memory, read numbers and open files. With Nelibc you can change how those functions work in Nelua and still call them from C.'
			<div className="uses">
				<article>
					<svg html:class="use-icon" viewBox="0 0 32 32" width="32" height="32" aria-hidden="true">
						<path d="M3 8h17l-4-4m4 4-4 4M29 24H12l4 4m-4-4 4-4M7 13v8m18-10v8">
					<p className="micro"> 'Hybrid'
					<h3> 'Keep your runtime'
					<p>
						'Let Nelibc handle '
						<a href=(tested + '/src/stdlib_int.nelua#L163') title="Read the Nelua implementation of strtol"><code> 'strtol'
						' to turn text into a number. Your existing library can still open the file. Try this with glibc, musl or Cosmopolitan.'
					<a href="#build" data-select="build-0"> 'Run the C example →'
				<article>
					<svg html:class="use-icon" viewBox="0 0 32 32" width="32" height="32" aria-hidden="true">
						<path d="m16 3 13 7v13l-13 7-13-7V10Zm0 27V17L3 10m13 7 13-7m-19-4 13 7">
					<p className="micro"> 'Standalone'
					<h3> 'Ship a static binary'
					<p> 'Start your program, allocate memory and use Linux system calls from a single executable. Nebox uses this build to package Unix tools together.'
					<a href="/nelua/nebox/"> 'See Nebox in action →'
				<article>
					<svg html:class="use-icon" viewBox="0 0 32 32" width="32" height="32" aria-hidden="true">
						<rect x="6" y="6" width="20" height="20" rx="4">
						<path d="M11 2v4m10-4v4M11 26v4m10-4v4M2 11h4m-4 10h4m20-10h4m-4 10h4M12 12h8v8h-8z">
					<p className="micro"> 'Host'
					<h3> 'Bring your own system'
					<p> 'Building a kernel or an embedded runtime? Supply callbacks for memory, clocks and the console. Nelibc runs the C functions on top of them.'
					<a href=(tested + '/docs/host-profile.md')> 'Read the host interface ↗'
			<details>
				<summary> 'Which runtime owns each part?'
				<div className="table-wrap" html:role="region" html:tabindex="0" aria-label="Profiles and runtime dependencies">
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
								<td> "FTLC hybrid"
								<td> "Memory, strings, character checks, integer, decimal and address conversions"
								<td> "FTLC supplies its own headers and runtime, including math, allocation, streams and threads"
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
		quickBuild()
		<section className="chapter" id="coverage">
			<p className="chapter-label"> 'Completeness'
			<h2> 'Which functions are available?'
			<p className="lead">
				'Blue shows what Nelibc supplies. Green shows what your existing library adds. '
				<strong> 'Combined'
				' counts both. A name can be present and still fail a '
				<a href="#conformance"> 'behavior test'
				'.'
			<div innerHTML=report.availability>
			<div id="explorer" className="explorer" html:tabindex="-1">
			<noscript>
				<p> 'The interactive explorer needs JavaScript. Use the profile data below for the full list of names.'
			<div className="resource-links">
				<a id="coverage-data" href=report.coveragePath> 'Profile data (JSON)'
				<a href=(tested + '/docs/api-coverage.md')> 'Coverage method'
				<a href="/nelua/assets/nelibc-coverage.json"> 'Older inventory'
		<div innerHTML=report.comparison>
		<section className="standalone-report">
			<details id="standalone-results">
				<summary> 'Standalone timings before and after the December changes'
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
		ftlc.profile()
		ftlc.builds()
		<section className="chapter" id="platforms">
			<p className="chapter-label"> 'Platforms'
			<h2> 'Where can I run it?'
			<p className="lead"> 'Linux x86-64 has the widest coverage. The ARM builds support smaller sets of functions. Both ARM runs below used QEMU on 27 December 2026.'
			<div className="platform-list">
				<details id="standalone">
					<summary>
						<span> 'Linux x86-64'
						<span> 'Hybrid, standalone and host'
					<p> 'Choose a hybrid build to keep another libc, or use the standalone archive to provide startup code and the runtime. The host interface also runs on x86-64.'
					<a className="arrow-link" href="#build" data-select="build-2"> 'Build standalone →'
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
				<details id="linux-armv7">
					<summary>
						<span> 'Linux ARMv7-A'
						<span> 'Single-threaded · hard float'
					<p className="lead">
						'The new hard-float archive targets small, single-threaded Linux programs with 32-bit pointers. It builds on '
						<a href="https://github.com/Spaceghost/nelibc/pull/1"> 'knewter’s auxiliary vector work'
						' and '
						<a href="https://github.com/Spaceghost/nelibc/pull/2"> 'ARMv7 port'
						'.'
					<pre html:tabindex="0" html:role="region" aria-label="ARMv7-A build and test command"><code> "make smoke-standalone-armv7-gcc \\\n  ARMV7_CC=arm-linux-gnueabihf-gcc \\\n  AR=arm-linux-gnueabihf-ar NM=arm-linux-gnueabihf-nm \\\n  ARMV7_RUN='qemu-arm-static -cpu cortex-a7'"
					<p> 'On 27 December 2026 five static programs passed under QEMU’s Cortex-A7 model. They exercised startup, thread-local storage and getauxval, integer conversion, DNS names, packet parsing and sockets.'
					<p className="note"> 'The caller supplies storage. This subset has no general allocator, stdio, network resolver or dynamic loader. Its time32 clock needs a time64 port for dates beyond January 2038.'
					<p className="upstream-links">
						<a href=(tested + '/docs/linux-armv7.md')> 'Build and link an armhf program'
						<a href=(gate + '#arm-under-qemu-user-emulation')> 'ARM test records'
				<details id="linux-arm64" className="arm64-results">
					<summary>
						<span> 'Linux AArch64'
						<span> 'Static archive · 19 checks under QEMU'
					<p className="lead"> 'The native GCC build produces a static archive with AArch64 startup code and Linux system calls. Nebox and nebuild both link against it.'
					<pre html:tabindex="0" html:role="region" aria-label="AArch64 archive command"><code> 'make lib-standalone-aarch64-gcc'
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
		<section className="chapter" id="integration-gate">
			<p className="chapter-label"> 'Integration'
			<h2> 'What runs on Nelibc?'
			<p className="lead"> 'A Lua interpreter linked with standalone Nelibc ran the Nelua compiler. The compiler then built another copy of the library and passed the standalone smoke test.'
			<div className="gate-facts">
				<div>
					<strong> '339 / 343'
					<span> 'Standalone runtime tests passed with both GCC and Zig'
				<div>
					<strong> '103 / 103'
					<span> 'Public headers compiled individually with both compilers'
				<div>
					<strong> '4 failures'
					<span> 'All four tests need a dynamic loader. Three crashed and one returned a failure.'
			<p className="micro">
				<a href=gate> '27 Dec 2026 · standalone Linux x86-64 · test report ↗'
			<details>
				<summary> 'Compiler, Bend, runtime and CI checks'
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
		<section className="chapter" id="evidence">
			<div innerHTML=report.evidence>
			<a className="arrow-link" href="https://github.com/Spaceghost/nelibc/blob/main/docs/core-roadmap.md"> 'What’s next for Nelibc ↗'
			<h3> 'Earlier experiments'
			<details id="standalone-libuv">
				<summary> 'Standalone libuv and batched UDP · 29 November 2026'
				<p className="lead"> 'Libuv 1.51.0 linked against standalone Nelibc. The test runner had no ELF interpreter or undefined symbols and passed 11 selected tests.'
				<p> 'The tests cover forward and reverse hostname lookup, thread creation, child-process exit, pseudoterminals, batched UDP, multicast, and nested epoll. Nelibc also provides network-interface lookup, Unix socket descriptor passing, and inotify. Static loader probes report errors through the per-thread dlerror interface.'
				<p className="upstream-links">
					<a href="https://github.com/Spaceghost/nelibc/blob/main/docs/quickstart.md#resolve-a-hostname-with-standalone-nelibc"> 'Standalone API guide'
					<a href="/nelua/assets/standalone-libuv-20261129/libuv-tests.txt"> 'Link and test results'
				<h3 id="batched-udp"> 'Batched UDP on loopback'
				<p> 'The cancellation check in this run skipped pthread bookkeeping when no cancellation request is pending. In the paired run below, GCC standalone Nelibc used 38% less time per datagram at batch size 1. Glibc had the lowest median for each batch size in that run.'
				<div className="table-wrap" html:tabindex="0" html:role="region" aria-label="Time per datagram">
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
			<details id="repeated-byte-search">
				<summary> 'Repeated-byte substring search · 22 November 2026'
				<p> "Median microseconds for a 64 KiB miss on 22 November 2026. GCC 12.2, glibc 2.36 and Nelibc’s GCC hybrid ran in nine rotating rounds on an i5-10400."
				<div className="table-wrap" html:tabindex="0" html:role="region" aria-label="Time to search for a missing substring">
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
				<div className="table-wrap" html:tabindex="0" html:role="region" aria-label="Time to find the first match">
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
					<pre html:tabindex="0" html:role="region" aria-label="Substring samples and first offsets"> readFileSync('src/content/substring-current.csv', 'utf8').trimEnd()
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
