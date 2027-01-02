const el = do(id) document.getElementById(id)
const status = el('bench-status')
let report

def summary
	const profiles = Object.values(report.groups).flatMap(do(group)
		Object.keys(group.entries).filter(do(name) name != 'glibc').map(do(name) group.entries[name]))
	const sum = do(key) profiles.reduce((do(total, row) total + row[key]), 0)
	const passed = sum('passed')
	const skipped = sum('skipped')
	const required = sum('total') - skipped
	const percent = 100 * passed / required
	el('pass-ring').setAttribute('stroke-dasharray', "{percent} 100")
	el('pass-percent').textContent = "{percent.toFixed(1)}%"
	el('pass-count').textContent = "{passed} of {required} passed"
	el('pass-summary').textContent = "{profiles.length} entries · {required - passed} failed · {skipped} skipped"

const meanings = {
	memcpy: 'Copy bytes between separate buffers'
	memmove: 'Copy bytes safely even if buffers overlap'
	memset: 'Fill a buffer with one byte value'
	memcmp: 'Compare two buffers in byte order'
	bcmp: 'Check whether two buffers match'
	memchr: 'Find the first matching byte'
	strlen: 'Count bytes before the string terminator'
}

def node tag, content, style
	const element = document.createElement(tag)
	element.className = style || ''
	element.textContent = content
	element

def label name
	name.replace(/^nelibc-/, '').replace(/\bgcc\b/g, 'GCC').replace(/\bftlc\b/g, 'FTLC').replace(/\bzig\b/g, 'Zig')

def gap value
	const amount = Math.abs(value)
	if amount == 0
		return 'Equal time'
	const percent = amount < 0.05 ? '<0.1' : amount.toFixed(1)
	const direction = value < 0 ? 'less' : 'more'
	"{percent}% {direction}"

def measurement title, hint, item, fn, bytes, baseline, alignment
	const key = [fn, alignment, bytes].join('/')
	const time = item.times[key]
	const ref = baseline and baseline.times[key]
	const delta = time and ref ? 100 * (time - ref) / ref : null
	const state = delta == null ? 'missing' : (Math.abs(delta) < 5 ? 'close' : (delta < 0 ? 'win' : 'loss'))
	const failure = item.failed.find(do(f) f[0] == fn)
	const reason = failure ? 'Failed check' : (item.functions.includes(fn) ? 'No timing' : 'Not built')
	{ title, hint, time, ref, delta, state, reason }

def chart id, rows, baseline
	const list = el(id)
	list.replaceChildren()
	const cols = node('div', '', 'chart-labels')
	for text in ['Case', 'Nelibc', baseline, 'Time per call']
		cols.append(node('span', text))
	list.append(cols)
	const scale = Math.max(5, ...rows.map(do(row) Math.abs(row.delta)))
	for row in rows
		const line = node('div', '', 'comparison ' + row.state)
		const name = node('div', row.title, 'case-name')
		if row.hint
			name.append(node('small', row.hint))
		line.append(name)
		for pair in [['Nelibc', row.time], [baseline, row.ref]]
			const cell = node('div', '', 'timing')
			cell.append(node('small', pair[0] + ' '), document.createTextNode(pair[1] ? pair[1].toFixed(3) + ' ns' : '—'))
			line.append(cell)
		const change = node('div', '', 'change')
		if row.delta != null
			const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg')
			svg.setAttribute('aria-hidden','true')
			const rect = document.createElementNS(svg.namespaceURI, 'rect')
			const width = 50 * Math.abs(row.delta) / scale
			const x = row.delta < 0 ? 50 - width : 50
			rect.setAttribute('x', "{x}%")
			rect.setAttribute('width', "{width}%")
			rect.setAttribute('height', '100%')
			rect.setAttribute('rx', '3')
			svg.append(rect)
			change.append(svg, node('b', gap(row.delta)))
		else
			change.append(node('b', row.time ? 'No baseline' : row.reason))
		line.append(change)
		list.append(line)

def spotlight group
	const item = group.entries['nelibc-gcc']
	const base = group.entries.glibc
	el('bench-machine').textContent = group.cpu
	const summaryBox = el('bench-summary')
	const rows = Object.keys(meanings).map(do(fn) measurement(fn, meanings[fn], item, fn, 256, base, 'aligned'))
	chart('bench-rows', rows, 'glibc')
	const insight = el('bench-takeaway')
	if base
		for pair in [['win','≥5% less time'], ['close','Under 5% apart'], ['loss','≥5% more time'], ['missing','No comparison']]
			const total = rows.filter(do(row) row.state == pair[0]).length
			const tile = node('div', '', pair[0])
			tile.append(node('b', total), node('span', pair[1]))
			summaryBox.append(tile)
		const ranked = rows.filter(do(r) r.delta != null).sort(do(a,b) a.delta - b.delta)
		const first = ranked[0]
		const last = ranked[ranked.length - 1]
		let tips = []
		if first and first.state == 'win'
			tips.push("{first.title} took {gap(first.delta)} time than glibc.")
		if last and last.state == 'loss'
			tips.push("{last.title} had the largest slowdown and took {gap(last.delta)} time.")
		insight.textContent = tips.join(' ') || (ranked.length ? 'All comparable results are within 5% of glibc.' : 'No comparable timings.')
	const note = el('bench-note')
	note.classList.toggle('excluded', item.failed.length > 0)
	note.textContent = item.failed.length ? "Excluded after a failed check — {failures(item)}." : "Passed {item.passed} required checks. Skipped {item.skipped}."

def readData file
	const response = await fetch(new URL(file, location.href), { cache: 'no-cache' })
	if !response.ok
		throw new Error(file)
	await response.json()

const sizes = [16, 64, 256, 1024, 4096, 65536]
const targets = { x86_64: 'x86-64', aarch64: 'ARM64', ftlc: 'x86-64 · FTLC', armv7: 'ARMv7' }

def failures item
	item.failed.map(do(f) f.join(' · ')).join(', ')

def grid group, title, columns
	const scroll = node('div', '', 'bench-scroll')
	scroll.tabIndex = 0
	scroll.setAttribute('role', 'region')
	scroll.setAttribute('aria-label', title)
	const table = node('table', '', 'heat')
	const header = table.createTHead().insertRow()
	for heading in ['Build', ...columns.map(do(c) c.name)]
		const cell = node('th', heading)
		cell.scope = 'col'
		header.append(cell)
	const body = table.createTBody()
	const base = group.entries.glibc
	const names = Object.keys(group.entries).filter(do(name) name != 'glibc')
	if base
		names.unshift('glibc')
	for name in names
		const item = group.entries[name]
		const line = body.insertRow()
		const caption = node('th', label(name))
		caption.scope = 'row'
		line.append(caption)
		for col in columns
			const row = measurement('', '', item, col.fn, col.bytes, base, col.align)
			const cell = line.insertCell()
			if !row.time
				cell.textContent = row.reason
				cell.className = 'missing'
			elif name == 'glibc' or !base
				cell.textContent = row.time.toFixed(3) + ' ns'
				cell.className = 'reference'
			else
				cell.className = row.state
				cell.append(node('b', row.delta == null ? 'No baseline' : gap(row.delta)), node('small', row.time.toFixed(3) + ' ns'))
	scroll.append(table)
	scroll

def platform key, group
	const panel = node('div', '', 'bench-panel')
	panel.id = key
	const header = node('div', '', 'bench-heading')
	const title = node('div', '')
	title.append(node('h2', targets[key]), node('p', group.cpu))
	const names = Object.keys(group.entries).filter(do(name) name != 'glibc')
	header.append(title, node('span', names.length == 1 ? '1 build' : "{names.length} builds"))
	panel.append(header)
	el('platforms').append(panel)
	if group.meta.emulated
		panel.append(node('p', 'QEMU checks correctness only. Timings would include the cost of emulation.'))
		for name in names
			const item = group.entries[name]
			panel.append(node('p', "{label(name)} · {item.passed} passed · {item.skipped} skipped · {item.failed.length} failed. {failures(item)}"))
		return
	const base = group.entries.glibc
	const intro = base ? 'Each percentage shows how much less or more time the build took than glibc on this CPU.' : 'FTLC ran on a separate host without a glibc baseline. Times are nanoseconds per call.'
	panel.append(node('p', intro))
	panel.append(node('h3', '256 bytes · aligned'))
	const columns = Object.keys(meanings).map(do(fn) {name: fn, fn, bytes: 256, align: 'aligned'})
	panel.append(grid(group, targets[key] + ' · 256 bytes aligned', columns))
	const reasons = new Set
	for name in names
		const item = group.entries[name]
		if item.failed.length
			reasons.add(failures(item))
	if reasons.size
		panel.append(node('p', "Failed checks — {Array.from(reasons).join(', ')}.", 'bench-warning'))
	panel.append(node('h3', 'All sizes and alignments'))
	for fn in Object.keys(meanings)
		const details = node('details', '', 'bench-drill')
		const heading = node('summary', fn)
		heading.append(node('small', meanings[fn]))
		details.append(heading)
		for align in ['aligned', 'misaligned']
			const cells = sizes.map(do(bytes)
				const name = bytes >= 1024 ? "{bytes / 1024} KiB" : "{bytes} B"
				{name, fn, bytes, align})
			const section = align == 'aligned' ? 'Aligned' : 'Misaligned'
			details.append(node('h4', section), grid(group, "{targets[key]} · {fn} · {section}", cells))
		panel.append(details)

def start
	try
		const runs = await readData('runs.json')
		const latest = runs[0]
		if !/^\d+-\d+$/.test(latest.id)
			throw new Error('Invalid run')
		report = await readData(latest.id + '.json')
		const [run, attempt] = latest.id.split('-')
		const source = latest.tag || 'Manual benchmark'
		el('bench-date').textContent = "{source} · {latest.date.slice(0,10)} UTC"
		el('run-link').href = "https://github.com/Spaceghost/nelibc/actions/runs/{run}/attempts/{attempt}"
		el('report-link').href = latest.id + '.json'
		summary()
		spotlight(report.groups.x86_64)
		for key in Object.keys(targets)
			platform(key, report.groups[key])
		const meta = report.groups.x86_64.meta
		el('bench-revisions').textContent = "Nelibc {report.revision.slice(0, 8)} · Nelua {meta.nelua.slice(0, 8)} · libcBench {meta.harness.slice(0, 8)}"
		el('bench-data').hidden = false
		status.textContent = ''
	catch error
		console.error(error)
		status.textContent = 'The latest report is unavailable. View the source on GitHub.'

start()
