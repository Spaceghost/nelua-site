import * as run from '../nelibc-ftlc.imba'
import { examples } from './nelibc-update.imba'

export const source = "https://github.com/Spaceghost/nelibc/blob/{run.revision}"
export const guide = "https://github.com/Spaceghost/nelibc/blob/{run.revision}/docs/ftlc.md"
const report = run.base + 'reproduce.md'
const data = run.base
const formatCount = do(n) n.toLocaleString('en-US')
const formatMeasure = do(n) n.toLocaleString('en-US', { minimumFractionDigits: 2, maximumFractionDigits: 2 })

def meter value, total, color
	<svg html:class="meter" viewBox="0 0 {total} 10" preserveAspectRatio="none" aria-hidden="true">
		<rect html:class="fill-track" width=total height="10">
		<rect html:class=color width=value height="10">

export def profile
	<section className="chapter" id="ftlc">
		<p className="chapter-label"> 'Compiler profile'
		<div className="ftlc-grid">
			<div>
				<h2> 'FTLC on Linux x86-64'
				<p className="lead"> 'FTLC 0.6.2 can build a static executable or use the glibc loader to open a shared library at runtime.'
				<h3> 'Try runtime loading'
				<p>
					'GCC builds Nelibc’s integer parser as '
					<code> 'libnelibc-int.so'
					'. FTLC compiles the example with experimental '
					<code> '-fdlopen'
					' support. It opens the library, parses the binary number '
					<code> '0b101010'
					' and prints 42.'
				<div className="terminal">
					<div className="terminal-bar">
						<span> 'FTLC 0.6.2 · GCC · glibc'
						<button type="button" className="copy-command" html:hidden="" aria-live="polite"> 'Copy'
					<pre><code> "ftlc --version\nmake smoke-ftlc-dlopen"
				<p>
					<a href=(guide + '#load-a-shared-object')> 'Build and load the shared parser →'
					' This experiment needs glibc. Standalone Nelibc has no dynamic loader.'
				<p>
					'For static programs, Nelibc supplies memory, strings, character checks, number parsing and IP addresses. FTLC supplies startup, allocation, streams, threads and math. '
					'FTLC 0.6.2 links the vector routines as a separate assembly object. With 0.4.26, Nelibc uses portable Nelua routines so callers compiled to object files can still link. '
					<a href=(guide + '#older-cpus')> 'Build for older CPUs →'
				<p className="upstream-links">
					<a href="#build" data-select="build-3"> 'Try the FTLC build ↑'
					<a href="/nelua/compiler/#ftlc"> 'Call Nelibc from Nelua'
					<a href="#compilers"> 'Compare compilers ↓'
			<aside className="panel ftlc-scores" aria-label="FTLC coverage and tests">
				<p className="chapter-label"> "Static results · FTLC {run.version} · {run.date}"
				<div className="ftlc-score">
					<h3> 'Names in the archive'
					<strong> "{run.coverage.count} / {formatCount(run.coverage.total)}"
				meter(run.coverage.count, run.coverage.total, 'fill-owned')
				<p>
					'Functions from the musl 1.2.5 list that Nelibc defines for FTLC. '
					<a href=(data + 'coverage.json') data-inspect="ftlc"> 'Browse names →'
				<div className="ftlc-score">
					<h3> 'libc-test passes'
					<strong> "{run.tests.passed} / {run.tests.total}"
				meter(run.tests.passed, run.tests.total, 'fill-runtime')
				<p>
					if run.tests.changed.length
						"FTLC alone passed {run.tests.alone}. The two builds differ on {run.tests.changed.length} cases."
					else
						'FTLC alone and FTLC with Nelibc passed the same cases.'
					' This suite also exercises functions supplied by FTLC.'
		<details className="ftlc-failures">
			<summary> "What happened in the other {run.tests.total - run.tests.passed} tests?"
			<p> 'These outcomes are for FTLC with Nelibc. A build error means the test source did not compile. A link error means the compiler could not produce an executable.'
			for group in run.tests.groups
				<h3> "{group.label} · {group.cases.length}"
				<ul>
					for name in group.cases
						<li><code> name
			<a href=(data + 'conformance.json')> "All {run.tests.total} cases in both builds (JSON)"
		<div className="panel ftlc-timings">
			<h3> 'Where does linking Nelibc help?'
			<p className="chart-description">
				'Each pair compares FTLC’s own runtime with the same program linked against Nelibc. Each pair has its own scale. Shorter is faster.'
			<div className="ftlc-key">
				<span> 'FTLC alone'
				<span> 'FTLC + Nelibc'
				<span> 'Median ns per call'
			for call in run.calls
				<div className="timing-group">
					<div>
						<strong> <code> call.name
						<small> call.input
					<div className="timing-bars">
						for value, i in call.values
							<div className="bar">
								meter(value, call.max, i == 0 ? 'fill-baseline' : 'fill-owned')
								<span>
									<span className="visually-hidden"> (i == 0 ? 'FTLC alone ' : 'FTLC with Nelibc ')
									value.toFixed(2)
					<div className="ratio {call.outcome}">
						"{Math.abs(100 / call.ratio - 100).toFixed(0)}%"
						<small> (call.ratio > 1 ? 'less time' : 'more time')
			<p className="reading">
				"Of {run.results.total} cases, {run.results.faster} were faster with Nelibc every round, {run.results.slower} were slower every round and {run.results.overlap} had overlapping results. "
				<a href="#benchmark-results" id="ftlc-results"> 'See all FTLC timings →'
			<p className="chart-note">
				"{run.machine} · {run.date} UTC · {run.pairs} alternating pairs. Percentages show the median change in time across pairs. FTLC keeps builtins enabled. Each result measures the linked program."
		<p className="upstream-links" id="ftlc-data">
			<a href=guide> 'FTLC setup'
			<a href=report> 'Measurement method'
			<a href=(data + 'coverage.json') id="ftlc-coverage" data-names=(run.coverage.names.join(' ')) data-revision=run.revision data-date=run.date> 'Archive names'
			<a href=(data + 'conformance.json')> 'All libc-test cases'
			<a href=(data + 'summary.csv')> 'Timings'
			<a href=(data + 'raw.csv')> 'Raw pairs'
			<a href=(data + 'integers.csv')> 'Mixed-base integers'
			<a href=(data + 'manifest.json')> 'Run manifest'

export def builds
	<section className="chapter" id="compilers">
		<p className="chapter-label"> 'Compiler comparison'
		<h2> 'One program, six builds'
		<p className="lead"> "How long does it take to compile and link a program once the Nelibc archive is ready? Every executable ran the same {run.checkCount} checks successfully."
		<p className="chart-description">
			'The '
			<a href=(examples + '/benchmarks/comparison/consumer.nelua')> 'Nelua benchmark'
			' runs 57 workloads. '
			if run.revision == '71925961d03dedad8166e7fb44a6554ce1ffc482'
				'The results below use the earlier C version. The next run will time the C file generated by Nelua.'
			else
				'Nelua generates one C file before timing begins. The clock covers compilation and linking with a prebuilt archive.'
		<div className="panel compiler-panel">
			<fieldset className="switcher compiler-switch">
				<legend className="visually-hidden"> 'Compare compiler builds'
				for metric, i in run.metrics
					<input className="switch-input" type="radio" name="compiler-mode" html:id="compiler-{i}" html:checked=(i == 0 ? '' : null) aria-controls="compiler-{i}-view">
					<label html:for="compiler-{i}"> metric.label
				for metric, i in run.metrics
					<div className="switch-view" html:id="compiler-{i}-view">
						<p className="chart-description">
							if i == 0
								"Median of {run.rounds} fresh builds in milliseconds. Shorter bars mean less time waiting for a new executable."
							else
								'Median executable size in KiB. Shared builds load glibc from a separate file. Static builds include the runtime code they use. Debug information also varies by toolchain.'
						for compiler in run.compilers
							const value = compiler[metric.key]
							<div className="compiler-row">
								<div>
									<strong> compiler.name
									<small> "{compiler.runtime} · {compiler.linkage}"
								meter(value, metric.max, compiler.id == 'ftlc' ? 'fill-owned' : 'fill-compiler')
								<span> "{formatMeasure(i == 0 ? value : value / 1024)} {metric.unit}"
			<p className="chart-note"> "{run.machine} · {run.buildDate} UTC. Builds used different runtimes and compiler defaults. TinyCC compiled the C source and Zig cc linked it."
		<details>
			<summary> 'Versions, ranges and build method'
			<p> 'Each round started with a fresh copy of the same C file. We rotated the build order, kept the toolchain caches warm and excluded one warm-up round. Timing started at the compiler invocation and stopped when the linker finished.'
			<div className="table-wrap" html:role="region" html:tabindex="0" aria-label="Compiler versions and measured build times">
				<table>
					<caption> 'Compile and link time in milliseconds · executable size in bytes'
					<thead>
						<tr>
							<th scope="col"> 'Compiler'
							<th scope="col"> 'Runtime'
							<th scope="col"> 'Median'
							<th scope="col"> 'Range'
							<th scope="col"> 'Bytes'
					<tbody>
						for row in run.compilers
							<tr>
								<th scope="row"> row.version
								<td> row.runtime
								<td> row.time.toFixed(2)
								<td> "{row.min.toFixed(2)}–{row.max.toFixed(2)}"
								<td> (row.byteMin == row.byteMax ? formatCount(row.bytes) : "{formatCount(row.byteMin)}–{formatCount(row.byteMax)}")
			<p className="upstream-links">
				<a href=(data + 'builds.csv')> 'All build samples (CSV)'
				<a href=report> 'Read the measurement notes'
				<a href=(source + '/benchmarks/comparison/README.md#ftlc-and-compiler-builds')> 'Reproduce the comparison'
