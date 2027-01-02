import { intro, results, choices, snippet } from '../project-guide.imba'
import { parseCatalog, verification } from '../applet-catalog.mjs'
import { catalogGroup } from '../project-results.imba'
import { readFileSync } from 'node:fs'

const inventory = parseCatalog(readFileSync('public/nelua/nebox/applet-coverage.txt', 'utf8'))
const count = inventory.applets.length

export const title = 'nebox · Unix applets in Nelua · spacegho.st/nelua'
export const description = "Nebox is a native Nelua userland. Browse its {count} standalone applets, try its shell, and check command coverage against BusyBox and Toybox."

import { multicallAsset, multicall, benchRoot, runDate, source, previous, revision, led, coreScore, extraScore, filters, rows, pairs, ms, comparisons, wcComparisons, closeCalls, gzipResults, gzipInput, gzipSizeNote } from '../nebox-results.mjs'

def speedChart
	<div className="ng-speeds">
		<p id="nb-scale"> 'At 1× the commands tied. Right of the line, 2× means Nebox took half as long. Left of the line, 0.5× means it took twice as long.'
		<div className="project-switch ng-filter-set" html:role="group" aria-label="Filter speed comparisons">
			<span className="ng-compare-label"> 'Show'
			for option, i in filters
				<input className="project-radio ng-filter" type="radio" name="nb-filter" html:id="nb-show-{option.id}" html:checked=(i == 0 ? '' : null)>
				<label html:for="nb-show-{option.id}"> option.label
			<div className="project-switch ng-switch" html:role="group" aria-label="Compare Nebox with" aria-describedby="nb-scale">
				<span className="ng-compare-label"> 'Compare with'
				for panel, i in comparisons
					<input className="project-radio ng-choice" type="radio" name="nb-reference" html:id="nb-{panel.id}" html:checked=(i == 0 ? '' : null) aria-controls="nb-chart-{panel.id}">
					<label html:for="nb-{panel.id}"> panel.label
					<section id="nb-chart-{panel.id}" className="project-result ng-view" aria-labelledby="nb-{panel.id}">
						<div className="ng-key">
							<span className="ng-key-fast"> "{panel.faster} faster"
							<span className="ng-key-slow"> "{panel.slower} slower"
							if panel.equal
								<span> "{panel.equal} equal"
							<span className="ng-key-note"> "{panel.results.length} matched overall · slowest relative speed first"
						<div className="ng-comparison ng-axis" aria-hidden="true">
							<span> 'Workload'
							<div className="ng-ticks">
								for tick in panel.ticks
									<span className=(tick.parity ? 'ng-mid' : 'ng-tick')> tick.label
							<span className="ng-heading"> 'Relative speed'
							<span className="ng-heading"> 'Nebox / rival (ms)'
						<ol className="ng-comparisons">
							for entry in panel.results
								<li className="ng-comparison ng-{entry.direction} {entry.kind}">
									<span className="ng-workload">
										<strong> entry.name
										<span> "vs {entry.other}"
									<svg html:class="ng-scale" viewBox="0 0 1000 32" preserveAspectRatio="none" aria-hidden="true">
										for tick in panel.ticks
											<line html:class=(tick.parity ? 'ng-origin' : 'ng-grid') x1=tick.x x2=tick.x y1=0 y2=32 vector-effect="non-scaling-stroke">
										<rect x=entry.left width=entry.width y=10 height=12>
										<line html:class="ng-tip" x1=entry.end x2=entry.end y1=8 y2=24 vector-effect="non-scaling-stroke">
									<span className="ng-ratio">
										<strong> entry.value
										<span> entry.delta
									<span className="ng-millis" aria-label="Nebox {entry.nebox} milliseconds, {entry.other} {entry.reference} milliseconds">
										<strong> entry.nebox
										" / {entry.reference}"
						if panel.slower == 0
							<p className="ng-empty ng-no-slow"> 'No slowdowns in these matched tests.'
						if panel.faster == 0
							<p className="ng-empty ng-no-fast"> 'No speedups in these matched tests.'
						for note in panel.notes
							<p className="ng-no-result"> note
		<p className="ng-speed-note"> 'Fastest rival selects the quickest verified alternative for each workload. On this logarithmic scale, equal distances mean equal speed ratios. The totals include all matched workloads for the selected rival.'

export def body
	<div className="nebox-guide">
		intro({
			name: 'nebox'
			kicker: 'Core · Unix tools'
			title: 'Unix tools,'
			accent: 'one binary.'
			summary: "Carry {count} commands in a single static x86‑64 executable. Use Nebox to work with text, monitor processes, manage files or start an interactive POSIX shell."
			primary: ['#applets','Browse applets']
			secondary: ['#multicall','Benchmarks']
		})
		results({
			id: 'applet-coverage'
			title: 'Command coverage'
			date: "x86-64 · {verification.label}"
			more: ['/nelua/nebox/applet-coverage/','Find a command']
			views: [
				catalogGroup(inventory,'All names',null,"One square per upstream name across BusyBox and Toybox. The covered names include {inventory.executables} executables and {inventory.builtins} shell builtins.")
				catalogGroup(inventory,'Both lists','both','Command names that BusyBox and Toybox both declare. Nebox must support each required way to run a command.')
				catalogGroup(inventory,'BusyBox only','busybox','Commands in BusyBox 1.38.0 that Toybox 0.8.15 does not list.')
				catalogGroup(inventory,'Toybox only','toybox','Commands unique to Toybox 0.8.15 in this comparison, including shell builtins.')
			]
		})
		choices('How do I use Nebox?', [
			['#applets','Run one command','Pass a name to nebox, or create links so you can type each command directly.']
			['/nelua/nebox/nsh/','Start a shell','Get history search and completion through nsh, included in the same binary.']
			['#build','Build a toolbox','Compile the standalone executable and check how its commands behave.']
		])
		<section className="ng-section ng-how" aria-labelledby="inventory">
			<div className="ng-section-head">
				<h2 id="inventory"> 'BusyBox and Toybox coverage'
				<p className="ng-revision">
					<time html:datetime=verification.date> "Verified {verification.date}"
					' · '
					<a href="https://github.com/Spaceghost/nebox/commit/{verification.revision}"> verification.revision.slice(0,7)
			<div className="ng-example">
				<div>
					<p>
						"The standalone binary includes {inventory.extras.length} commands outside the upstream catalogs. Shell builtins count toward "
						<a href="#applet-coverage"> 'command coverage'
						' but do not appear in the list of executables.'
					<div className="ng-coverage-note">
						<p>
							'The catalog combines BusyBox 1.38.0 and Toybox 0.8.15. A name counts when Nebox supports each way upstream invokes it. The check reads '
							<code> '--list'
							' for executables and uses '
							<code> 'command -v'
							' inside the Nebox shell with external commands off its search path.'
						<div className="ng-links">
							<a href="/nelua/nebox/applet-coverage/"> 'Browse the full command table'
							<a href="/nelua/nebox/applet-coverage.txt"> 'Plain text'
				<figure className="ng-terminal">
					<figcaption>
						<span> 'Shell session'
						<span> 'x86-64'
					<pre>
						<code>
							<span className="ng-command"> "$ nebox --list | nebox wc -l\n"
							<span className="ng-output"> "{count}\n\n"
							<span className="ng-command"> "$ nebox sh -c 'command -v cd'\n"
							<span className="ng-output"> "cd"
		<section className="ng-section" aria-labelledby="applets">
			<div className="ng-section-head">
				<h2 id="applets"> 'Standalone applets'
				<code className="ng-invocation"> 'nebox --list'
			<p className="ng-copy">
				"The standalone build lists {count} commands, including {inventory.extras.length} outside the two upstream catalogs. Use "
				<code> 'nebox --install [-s] DIR'
				' to create a link for each applet.'
			<div className="ng-directory">
				for group in inventory.groups
					<div className="ng-group">
						<h3> group.range
						<ul className="ng-names">
							for name in group.names
								<li> name
			<div className="ng-footnotes">
				<p>
					<strong> 'New in January. '
					'Explore network tools, local accounts, boot commands and archive formats in '
					<a href="#compatibility"> 'Using the toolbox'
					'.'
				<p>
					'The optional '
					<a href="/nelua/init/"> 'Theseus Init'
					' build adds '
					<code> 'init'
					'. '
					<a href="https://spacegho.st/cascadia/#system"> 'See what ships in Cascadia.'
		<section className="ng-section" aria-labelledby="multicall">
			<div className="ng-speed-intro">
				<h2 id="multicall"> 'Speedups and slowdowns'
				<span> "Nebox {revision} · {runDate}"
			<p> "Nebox had the lowest median on {led} of {rows.length} workloads against GNU, BusyBox, Toybox and RustBox. It led on {coreScore} original tests and {extraScore} added tests in this run."
			if closeCalls
				<p> "The two fastest medians were within 2% for {closeCalls}. Small gaps can change between runs."
			speedChart()
			<p> "Each test ran on one i7-9700K core with two warmups and {multicall.rounds} measured rounds in rotating order."
			<p> "Sorting 131,072 records took {ms('sort')} ms versus {ms('sort', 'baseline')} ms for the previous build. GNU sort took {ms('sort', 'gnu')} ms. Counting lines in the same file took {ms('wc -l')} ms versus {ms('wc -l', 'gnu')} ms for GNU. For gzip decoding Nebox took {ms('gzip decode')} ms and Toybox took {ms('gzip decode', 'toybox')} ms."
			<section className="ng-encoding" aria-labelledby="nb-encoding">
				<h3 id="nb-encoding"> 'Gzip time and compressed size'
				<p> "Each tool compressed the same {gzipInput} bytes with its default settings. We checked every stream by decompressing it. {gzipSizeNote}"
				<div className="ng-encode-row ng-encode-labels" aria-hidden="true">
					<span> 'Tool'
					<span> 'Compression time'
					<span> 'File size'
				for entry in gzipResults
					<div className=(entry.id === 'nebox' ? 'ng-encode-row ng-encode-nebox' : 'ng-encode-row')>
						<strong> entry.label
						<div className="ng-encode-measure">
							<svg html:class="ng-encode-bar" viewBox="0 0 1000 10" preserveAspectRatio="none" aria-hidden="true">
								<rect x=0 y=0 width=entry.timeWidth height=10>
							<span> entry.timeLabel
						<div className="ng-encode-measure">
							<svg html:class="ng-encode-bar" viewBox="0 0 1000 10" preserveAspectRatio="none" aria-hidden="true">
								<rect x=0 y=0 width=entry.sizeWidth height=10>
							<span> entry.sizeLabel
				<p className="ng-speed-note"> 'Shorter bars mean less time or a smaller file. Each scale starts at zero.'
			<details className="ng-raw">
				<summary> 'All median times and head-to-head results'
				<div className="table-wrap" html:tabindex="0">
					<table>
						<thead>
							<tr>
								<th scope="col"> 'Workload'
								for label in ['Nebox', 'GNU', 'BusyBox', 'Toybox', 'RustBox', "Previous ({previous})"]
									<th scope="col"> label
						<tbody>
							for row in rows
								<tr>
									<th scope="row"> row.name
									for cell in row.cells
										<td>
											if cell.fastest
												<strong> cell.value
											else
												cell.value
				<p> "Times are in milliseconds. Bold marks the lowest current median. A dash means a command was unavailable. Mismatch means the output or exit status differed from the reference. Only verified results enter the charts. The last column reruns Nebox {previous} alongside {revision}."

				<p>
					'Nebox finished ahead in these matched comparisons.'
					for pair in pairs
						<span> " {pair.name} {pair.ahead}/{pair.matched}."
			<p> 'The shell rows use each toolbox’s sh applet and GNU Bash in POSIX mode. The separate shell shootout runs nsh and includes dash, ksh93, mksh, posh, yash and zsh.'
			<div className="ng-links">
				<a href=multicallAsset> 'Samples, fixtures, binary hashes and missing commands (JSON)'
				<a href="https://github.com/Spaceghost/nebox/blob/{source}/tools/compare_multicall.py"> 'Reproduce with --suite all'
				<a href="/nelua/assets/shootouts/20270102/bb70ab5/multicall.json"> 'Earlier 19-workload run'
				<a href="/nelua/shootouts/#nsh-counter"> 'Compare all eleven shells'
				<a href="/nelua/assets/shootouts/20261214/6b5535b/multicall.json"> 'December 2026 run'
		<section className="ng-section" aria-labelledby="compatibility">
			<h2 id="compatibility"> 'Using the toolbox'
			<div className="ng-features">
				<article>
					<h3> 'Shell and job control'
					<p>
						'Start an interactive shell with '
						<code> 'nebox nsh -i'
						'. Use '
						<code> 'ash'
						' for the same prompt, history and startup file. Both names run '
						<a href="/nelua/nebox/nsh/"> 'nsh'
						'. Scripts that invoke '
						<code> 'sh'
						' keep their existing defaults.'
				<article>
					<h3> 'Text and files'
					<p>
						'Search with '
						<code> 'grep'
						', edit streams with '
						<code> 'sed'
						' and process records with '
						<code> 'awk'
						'. For larger jobs, sort can spill to disk, diff can compare directory trees, and tail can follow a rotating log.'
				<article>
					<h3> 'Archives and checksums'
					<p>
						'Use '
						<code> 'tar -xJf package.tar.xz'
						' to extract an xz archive or '
						<code> 'unzip -t package.zip'
						' to check a ZIP file. Verify a downloaded file with '
						<code> 'sha256sum'
						'. Nebox also reads and writes gzip, bzip2, xz and LZMA streams.'
				<article>
					<h3> 'Processes and logs'
					<p>
						'Inspect processes with ps and top, or look up a service with '
						<code> 'pgrep -x crond'
						'. Send local messages with logger and read kernel messages with dmesg.'
				<article>
					<h3> 'Network interfaces and routes'
					<p>
						'List addresses with '
						<code> 'ip -br addr'
						', check the IPv6 routing table with '
						<code> 'ip -6 route'
						' or work out a subnet with '
						<code> 'ipcalc -nbpm 192.0.2.9/24'
						'. Use ifconfig and route for older scripts. '
						<a href="https://github.com/Spaceghost/nebox/blob/{verification.revision}/README.md#network-interfaces-and-routes"> 'See supported changes and limits.'
				<article>
					<h3> 'Boot and shutdown'
					<p>
						'Build a newc initramfs with cpio and use switch_root to start init on the installed system. The reboot, poweroff and halt commands expect an init that understands BusyBox signals. '
						<a href="https://github.com/Spaceghost/nebox/blob/{verification.revision}/tests/lifecycle.py"> 'See the diskless QEMU tests.'
				<article>
					<h3> 'Devices and kernel modules'
					<p>
						'Preview device permissions with '
						<code> 'mdev -ns'
						' before populating /dev. Inspect a driver with '
						<code> 'modinfo -F description brd'
						' or preview its dependencies with '
						<code> 'modprobe -D brd'
						'. The module tools read text indexes and handle gzip and xz images.'
				<article>
					<h3> 'Local accounts'
					<p>
						'In a trusted image tree, run '
						<code> 'nebox addgroup -R "$ROOT" -S nginx'
						' to create a system group. New users start locked. Use '
						<code> 'passwd'
						' at a terminal or '
						<code> 'chpasswd'
						' with a protected input file to set passwords. '
						<a href="https://github.com/Spaceghost/nebox/blob/{verification.revision}/README.md#local-accounts"> 'Set up the nginx service account.'
				<article>
					<h3> 'Console sessions'
					<p>
						'On a local console, getty passes a username to login. New regular accounts start with /bin/nsh unless you select another shell. Use '
						<code> 'nologin'
						' for service accounts. The '
						<code> 'su'
						' command is for root administrators. '
						<a href="https://github.com/Spaceghost/nebox/blob/{verification.revision}/README.md#local-sessions"> 'Session options and limits'
			<details className="ng-details" id="known-limits">
				<summary> 'Known limits'
				<p> 'Standalone locale data covers C, UTF-8 character handling and German collation. Some commands work byte by byte. Account enumeration reads the local databases. The grep -P option requires a build linked with static PCRE2.'
				<a href="https://github.com/Spaceghost/nebox#known-limits"> 'Applet compatibility notes'
		<section className="ng-section" aria-labelledby="build">
			<h2 id="build"> 'Build and test'
			<div className="ng-build">
				<div>
					<p>
						'Nebox links against '
						<a href="/nelua/nelibc/"> 'nelibc’s standalone archive'
						'. The conformance suite checks command output, exit status and changes to the filesystem. The coverage check tests which commands can be invoked.'
					<p> "On {verification.label}, the static x86-64 build passed {verification.checks} checks in tests/run.sh. The executable was {verification.bytes} bytes."
					<div className="ng-links">
						<a href="https://github.com/Spaceghost/nebox"> 'Nebox repository'
						<a href="https://github.com/Spaceghost/nebox/blob/{verification.revision}/tests/run.sh"> 'Conformance suite'
				snippet('Shell', "git clone https://github.com/Spaceghost/nelibc\ngit clone https://github.com/Spaceghost/nebox\nmake -C nebox nebox nebuild NELIBC=../nelibc\nmake -C nebox NELIBC=../nelibc test")

			<p>
				'On AArch64 Linux, Make selects GCC and the standalone Nelibc archive for both Nebox and nebuild. The Fedora build was tested in an AArch64 guest, where the Nebox shell ran commands and nebuild built a target and reused it on the next run. '
				<a href="/nelua/nelibc/#linux-arm64"> 'AArch64 archive and runtime checks'
			<p>
				'Try the Nebox serial shell in the Cascadia ARM64 live ISO. The default entry starts Theseus, and the UEFI menu offers OpenRC recovery. '
				<a href="https://spacegho.st/cascadia/#download-arm64"> 'ISO download and signed checksums'
				' · '
				<a href="https://spacegho.st/cascadia/#arm64-qemu"> 'QEMU boot instructions'

		<section className="ng-section" aria-labelledby="line-count">
			<h2 id="line-count"> 'Counting lines in Nelibc source'
			<p> "{runDate} · Each process read the same 1,965,199 bytes of Nelibc source from the November comparison. The bars show medians over 15 measured rounds on one i7-9700K core. Both Nebox builds and GNU wc counted 47,135 lines."
			<div className="ng-counts">
				for test in wcComparisons
					<div className="ng-count">
						<h3> "wc {test.flag}"
						<p> "{test.delta} than GNU"
						for bar in test.bars
							<div className="ng-count-row">
								<span> bar.label
								<svg html:class="ng-count-bar ng-{bar.kind}" viewBox="0 0 1000 10" preserveAspectRatio="none" aria-hidden="true">
									<rect x=0 y=0 width=bar.width height=10>
								<strong> "{bar.value} ms"
			<p className="ng-speed-note"> "Shorter bars mean less time. Each option has its own scale. Previous refers to Nebox {previous}."
			<p> 'The six-way wc shootout uses a separate generated text with the same line count. The two files differ in size and contents.'
			<div className="ng-links">
				<a href="{benchRoot}wc.csv"> 'Individual timings and counts (CSV)'
				<a href="{benchRoot}legacy.json"> 'Builds, fixtures and medians'
				<a href="/nelua/assets/ecosystem-20261121/wc.py"> 'Replay script'
				<a href="/nelua/shootouts/#nebox-wc"> 'Six-way wc comparison'
				<a href="/nelua/assets/core-shootout.zip"> 'November samples (ZIP)'
				<a href="/nelua/assets/ecosystem-20261121/reproduce.txt"> 'Builds and reproduction'

export def footerLinks
	<div className="footer-links">
		<a href="https://github.com/Spaceghost/nebox"> 'Spaceghost/nebox'
		<a href="/nelua/#core"> 'Core projects'
