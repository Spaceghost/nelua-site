export const title = 'Performance · nelibc'
export const description = 'Explore Nelibc release benchmarks by CPU, function, buffer size and alignment. See which correctness checks passed before comparing timings.'

def picker id, label, items
	<label>
		label
		<select id=id>
			for item in items
				<option value=item[0]> item[1]

export def body
	<div className="bench-lab">
		<div className="bench-intro">
			<div>
				<p className="bench-eyebrow">
					<a href="/nelua/nelibc/"> 'nelibc'
					' / libcBench'
				<h1> 'Performance'
				<p> 'How long does one call take? Compare Nelibc builds on the same machine, from 16 bytes to 64 KiB.'
				<div className="bench-source">
					picker('run-choice', 'Benchmark run', [])
					<a id="run-link" href="https://github.com/Spaceghost/nelibc/actions/workflows/libcbench.yml"> 'View run ↗'
					<a id="report-link" download="libcbench.json"> 'Download JSON ↓'
			<div className="bench-score">
				<div className="bench-dial">
					<svg viewBox="0 0 120 120" aria-hidden="true">
						<circle cx="60" cy="60" r="50" fill="none" stroke="#304773" stroke-width="10">
						<circle id="pass-ring" cx="60" cy="60" r="50" fill="none" stroke="#66ebc2" stroke-width="10" pathLength="100" stroke-dasharray="0 100" transform="rotate(-90 60 60)">
					<b id="pass-percent"> '…'
				<div>
					<span> 'Required checks'
					<strong id="pass-count"> 'Loading report'
					<small id="pass-summary">
		<noscript> 'Enable JavaScript to compare measurements, or download the reports from the linked GitHub run.'
		<p id="bench-status" role="status"> 'Loading benchmark runs…'
		<div id="bench-data" hidden=true>
			<div className="bench-controls">
				picker('target-choice', 'Runner', [['x86_64', 'x86-64'], ['aarch64','ARM64'], ['ftlc','x86-64 · FTLC'], ['armv7','ARMv7 · QEMU']])
				picker('profile-choice', 'Build', [])
				picker('fn-choice', 'Function', ['memcpy','memmove','memset','memcmp','bcmp','memchr','strlen'].map(do(f) [f,f]))
				picker('size-choice', 'Buffer size', [[16,'16 B'], [64,'64 B'], [256,'256 B'], [1024,'1 KiB'], [4096,'4 KiB'], [65536,'64 KiB']])
				picker('align-choice', 'Alignment', [['aligned','Aligned'],['misaligned','Misaligned']])
			<div className="bench-panel">
				<div className="bench-heading">
					<div>
						<h2 id="bench-title">
						<p id="bench-machine">
					<span id="bench-unit">
				<div id="bench-rows">
				<p id="bench-note">
			<details className="bench-method">
				<summary> 'How to read these results'
				<p> 'Shorter bars mean fewer nanoseconds per call. Each native run uses one CPU, five repetitions and a 20 ms minimum. The gray bar is the glibc reference on that runner. FTLC uses its own linker and a separate machine.'
				<p> 'The ring counts required checks across all Nelibc entries, excluding skipped cases and glibc. A failed check removes the affected function from timing. ARMv7 runs under QEMU for correctness only.'
				<p> 'GitHub runners are shared. Compare within one runner and run. A change between releases can reflect a different CPU or host load.'
				<a href="https://github.com/Spaceghost/libcBench/tree/main/benchmark/nelibc"> 'Read the benchmark method ↗'
				<p id="bench-revisions">
