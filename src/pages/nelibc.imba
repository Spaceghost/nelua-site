import { readFileSync } from 'node:fs'
export const title = "nelibc · a C library written in Nelua · spacegho.st/nelua"
export const description = "nelibc replaces C library functions with Nelua implementations: hybrid archives over glibc, musl or Cosmopolitan, standalone runtimes for Linux x86-64 and AArch64, and a host profile for kernels. Compare symbol coverage for glibc, musl and Cosmopolitan."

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

export def body comparison, stats
	<div className="page-content">
		<section className="hero">
			<p className="eyebrow"> "Core"
			<h1> "nelibc"
			<p className="tagline"> "A C library, rebuilt piece by piece in Nelua."
			<p className="blurb">
				"Replace selected libc functions with Nelua implementations, using glibc, musl or Cosmopolitan for the rest; or use the standalone runtime with no external libc. "
				<a html:href="https://github.com/Spaceghost/nelibc"> "Spaceghost/nelibc"
				" supports hybrid builds on Linux x86-64 and standalone builds on x86-64 and AArch64. The implementations are Nelua, with x86-64 assembly for memory primitives and C adapters at the runtime boundaries."
			<p className="stats" innerHTML=stats>
			<p><a href="/nelua/performance/#nelibc-memmem"> 'See the current nelibc comparison and function timings →'
		<div className="page-details">
			<section aria-labelledby="standalone-libuv">
				<h2 className="section" id="standalone-libuv"> 'Standalone libuv on Linux x86-64'
				<p className="lead"> 'Libuv 1.51.0 linked against standalone Nelibc. The test runner had no ELF interpreter or undefined symbols and passed 11 selected tests.'
				<p> 'The tests cover forward and reverse hostname lookup, thread creation, child-process exit, pseudoterminals, batched UDP, multicast, and nested epoll. Nelibc also provides network-interface lookup, Unix socket descriptor passing, and inotify. Static loader probes report errors through the per-thread dlerror interface.'
				<p className="upstream-links">
					<a href="https://github.com/Spaceghost/nelibc/blob/main/docs/quickstart.md#resolve-a-hostname-with-standalone-nelibc"> 'Standalone API guide'
					<a href="/nelua/assets/standalone-libuv-20261129/libuv-tests.txt"> 'Link and test results'
				<h3 id="batched-udp"> 'Batched UDP on loopback'
				<p> 'The cancellation check now skips pthread bookkeeping when no cancellation request is pending. In the paired run below, GCC standalone Nelibc used 38% less time per datagram at batch size 1. Glibc had the lowest median for each batch size in that run.'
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
			<section className="arm64-results" aria-labelledby="linux-arm64">
				<h2 className="section" id="linux-arm64"> 'Linux AArch64'
				<p className="lead"> 'The native GCC build produces a static archive with AArch64 startup code and Linux system calls. Nebox and nebuild both link against it.'
				<pre><code> 'make lib-standalone-aarch64-gcc'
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
					<a className="button" href="https://github.com/Spaceghost/nelibc/blob/9af5d79/docs/quickstart.md#aarch64-standalone-archive"> 'Run the tested AArch64 checks'
					<a className="text-link" href="/nelua/compiler/#linux-arm64"> 'Build the AArch64 compiler'
				<details>
					<summary> 'What the runtime tests cover'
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
			<h2 className="section" html:id="profiles"> "Five runtime arrangements"
			<p className="lead"> "The C interface stays familiar while ownership changes. Compiler choice (GCC, Zig or TinyCC) is a separate axis from the runtime supplying the missing functions."
			<div className="table-wrap">
				<table>
					<caption> "Who owns the parts Nelibc has not replaced?"
					<thead>
						<tr>
							<th> "Profile"
							<th> "Nelibc owns"
							<th> "Underlying runtime"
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
							<td> "Cosmopolitan hybrid"
							<td> "Memory, strings, narrow character classification, floating conversion, IP conversion, real and complex math"
							<td> "Cosmopolitan owns startup, allocation, FILE streams, threads, filesystem calls, resolver and integer conversion"
						<tr>
							<td> "Standalone"
							<td> "Its own startup, allocator, stdio, threading subset, locale, resolver and other implemented APIs"
							<td> "Linux x86-64 and AArch64 kernel services"
						<tr>
							<td> "Host"
							<td> "The standalone implementations over a callback dispatcher"
							<td> "A kernel or embedding host supplies console, memory, clocks, TLS and exit; current pthreads are cooperative lanes on one hardware thread"
			<p className="note"> "The Cosmopolitan profile is deliberately narrower than the older hybrids. A FILE stream, allocation or thread must stay with the runtime that owns its state. Removing glibc does not mean removing the fallback libc. Linux x86-64 is the tested platform; cross-platform runtime conformance is not established."
			<div className="actions">
				<a className="button button-ghost" html:href="#completion"> "Completion"
				<a className="button button-ghost" html:href="#conformance"> "Conformance"
				<a className="button button-ghost" html:href="#performance"> "Matched performance"
			<h3 id="repeated-byte-search"> "Repeated-byte substring search"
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
			<p> "The same harness covers early and late hits, binary data, text, and seeded random bytes. Each timed call checked the first offset against a bytewise oracle. The previous archive and current archive used the same consumer with compiler builtins disabled."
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
			<div innerHTML=comparison>
			<h2 className="section"> "What works today"
			<div className="table-wrap">
				<table>
					<thead>
						<tr>
							<th> "Area"
							<th> "Hybrid builds"
							<th> "Standalone"
					<tbody>
						<tr>
							<td> "Memory, strings, conversions"
							<td> "Broad Nelua implementation"
							<td> "Broad and growing"
						<tr>
							<td> "Math"
							<td> "Broad real and complex coverage, incl. x86-64 long double and fenv"
							<td> "Broad; edge cases remain"
						<tr>
							<td> "Stdio"
							<td> "Mostly host libc"
							<td> "Partial Nelua implementation"
						<tr>
							<td> "Files, processes, threads"
							<td> "Host and Nelua mix"
							<td> "Linux x86-64 base; gaps remain"
						<tr>
							<td> "Locale, wide chars, networking"
							<td> "Host and Nelua mix"
							<td> "Forward and reverse address lookup, interface enumeration and batched UDP"
						<tr>
							<td> "Terminals, non-local jumps, accounts"
							<td> "Host libc"
							<td>
								<code> "<termios.h>"
								" with pty functions and "
								<code> "tcgetpgrp"
								"/"
								<code> "tcsetpgrp"
								"; "
								<code> "<setjmp.h>"
								" in x86-64 assembly (musl's "
								<code> "jmp_buf"
								"); "
								<code> "<pwd.h>"
								"/"
								<code> "<grp.h>"
								" from "
								<code> "/etc"
								" files, no NSS; "
								<code> "<libgen.h>"
								", "
								<code> "<sys/statvfs.h>"
								", "
								<code> "<sys/syscall.h>"
								", the "
								<code> "rand48"
								" and "
								<code> "random"
								" generators, "
								<code> "execl"
								"/"
								<code> "execle"
								"/"
								<code> "execlp"
								", "
								<code> "vfork"
								", System V IPC ("
								<code> "msg*"
								", "
								<code> "sem*"
								", "
								<code> "shm*"
								", "
								<code> "ftok"
								"), "
								<code> "popen"
								"/"
								<code> "pclose"
								", "
								<code> "<mntent.h>"
								", "
								<code> "mktemp"
								", "
								<code> "daemon"
			<p className="note">
				"Counts track exported names, not behavioral conformance. \"Implemented\" means the symbol is present in the archive. See the "
				<a html:href="https://github.com/Spaceghost/nelibc/blob/main/docs/api-coverage.md"> "coverage notes"
				" for the methodology and the "
				<a html:href="https://github.com/Spaceghost/nelibc/blob/main/docs/core-roadmap.md"> "roadmap"
				" for the priority order."
			<h2 className="section" html:id="coverage"> "Coverage explorer"
			<p className="lead">
				"Choose a header or archive inventory and a runtime to see which symbols Nelibc supplies."
			<p className="muted">
				"Download the "
				<a html:href="/nelua/assets/nelibc-coverage-profiles.json"> "current inventory and profile data"
				" or open the "
				<a html:href="/nelua/assets/nelibc-coverage.json"> "historical musl coverage snapshot"
				"."
			<div html:id="explorer" className="explorer">
			<noscript>
				<p className="muted">
					"The interactive explorer needs JavaScript. Download the complete "
					<a html:href="/nelua/assets/nelibc-coverage-profiles.json"> "inventory and runtime profile data"
					" as JSON. The older "
					<a html:href="/nelua/assets/nelibc-coverage.json"> "musl coverage snapshot"
					" remains available."
			<h2 className="section"> "Build and historical gates"
			<dl className="kv">
				<dt> "Requirements"
				<dd>
					"Nelua and the Cosmopolitan compiler wrapper for the default hybrid build; Zig ("
					<code> "zig cc"
					") for the older profiles. GCC for the GCC profile; TinyCC mob branch for the TinyCC profile."
				<dt> "Build the measured revision"
				<dd>
					"Use the Nelibc revision and toolchain versions recorded with the comparison. The target "
					<code> "make smoke-cosmo"
					" uses "
					<code> "x86_64-unknown-cosmo-cc"
					" from Cosmopolitan 4.0.2, checks the full archive link and rejects a glibc dependency. Supply "
					<code> "COSMOCC=/path/to/cosmocc/bin/x86_64-unknown-cosmo-cc"
					". Compile consumers with Cosmopolitan headers, without "
					<code> "-Iinclude"
					"."
				<dt> "Older hybrid example"
				<dd>
					<code> "make dogfood-zig"
					" builds the hybrid archive, compiles "
					<code> "examples/incremental.c"
					", runs it and checks Nelibc's "
					<code> "memcpy"
					", "
					<code> "strlen"
					", "
					<code> "strchr"
					" and "
					<code> "strtol"
					" are the ones linked."
				<dt> "Matrices"
				<dd>
					<code> "make smoke-matrix"
					" (seven profiles), "
					<code> "make dogfood-matrix"
					" (four consumers), "
					<code> "make host-matrix"
					", "
					<code> "make host-bend-hello-zig"
					"."
				<dt> "7 November 2026 gate"
				<dd>
					"2026-11-07 on main "
					<code> "1c7240a"
					" (branch commit "
					<code> "d5f3456"
					"): Debian 12, glibc 2.36, GCC 12.2, Zig 0.17.0, Nelua "
					<code> "dabbd9ef"
					". 159 of 159 targets passed with no warnings: hybrid Zig/glibc, GCC/glibc and Zig/musl, standalone Zig and GCC, freestanding Zig and GCC, the host profile, and musl's libc-test against the hybrid and standalone archives. Until an earlier run that day the gate script had left libc-test out although the repository's gate list includes it; a "
					<code> "<limits.h>"
					" regression in GCC hybrid builds slipped through that gap and was fixed."
				<dt> "Conformance"
				<dd>
					"musl's "
					<a html:href="https://github.com/Spaceghost/nelibc/blob/main/docs/libc-test.md"> "libc-test"
					" runs against the gcc and zig hybrid archives with a committed expected-failure list that only shrinks: 112 and 118 after the first slice, 31 (gcc) and 35 (zig) in the recorded 2026-11-07 run, none of them math tests. Slice 2 fixed strftime, fnmatch, exact "
					<code> "%La"
					", the TZif reader's stack use and "
					<code> "malloc_usable_size"
					"; the math slice ported musl's exp, pow, log, trigonometric, gamma and Bessel code with its exception-flag discipline, which cleared 76 math tests. A follow-up fixed the last seven: the sign of "
					<code> "fma"
					" with a zero addend, "
					<code> "fmaf"
					" rounding and underflow in the subnormal range, the sign of "
					<code> "modfl"
					"'s fraction, and musl ports of "
					<code> "erfl"
					", "
					<code> "erfcl"
					" and "
					<code> "exp10l"
					". "
					<code> "printf"
					" now formats every long double exactly: "
					<code> "%Lf"
					", "
					<code> "%Le"
					" and "
					<code> "%Lg"
					" write the full decimal expansion of the 80-bit value and round half to even, checked against glibc on 28 cases including "
					<code> "LDBL_MAX"
					" in all 4,940 characters."
				<dt> "Standalone conformance"
				<dd>
					"libc-test also runs against the standalone archive, where Nelibc is the whole C library: Nelibc's headers only, its own "
					<code> "_start"
					", libc-test's own runner with the 100 KiB stack limit. The first run passed 255 of 343 tests with GCC; after the fixes it led to ("
					<code> "<limits.h>"
					", "
					<code> "<inttypes.h>"
					", "
					<code> "<langinfo.h>"
					", "
					<code> "<search.h>"
					" and "
					<code> "<regex.h>"
					" (nebox's Pike VM engine behind the POSIX interface) for standalone, static constructors and destructors, scanf "
					<code> "%n"
					" and "
					<code> "ungetc"
					" pushback, cancellation points and PI mutex relock, "
					<code> "ftello"
					" on append streams, "
					<code> "sem_open"
					" reuse, "
					<code> "pthread_create"
					"'s "
					<code> "EAGAIN"
					", exit after the last "
					<code> "pthread_exit"
					") 300 pass with GCC and 301 with Zig, with no timeouts; with "
					<code> "<pwd.h>"
					"/"
					<code> "<grp.h>"
					", "
					<code> "<setjmp.h>"
					" and a batch of small POSIX families since, 326 pass with GCC and 328 with Zig; with "
					<code> "iconv"
					" (UTF-8/16/32, UCS-2/4, the ISO-8859 and Windows code pages, KOI8, CP437/850, musl's "
					<code> "*"
					" replacement), "
					<code> "shm_open"
					", "
					<code> "dn_expand"
					" and a GCC "
					<code> "<tgmath.h>"
					" on top, 332 pass with GCC and 333 with Zig (all 11 and 10 failures expected and listed; one of GCC's is a libc-test "
					<code> "main"
					" without a "
					<code> "return"
					"). "
					<code> "mktime"
					" now honours a "
					<code> "tm_isdst"
					" that contradicts the date, as glibc and musl do, a fix found through nebox's "
					<code> "date -d '14 days ago'"
					". Every math test that builds passes. The rest is a written map of what is missing ("
					<code> "dl*"
					", "
					<code> "crypt"
					", "
					<code> "wordexp"
					", ...) and of what is still open (a "
					<code> "posix_spawnp"
					" null-"
					<code> "envp"
					" divergence, destroying a locked robust mutex), in "
					<a html:href="https://github.com/Spaceghost/nelibc/blob/main/docs/libc-test.md"> "docs/libc-test.md"
					"."
				<dt> "CPU baseline"
				<dd>
					"Zig builds default to "
					<code> "-mcpu=x86_64"
					"; override with "
					<code> "ZIGFLAGS='-mcpu=x86_64_v3'"
					" on purpose."
			<div className="actions">
				<a className="button" html:href="https://github.com/Spaceghost/nelibc"> "Repository"
				" "
				<a className="button button-ghost" html:href="https://github.com/Spaceghost/nelibc/blob/main/docs/quickstart.md"> "Quickstart"
				" "
				<a className="button button-ghost" html:href="https://github.com/Spaceghost/nelibc/blob/main/docs/core-roadmap.md"> "Roadmap"

export def footerLinks
	<div className="footer-links">
		<a html:href="https://github.com/Spaceghost/nelibc"> "Spaceghost/nelibc"
