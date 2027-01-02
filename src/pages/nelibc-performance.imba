export const title = 'Performance · nelibc'
export const description = 'Explore Nelibc release benchmarks by CPU, function, buffer size and alignment. See which correctness checks passed before comparing timings.'

export def body
	<div className="bench-lab">
		<div className="bench-intro">
			<div>
				<p className="bench-eyebrow">
					<a href="/nelua/nelibc/"> 'nelibc'
					' / libcBench'
				<h1> 'Performance'
				<p> 'See where Nelibc saves time against glibc, where it falls behind and how buffer size changes the result.'
				<div className="bench-source">
					<span id="bench-date">
					<a id="run-link" href="https://github.com/Spaceghost/nelibc/actions/workflows/libcbench.yml"> 'Source ↗'
					<a id="report-link" download="libcbench.json"> 'Download JSON ↓'
			<div className="bench-score">
				<div className="bench-dial">
					<svg viewBox="0 0 120 120" aria-hidden="true">
						<circle cx="60" cy="60" r="50" fill="none" stroke="#304773" stroke-width="10">
						<circle id="pass-ring" cx="60" cy="60" r="50" fill="none" stroke="#66ebc2" stroke-width="10" pathLength="100" stroke-dasharray="0 100" transform="rotate(-90 60 60)">
					<b id="pass-percent"> '…'
				<div>
					<span> 'Required checks · all builds'
					<strong id="pass-count"> 'Loading report'
					<small id="pass-summary">
		<noscript> 'Enable JavaScript to compare measurements, or download the reports from the linked GitHub run.'
		<p id="bench-status" role="status"> 'Loading the latest measurements…'
		<div id="bench-data" hidden=true>
			<nav className="jump-links" aria-label="Benchmark sections">
				<a href="#sizes"> 'By size'
				<a href="#overview"> 'All builds'
				<a href="#spotlight"> 'GCC example'
				<a href="#x86_64"> 'x86-64'
				<a href="#aarch64"> 'ARM64'
				<a href="#ftlc"> 'FTLC'
				<a href="#armv7"> 'ARMv7'
				<a href="#method"> 'Method'
			<div className="bench-panel" id="sizes">
				<div className="bench-heading">
					<div>
						<h2> 'Where does Nelibc beat glibc?'
						<p id="map-machine">
					<span> 'x86-64 · GCC'
				<div id="map-highlights">
				<h3 id="map-score">
				<p className="map-guide"> 'Change in time per call versus glibc. Green (−) saves time. Red (+) takes longer. Blue is within 5%. Darker cells mark gaps of at least 25%.'
				<div id="size-maps">
				<p className="map-guide">
					'Percentages are rounded. A dash means no comparison. '
					<span id="map-excluded">
					' '
					<a href="#x86_64"> 'See exact times for every build ↓'
			<div className="bench-panel" id="overview">
				<div className="bench-heading">
					<div>
						<h2> 'How often does Nelibc beat glibc?'
						<p id="spread-scope">
					<span> 'x86-64 + ARM64'
				<div id="spread-total">
				<div id="spread-key">
				<p id="spread-explain">
				<div id="spread-functions">
				<details className="bench-drill">
					<summary> 'Break down by build'
					<div id="spread-builds">
				<p className="spread-foot">
					<a href="#ftlc"> 'FTLC'
					' ran without a glibc baseline. '
					<a href="#armv7"> 'ARMv7'
					' ran correctness checks only. Neither contributes to the comparison.'
			<div className="bench-panel" id="spotlight">
				<div className="bench-heading">
					<div>
						<h2> 'Nelibc vs glibc'
						<p id="bench-machine">
					<span> 'x86-64 · GCC · 256 B aligned'
				<div id="bench-summary">
				<p id="bench-takeaway">
				<div id="bench-rows">
				<p id="bench-note">
			<div id="platforms">
			<details className="bench-method" id="method">
				<summary> 'How to read these results'
				<p> 'Each row compares one operation on one runner. We divide the difference in time by the glibc time. For example, 8 ns versus 10 ns means 20% less time. A nanosecond (ns) is one billionth of a second.'
				<p> 'The center line marks equal times. Bars to the left show time saved by Nelibc. Bars to the right show extra time. Each chart has its own scale. Differences under 5% count as close, a reading aid rather than a statistical test.'
				<p> 'Each native run uses one CPU, five repetitions and a 20 ms minimum. Shared hardware can vary. These calls alone cannot predict the speed of an entire application.'
				<p> 'The ring counts required checks across all Nelibc entries, excluding skipped cases and glibc. A failed check removes the affected function from timing. ARMv7 runs under QEMU for correctness only.'
				<a href="https://github.com/Spaceghost/libcBench/tree/main/benchmark/nelibc"> 'Read the benchmark method ↗'
				<p id="bench-revisions">
