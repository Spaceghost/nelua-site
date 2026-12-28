import { diagram } from './project-art.imba'

def buttonIcon icon
	<svg width="18" height="18" viewBox="0 0 20 20" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" fill="none" aria-hidden="true">
		if icon == 'arrow'
			<path d="M3 10H17M12 5L17 10L12 15">
		elif icon == 'screen'
			<path d="M2 3H18V16H2ZM5 7L8 10L5 13M11 13H14">
		else
			<path d="M4 16v-5M10 16V4M16 16V8">

export def intro page
	<header className="project-hero">
		<div className="project-copy">
			<p className="project-kicker">
				<span aria-hidden="true">
				page.kicker
			<h1 id=(page.titleId || 'project-title')>
				page.title + ' '
				<span> page.accent
			<p className="project-summary"> page.summary
			<div className="project-actions">
				<a className="project-start" href=page.primary[0]>
					page.primary[1]
					buttonIcon('arrow')
				<a href=page.secondary[0]>
					buttonIcon(page.secondary[2])
					page.secondary[1]
		diagram(page.name)

export def chapter page
	<header className="project-chapter">
		<div className="project-copy">
			<a className="project-back" href=page.back[0]> '← ' + page.back[1]
			<h1>
				page.title + ' '
				<span> page.accent
			<p className="project-summary"> page.summary
		diagram(page.name)

export def choices heading, items
	<section className="project-choices" aria-labelledby="project-options">
		<h2 id="project-options"> heading
		<div className="project-paths">
			for item in items
				<a href=item[0]>
					<h3>
						item[1]
						buttonIcon('arrow')
					<p> item[2]

def timing view
	const unit = view.unit || 'ms'
	const high = Math.max(...view.rows.map(do(row) Number(row[1])))
	if !Number.isFinite(high) or high <= 0
		throw new Error("Invalid timing series {view.caption}")
	<div className="project-reading">
		<div>
			<p className="project-measure">
				view.rows[0][1]
				<span> ' ' + unit
			<p className="project-caption"> view.caption
		<table className="project-plot" aria-label="Median time in {unit} · {view.caption}">
			<tbody>
				for row, i in view.rows
					<tr>
						<th scope="row"> row[0]
						<td aria-hidden="true">
							<svg width="100%" height="13">
								<rect width="100%" height="13" rx="4" fill="#eef3fb">
								<rect html:class="plot-bar" width=((Number(row[1]) / high * 100).toFixed(4) + '%') height="13" rx="4" fill=(i ? '#90a9dc' : '#305efa')>
						<td>
							row[1]
							<span> ' ' + unit

# Each cell is a command name in the upstream inventory. Render one SVG path
# per group so the browser does not need hundreds of individual elements.
def cells start, count, columns
	const segments = []
	let i = start
	while i < start + count
		segments.push("M{i % columns * 10} {Math.floor(i / columns) * 10}h8v8h-8z")
		i++
	return segments.join('')

def coverage view
	const columns = Math.ceil(Math.sqrt(view.total * 5))
	const height = Math.ceil(view.total / columns) * 10
	<div className="project-reading">
		<div>
			<p className="project-measure">
				(view.covered / view.total * 100).toFixed(1)
				<span> '%'
			<p className="project-caption">
				<strong> view.covered
				' of '
				<strong> view.total
				' command names covered'
		<div className="project-cells">
			<svg viewBox="0 0 {columns * 10} {height}" aria-hidden="true">
				<path d=cells(0,view.covered,columns) fill="#315efa">
				<path d=cells(view.covered,view.total - view.covered,columns) fill="#d5e0f3">
			<p>
				<span> "Covered {view.covered}"
				<span> "Missing {view.total - view.covered}"

# Native radio controls expose the selected workload to the keyboard. The
# selected result and its method stay together when the page reflows.
export def results panel
	<section className="project-panel" id=(panel.id || 'measurements') aria-labelledby="measure-title">
		<div className="project-switch" html:role="group" aria-labelledby="measure-title">
			<div className="project-panel-heading">
				<h2 id="measure-title"> panel.title
				<span> panel.date
			for view, i in panel.views
				const single = panel.views.length == 1 ? '' : null
				<input className="project-radio" type="radio" name="workload" html:id="work-{i}" html:checked=(i == 0 ? '' : null) aria-controls="plot-{i}" html:hidden=single>
				<label html:for="work-{i}" html:hidden=single> (view.label || panel.title)
				<div id="plot-{i}" className="project-result">
					if view.total
						coverage(view)
					else
						timing(view)
					<div className="project-method">
						<p> view.note
						<a href=panel.more[0]>
							panel.more[1]
							<span aria-hidden="true"> ' →'

export def snippet language, source, id = null
	<div className="project-snippet">
		<div className="snippet-bar">
			<span> language
			<button className="snippet-copy" type="button" html:hidden="" aria-live="polite"> 'Copy'
		<pre html:tabindex="0"><code id=id textContent=source>
