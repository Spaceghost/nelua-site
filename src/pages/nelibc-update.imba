import { timingBars } from './nelibc-report.imba'
import * as run from '../nelibc-data.imba'

export const source = 'https://github.com/Spaceghost/nelibc/blob/48e9117569c03a3a2e6b4bef686f0497c0275a22'
export const guide = source + '/docs/quickstart.md'
export const gate = source + '/docs/integration-gate-20270102.md'
const history = [
	['27 Dec', run.previousMissing, '/nelua/assets/comparison-20261227/coverage.json']
	['31 Dec', 124, 'https://github.com/Spaceghost/nelibc/blob/eef798a535ed5338654d69d86c23e7b11c4e7c61/docs/integration-gate-20261231.md']
	['2 Jan', run.profiles[0].missing, gate]
]
const build = [
	'gcc -O2 -DNELIBC_STANDALONE -Iinclude -ffreestanding -fno-builtin'
	'-fno-stack-protector -fno-pie -nostdlib -static -no-pie'
	'-Wl,-e,_start,-z,noexecstack examples/report.c'
	'build/libnelibc-standalone-gcc.a -o build/report'
].join(" \\\n  ")
const commands = [
	'make lib-standalone-gcc'
	build
	'./build/report'
	"printf '1 Keine Eingabedateien\\n' | gencat --new build/de.cat -"
	'./build/report ./build/de.cat'
].join("\n")

export def changes
	<section className="chapter" id="changes" aria-labelledby="changes-title">
		<p className="chapter-label"> "Standalone · {run.when}"
		<h2 id="changes-title"> "{run.added.length} new functions for Linux tools"
		<p className="lead"> 'A command-line tool can now find files, notify another process and print an error in the reader’s language. All three work in a static executable.'
		<div className="change-grid">
			<div>
				<h3> 'What can I build?'
				<ul className="change-list">
					<li>
						<a href=(guide + '#find-source-files-without-starting-a-shell')> 'Search a directory'
						' with '
						<code> 'glob'
						' or walk every file below it with '
						<code> 'nftw'
						'.'
					<li>
						<a href=(guide + '#send-a-queued-signal-with-a-value')> 'Notify a worker'
						' with '
						<code> 'sigqueue'
						' and pass along the job number.'
					<li>
						<a href=(guide + '#print-a-message-in-another-language')> 'Report a problem'
						' on the terminal with '
						<code> 'warnx'
						' or send it to the system log with '
						<code> 'syslog'
						'.'
				<figure className="change-trend">
					<figcaption> 'Functions still missing from standalone'
					for row, i in history
						<div>
							<a href=row[2]> row[0]
							<svg html:class="meter" aria-hidden="true" viewBox="0 0 {run.previousMissing} 10" preserveAspectRatio="none">
								<rect html:class="fill-track" width=run.previousMissing height="10">
								<rect html:class=(i == 2 ? 'fill-owned' : 'fill-baseline') width=row[1] height="10">
							<b> row[1]
					<p className="micro"> "Out of {run.count(run.total)} names in musl 1.2.5 · x86-64"
			<div>
				<h3> 'One program, two languages'
				<p className="chart-description">
					<a href=(source + '/examples/report.c')><code> 'report.c'
					' asks '
					<code> 'catgets'
					' for message 1. Without a translation file, it uses the text built into the program.'
				<div className="terminal demo-output">
					<div className="terminal-bar"><span> 'Linux x86-64 · GCC'
					<pre><code>
						<span> '$ ./build/report'
						"\nreport: No input files\n\n"
						<span> '$ ./build/report ./build/de.cat'
						"\nreport: Keine Eingabedateien"
				<details id="build-report">
					<summary> 'Build and run this example'
					<p>
						'Run these commands in the Nelibc checkout with Nelua and GCC installed. Only the translation step needs GNU '
						<code> 'gencat'
						'.'
					<div className="terminal">
						<div className="terminal-bar">
							<span> 'Shell'
							<button type="button" className="copy-command" html:hidden="" aria-live="polite"> 'Copy'
						<pre><code> commands
					<a href=(guide + '#print-a-message-in-another-language')> 'How message catalogs work ↗'
		<div className="resource-links">
			<a href="#added-functions" data-inspect="standalone" data-status="added"> "Browse all {run.added.length} additions →"
			<a href="#coverage-data" data-inspect="standalone" data-status="missing"> "See the {run.profiles[0].missing} missing names →"
		<details id="added-functions">
			<summary> 'Functions added since 27 December 2026'
			<ul className="test-changes">
				for name in run.added
					<li><code> name

const formatFile = run.base + 'format-15.csv'
const measured = run.meta.format_comparison
const timing = run.sampleMedians(formatFile, measured.samples)
const operations = [
	['Short message', 'format-number', 'Print the number 7 as “request 007” in an 80-byte buffer. Small messages no longer need to clear a full stream buffer.']
	['Long padding', 'padded-field', 'Right-align “ok” in a field 1,024 bytes wide. Only seven spaces and a terminator fit in the buffer. The formatter can count the remaining bytes without writing them.']
]
const archives = [['GCC', 'gcc'], ['Zig cc', 'zig'], ['TinyCC', 'tcc']]

def formatPanel name, description
	const entries = archives.map(do(pair)
		const before = timing(name, 'before-' + pair[1])
		const after = timing(name, 'after-' + pair[1])
		const speedup = before / after
		{ label: pair[0], baseline_ns: before, nelibc_ns: after, speedup, direction: speedup > 1 ? 'faster' : (speedup < 1 ? 'slower' : 'overlap') })
	<div>
		<p className="chart-description"> description
		timingBars(entries, ['Before', 'After'])
		<p className="reading"> "For comparison, glibc took {run.fixed(timing(name, 'host-gcc'))} ns per call and Zig’s musl took {run.fixed(timing(name, 'host-musl'))} ns."
		<p className="chart-note"> 'Median nanoseconds per call. Each chart starts at zero. Percentages compare the two medians.'

export def formatting
	<section className="chapter" id="formatting" aria-labelledby="formatting-title">
		<p className="chapter-label"> 'Standalone performance'
		<h2 id="formatting-title"> 'How fast can it format a message?'
		<p className="lead">
			'We timed the same C program before and after two changes to '
			<code> 'snprintf'
			'. Pick a short message or a field that’s too wide to fit.'
		<div className="panel">
			<fieldset className="switcher timing-mode">
				<legend className="visually-hidden"> 'Choose a formatting example'
				for spec, i in operations
					<input type="radio" name="format-mode" className="switch-input" html:id="format-mode-{i}" aria-controls="format-mode-{i}-view" html:checked=(i == 0 ? '' : null)>
					<label html:for="format-mode-{i}"> spec[0]
				for spec, i in operations
					<div className="switch-view" html:id="format-mode-{i}-view">
						formatPanel(spec[1], spec[2])
		<p className="chart-note"> "{run.when} · {run.machine} · {measured.samples} alternating samples. GCC built the consumer for each standalone archive. Times include checking the output."
		<p className="upstream-links">
			<a href="https://github.com/Spaceghost/nelibc/commit/{measured.before}"> "Before · {measured.before.slice(0,7)}"
			<a href="https://github.com/Spaceghost/nelibc/commit/{run.commit}"> "After · {run.commit.slice(0,7)}"
			<a href=formatFile download> 'Raw samples (CSV)'
			<a href=(source + '/benchmarks/results/2027-01-02-bak/README.md')> 'All standalone measurements'
