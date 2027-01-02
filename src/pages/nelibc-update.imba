import { timingBars } from './nelibc-report.imba'
import * as run from '../nelibc-data.imba'

export const source = "https://github.com/Spaceghost/nelibc/blob/{run.commit}"
export const guide = source + '/docs/quickstart.md'
export const gate = source + '/docs/integration-gate-20270102-locales.md'
const history = [
	['27 Dec', run.previousMissing, '/nelua/assets/comparison-20261227/coverage.json']
	['31 Dec', 124, 'https://github.com/Spaceghost/nelibc/blob/eef798a535ed5338654d69d86c23e7b11c4e7c61/docs/integration-gate-20261231.md']
	['2 Jan', run.profiles[0].missing, gate]
]
def build name
	[
		'gcc -O2 -DNELIBC_STANDALONE -Iinclude -ffreestanding -fno-builtin'
		'-fno-stack-protector -fno-pie -nostdlib -static -no-pie'
		"-Wl,-e,_start,-z,noexecstack examples/{name}.c"
		"build/libnelibc-standalone-gcc.a -o build/{name}"
	].join(" \\\n  ")
const commands = [
	'make lib-standalone-gcc'
	build('report')
	'./build/report'
	"printf '1 Keine Eingabedateien\\n' | gencat --new build/de.cat -"
	'./build/report ./build/de.cat'
].join("\n")

const receiptBuild = [
	'make lib-standalone-gcc'
	build('receipt')
	"printf '1 Summe\\n' | gencat --new build/de_DE.UTF-8.cat -"
	"LC_ALL=C NLSPATH='./build/%L.cat' ./build/receipt"
	"LC_ALL=de_DE.UTF-8 NLSPATH='./build/%L.cat' ./build/receipt"
	"env -u LC_ALL LC_MESSAGES=de_DE.UTF-8 LC_MONETARY=C NLSPATH='./build/%L.cat' ./build/receipt"
].join("\n")
const receipts = [
	['English', 'C', 'C', 'Total 1234.50', 'The C locale uses the built-in label and a decimal point.']
	['German', 'de_DE.UTF-8', 'de_DE.UTF-8', 'Summe 1.234,50 €', 'The catalog supplies “Summe”. The currency rules add the thousands separator, decimal comma and euro sign.']
	['Mixed', 'de_DE.UTF-8', 'C', 'Summe 1234.50', 'Keep the German label and use the C locale for the amount. The two settings are independent.']
]

def receipt
	<div id="receipt">
		<h3> 'One receipt, three ways'
		<p className="chart-description">
			'Switch the label or the currency format. One build of '
			<a href=(source + '/examples/receipt.c')><code> 'receipt.c'
			' printed all three lines.'
		<fieldset className="switcher receipt-picker">
			<legend className="visually-hidden"> 'Choose a language and currency format'
			for row, i in receipts
				<input type="radio" name="receipt-mode" className="switch-input" html:id="receipt-mode-{i}" aria-controls="receipt-mode-{i}-view" html:checked=(i == 0 ? '' : null)>
				<label html:for="receipt-mode-{i}"> row[0]
			for row, i in receipts
				<div className="switch-view" html:id="receipt-mode-{i}-view">
					<div className="receipt-stage">
						<div className="receipt-slip">
							<dl>
								<div>
									<dt> 'Label language'
									<dd> row[1]
								<div>
									<dt> 'Price format'
									<dd> row[2]
							<samp html:lang=(i == 0 ? 'en' : 'de')> row[3]
					<p className="receipt-note"> row[4]
		<details id="build-receipt">
			<summary> 'Build and run all three'
			<p>
				'Run in the Nelibc checkout on Linux x86-64 with Nelua, GCC, Make and GNU '
				<code> 'gencat'
				' installed.'
			<div className="terminal">
				<div className="terminal-bar">
					<span> 'Shell'
					<button type="button" className="copy-command" html:hidden="" aria-live="polite"> 'Copy'
				<pre><code> receiptBuild
			<p className="upstream-links">
				<a href=(guide + '#print-a-receipt-in-two-languages')> 'How it works ↗'
				<a href="#money"> 'Compare formatting times ↓'
		<details id="build-report">
			<summary> 'Translate an error message'
			<p>
				<a href=(source + '/examples/report.c')><code> 'report.c'
				' uses '
				<code> 'catgets'
				' to read the translation or fall back to “No input files”.'
			<div className="terminal">
				<div className="terminal-bar">
					<span> 'Shell'
					<button type="button" className="copy-command" html:hidden="" aria-live="polite"> 'Copy'
				<pre><code> commands
			<a href=(guide + '#print-a-message-in-another-language')> 'How message catalogs work ↗'

export def changes
	<section className="chapter" id="changes" aria-labelledby="changes-title">
		<p className="chapter-label"> "Standalone · {run.when}"
		<h2 id="changes-title"> "{run.added.length} new functions for Linux tools"
		<p className="lead"> 'Find files, notify a worker or print prices in the reader’s language. You can do all three from one static Linux program.'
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
					<li>
						<a href=(guide + '#print-a-receipt-in-two-languages')> 'Format a price'
						' with '
						<code> 'strfmon_l'
						' while other threads keep their own settings.'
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
			receipt()
		<div className="resource-links">
			<a href="#added-functions" data-inspect="standalone" data-status="added"> "Browse all {run.added.length} additions →"
			<a href="#coverage-data" data-inspect="standalone" data-status="missing"> "See the {run.profiles[0].missing} missing names →"
		<details id="added-functions">
			<summary> 'Functions added since 27 December 2026'
			<ul className="test-changes">
				for name in run.added
					<li><code> name

const formatFile = run.formatBase + 'format-15.csv'
const measured = run.formatMeta.format_comparison
const timing = run.sampleMedians(formatFile, measured.samples, measured.cpu)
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

const moneyOps = [
	['Amount', 'money-amount']
	['Two amounts', 'money-receipt']
	['Padded', 'money-padding']
]
const builds = [
	['glibc', 'host-gcc']
	['GCC', 'standalone-gcc']
	['Zig', 'standalone-zig']
	['TinyCC', 'standalone-tcc']
]
const pricing = run.meta.monetary
const machines = pricing.hosts.map(do(host)
	const path = run.base + 'monetary-' + host.id + '.csv'
	const ns = run.sampleMedians(path, pricing.samples, host.cpu)
	const rows = builds.map(do(build)
		const times = moneyOps.map(do(op) ns(op[1], build[1]))
		{ label:build[0], times })
	const maximum = Math.max(...rows.flatMap(do(row) row.times))
	{ host, path, rows, maximum })

def prices
	<div id="money">
		<h3> 'How fast is price formatting?'
		<p className="chart-description">
			'The same C program formats one amount, two amounts together or a field padded with zeros. Compare each standalone build with glibc on the same machine. Shorter bars mean less time.'
		<fieldset className="switcher money-picker">
			<legend className="visually-hidden"> 'Choose the machine used for the measurements'
			for item, i in machines
				<input type="radio" name="money-mode" className="switch-input" html:id="money-mode-{i}" aria-controls="money-mode-{i}-view" html:checked=(i == 0 ? '' : null)>
				<label html:for="money-mode-{i}"> item.host.label
			for item, i in machines
				<div className="switch-view" html:id="money-mode-{i}-view">
					const host = item.host
					<table className="money-stats">
						<caption> "{host.model} · CPU {host.cpu} · median ns per call"
						<thead>
							<tr>
								<th scope="col"> 'Build'
								for op in moneyOps
									<th scope="col"> op[0]
						<tbody>
							for row, j in item.rows
								<tr>
									<th scope="row"> row.label
									for ns in row.times
										<td>
											<span> run.fixed(ns)
											<svg html:class="meter" aria-hidden="true" viewBox="0 0 {item.maximum} 8" preserveAspectRatio="none">
												<rect html:class="fill-track" width=item.maximum height="8">
												<rect html:class=(j ? 'fill-owned' : 'fill-baseline') width=ns height="8">
					<p className="chart-note">
						"{run.when} · {pricing.samples} samples per cell. GCC {host.gcc} built the caller. It linked to glibc {host.glibc} or to a standalone archive built with GCC, Zig or TinyCC."
					<p className="upstream-links">
						<a href=item.path download> "Raw samples · {host.label} (CSV)"
						<a href=(source + '/benchmarks/results/2027-01-02-locales/README.md')> 'Repeat the measurement ↗'
		<p className="micro">
			'Times include formatting in the C locale and checking every byte. They exclude translation lookup and terminal output. '
			<a href="#receipt"> 'Try the receipt example ↑'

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
		<p className="chart-note"> "{run.formatWhen} · bak · Intel Core i5-10400 · CPU {measured.cpu} · {measured.samples} alternating samples. GCC built the consumer for each standalone archive. Times include checking the output."
		<p className="upstream-links">
			<a href="https://github.com/Spaceghost/nelibc/commit/{measured.before}"> "Before · {measured.before.slice(0,7)}"
			<a href="https://github.com/Spaceghost/nelibc/commit/{measured.after}"> "After · {measured.after.slice(0,7)}"
			<a href=formatFile download> 'Raw samples (CSV)'
			<a href=(source + '/benchmarks/results/2027-01-02-bak/README.md')> 'More message timings'
		prices()
