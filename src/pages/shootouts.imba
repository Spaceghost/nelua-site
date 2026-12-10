import { readFileSync } from 'node:fs'

export const title = 'Live shootouts · Nelua'
export const description = 'Verified Nelua ecosystem performance comparisons, visualized with the individual timing samples and public evidence.'

const cases = JSON.parse(readFileSync('shootouts/catalog.json', 'utf8')).cases
const runs = JSON.parse(readFileSync('src/content/shootout-results.json', 'utf8'))
const pending = cases.filter(do(item) !runs.some(do(run) run.id == item.id))
const root = '/nelua/assets/shootouts/20261210/'

def label item, id
	item.participants.find(do(participant) participant.id == id).label

export def body
	<div className="shootouts-page">
		<section className="shootout-hero">
			<p className="eyebrow"> 'Nelua ecosystem · measured against the outside world'
			<h1> 'The shootouts'
			<p className="shootout-lead"> 'Real workloads. Matching output. Every sample open for inspection.'
			<div className="shootout-stats" aria-label="Publication status">
				<div>
					<strong> "{runs.length} / {cases.length}"
					<small> 'verified runs'
				<div>
					<strong> '11 rounds'
					<small> 'per published comparison'
				<div>
					<strong> '2026.12.10'
					<small> 'latest run date'
			<p className="shootout-hero-note"> 'Times are process wall time on one host, in milliseconds. Shorter bars are faster. Results describe these workloads and versions, not every use of a project.'
		<section className="shootout-section" aria-labelledby="published-heading">
			<div className="shootout-heading">
				<div>
					<p className="eyebrow"> 'Published evidence'
					<h2 id="published-heading"> 'Measured head to head'
				<p> 'Each card links to its complete timings, summary and sanitized run manifest.'
			<div className="shootout-cards">
				for run in runs
					const item = cases.find(do(a) a.id == run.id)
					const nelua = label(item, run.nelua_id)
					const outside = label(item, run.outside_id)
					const own = run.summary.medians_ms[run.nelua_id]
					const other = run.summary.medians_ms[run.outside_id]
					const winner = own < other ? nelua : outside
					const factor = Math.max(own, other) / Math.min(own, other)
					const scale = Math.max(own, other) * 1.1
					<article className="shootout-card" id=run.id>
						<div className="shootout-card-head">
							<div>
								<p className="eyebrow"> "{item.project} · {run.date}"
								<h3> item.title
							<p className="shootout-verdict">
								<strong> "{winner} {factor.toFixed(2)}× faster"
						<div className="shootout-bars" aria-label="Median process time in milliseconds">
							for participant in [item.participants.find(do(p) p.id == run.nelua_id), item.participants.find(do(p) p.id == run.outside_id)]
								<div className=(participant.kind == 'nelua' ? 'shootout-bar nelua' : 'shootout-bar outside')>
									<div className="shootout-bar-label">
										<span> participant.label
										<strong> "{run.summary.medians_ms[participant.id].toFixed(3)} ms"
									<meter min=0 max=scale value=run.summary.medians_ms[participant.id] aria-hidden="true">
						<p className="shootout-range"> "Range across 11 rounds · {nelua}: {run.min_ms[run.nelua_id].toFixed(3)}–{run.max_ms[run.nelua_id].toFixed(3)} ms · {outside}: {run.min_ms[run.outside_id].toFixed(3)}–{run.max_ms[run.outside_id].toFixed(3)} ms"
						<div className="shootout-files">
							<a href=(root + run.id + '/samples.csv') download> 'All 22 timings ↓'
							<a href=(root + run.id + '/summary.json') download> 'Summary JSON ↓'
							<a href=(root + run.id + '/manifest.json') download> 'Run manifest ↓'
			<section className="shootout-section" aria-labelledby="queue-heading">
				<div className="shootout-heading">
					<div>
						<p className="eyebrow"> 'Coverage tracker'
						<h2 id="queue-heading"> 'Next comparisons'
					<p> "{pending.length} catalog cases await matched, verified measurements. No result is shown until its samples and output checks are available."
				<div className="shootout-queue">
					for item in pending
						<article>
							<div>
								<span className="shootout-queue-project"> "{item.project} · {item.scope || 'core'}"
							<h3> item.title
							<p> "vs {item.participants.filter(do(p) p.kind == 'outside').map(do(p) p.label).join(', ')}"
							<span className="shootout-pending"> 'Awaiting run'
			<section className="shootout-method" aria-labelledby="method-heading">
				<p className="eyebrow"> 'How to read this'
				<h2 id="method-heading"> 'Method and evidence'
				<p> 'Each measured case used the same fixture and host for both tools, one warmup and 11 alternating-order rounds. The runner checked exit status and matching output before computing medians. The public manifests record the CPU, environment, fixture and executable hashes; local paths were removed before publication.'
				<p> 'Wall time includes process startup. The full sample CSV and summary JSON beside each chart let you recalculate the median. These results are snapshots; the catalog grows as more matching runners become available.'
				<a href="https://github.com/Spaceghost/nelua-site/tree/main/shootouts"> 'Inspect the case definitions and fixtures ↗'
