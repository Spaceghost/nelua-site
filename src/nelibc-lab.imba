const el = do(id) document.getElementById(id)
const selector = el('run-choice')
const target = el('target-choice')
const profile = el('profile-choice')
const operation = el('fn-choice')
const size = el('size-choice')
const alignment = el('align-choice')
const status = el('bench-status')
let report
let generation = 0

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

const prior = el('prior-choice')
let older
let comparisons = 0
let runs = []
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

def measurement title, hint, item, fn, bytes, baseline
	const key = [fn, alignment.value, bytes].join('/')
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

def history group, item
	const text = el('history-text')
	el('history-rows').replaceChildren()
	if !prior.value
		text.textContent = 'This is the earliest recorded run.'
		return
	return unless older
	const before = older.groups[target.value]
	const old = before and before.entries[profile.value]
	if !old
		text.textContent = 'The older run did not include this build.'
		return
	const check = old.passed == item.passed and old.total == item.total ? "Both runs passed {item.passed} of {item.total} required checks. " : "Required checks passed {old.passed}/{old.total} before and {item.passed}/{item.total} now. "
	const failed = do(entry) entry.failed.map(do(f) f.slice(0,2).join(' / '))
	const removed = failed(old).filter(do(f) !failed(item).includes(f))
	const added = failed(item).filter(do(f) !failed(old).includes(f))
	let result = check
	if added.length
		result += "New failures — {added.join(', ')}. "
	if removed.length
		result += "No longer reported as failing — {removed.join(', ')}. "
	if group.meta.emulated
		text.textContent = result + 'Emulated runs have no timings.'
		return
	if before.cpu != group.cpu
		text.textContent = result + "The CPU changed from {before.cpu} to {group.cpu}. We cannot attribute a timing change to Nelibc."
		return
	if group.meta.harness != before.meta.harness or group.meta.nelua != before.meta.nelua
		text.textContent = result + 'The benchmark or compiler changed. Timing comparison is unavailable.'
		return
	const rows = item.functions.map(do(fn) measurement(fn, '', item, fn, size.value, old)).filter(do(row) row.delta != null)
	text.textContent = result + (rows.length ? 'Same CPU label and tools. Differences on shared hosts are approximate.' : 'No common timings.')
	if rows.length
		const less = rows.filter(do(row) row.state == 'win').length
		const more = rows.filter(do(row) row.state == 'loss').length
		text.textContent += " Of {rows.length} calls, {less} took at least 5% less time and {more} took at least 5% more."
		chart('history-rows', rows, 'Earlier')

def draw
	return unless report
	const group = report.groups[target.value]
	const names = Object.keys(group.entries).filter(do(name) name != 'glibc')
	const selected = profile.value
	if profile.dataset.target != target.value or profile.dataset.run != selector.value
		profile.replaceChildren()
		for name in names
			profile.add(new Option(label(name), name))
		profile.value = names.includes(selected) ? selected : names[0]
		profile.dataset.target = target.value
		profile.dataset.run = selector.value
	profile.disabled = names.length < 2
	const item = group.entries[profile.value]
	const base = group.entries.glibc
	const native = !group.meta.emulated
	const build = label(profile.value)
	const bytes = size.selectedOptions[0].textContent
	const context = "{bytes} · {alignment.value}"
	el('bench-revisions').textContent = "Nelibc {report.revision.slice(0, 8)} · Nelua {group.meta.nelua.slice(0, 8)} · libcBench {group.meta.harness.slice(0, 8)}"
	el('bench-machine').textContent = group.cpu
	el('bench-title').textContent = base and native ? "Nelibc ({build}) vs glibc" : "Nelibc ({build})"
	el('bench-unit').textContent = native ? context : 'Correctness only'
	el('size-panel').hidden = !native
	size.disabled = !native
	alignment.disabled = !native
	const summaryBox = el('bench-summary')
	summaryBox.replaceChildren()
	const note = el('bench-note')
	note.classList.toggle('excluded', item.failed.length > 0)
	const failures = item.failed.map(do(f) f.join(' · ')).join(', ')
	note.textContent = item.failed.length ? "Excluded after a failed check — {failures}." : "Passed {item.passed} required checks. Skipped {item.skipped}."
	const insight = el('bench-takeaway')
	history(group, item)
	if !native
		el('bench-rows').replaceChildren()
		insight.textContent = "QEMU checks whether the code works. Its timings would include the cost of emulation."
		return
	const rows = Object.keys(meanings).map(do(fn) measurement(fn, meanings[fn], item, fn, size.value, base))
	chart('bench-rows', rows, 'glibc')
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
	else
		insight.textContent = 'FTLC ran separately without glibc. Only Nelibc timings are available.'
	const fn = operation.value
	const points = Array.from(size.options).map(do(opt) measurement(opt.textContent, '', item, fn, opt.value, base))
	chart('size-rows', points, 'glibc')
	const better = points.filter(do(row) row.state == 'win').map(do(row) row.title)
	const hint = "{build} · {fn} · {alignment.value}. "
	const excluded = item.failed.some(do(test) test[0] == fn)
	el('size-hint').textContent = hint + (better.length ? "At least 5% less time than glibc at {better.join(', ')}." : meanings[fn] + '.')
	if excluded
		el('size-hint').textContent = hint + 'A required check failed, so no Nelibc timings are shown.'
	el('build-details').hidden = names.length < 2
	el('build-title').textContent = "Compare all builds for {fn} · {context}"
	const builds = names.map(do(name) measurement(label(name), '', group.entries[name], fn, size.value, base))
	chart('build-rows', builds.sort(do(a,b) (a.time || Infinity) - (b.time || Infinity)), 'glibc')

def loadEarlier
	comparisons++
	const current = comparisons
	older = null
	el('history-rows').replaceChildren()
	el('history-text').textContent = 'Loading earlier run…'
	if !prior.value
		return
	try
		const data = await readData(prior.value + '.json')
		return if current != comparisons
		older = data
		history(report.groups[target.value], report.groups[target.value].entries[profile.value])
	catch error
		if current == comparisons
			el('history-text').textContent = 'Earlier report unavailable.'

def readData file
	const response = await fetch(new URL(file, location.href), { cache: 'no-cache' })
	if !response.ok
		throw new Error(file)
	await response.json()

def loadReport
	generation++
	const request = generation
	const id = selector.value
	el('bench-data').hidden = true
	status.textContent = 'Loading measurements…'
	try
		if !/^\d+-\d+$/.test(id)
			throw new Error('Invalid run')
		const data = await readData(id + '.json')
		return if request != generation
		report = data
		older = null
		prior.replaceChildren()
		for opt in Array.from(selector.options).slice(selector.selectedIndex + 1)
			prior.add(new Option(opt.text, opt.value))
		prior.parentElement.hidden = !prior.options.length
		loadEarlier()
		const [run, attempt] = id.split('-')
		el('run-link').href = "https://github.com/Spaceghost/nelibc/actions/runs/{run}/attempts/{attempt}"
		el('report-link').href = id + '.json'
		summary()
		draw()
		el('bench-data').hidden = false
		status.textContent = ''
	catch error
		if request == generation
			status.textContent = 'Could not load this report. Try another run or open GitHub.'

def start
	size.value = '256'
	try
		runs = await readData('runs.json')
		for run in runs
			if !/^\d+-\d+$/.test(run.id)
				throw new Error("Invalid run")
			const label = run.tag || 'Manual'
			selector.add(new Option("{label} · {run.date.slice(0,10)} · #{run.id}", run.id))
		selector.addEventListener('change', loadReport)
		prior.addEventListener('change', loadEarlier)
		for control in [target, profile, operation, size, alignment]
			control.addEventListener('change', draw)
		await loadReport()
	catch error
		status.textContent = 'Reports are unavailable. View the source runs on GitHub.'

start()
