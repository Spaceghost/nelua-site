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

def draw
	return unless report
	const group = report.groups[target.value]
	const emulated = group.meta.emulated
	const names = Object.keys(group.entries).filter(do(name) name != 'glibc')
	const selected = profile.value
	profile.replaceChildren(new Option('All builds', ''))
	for name in names
		profile.add(new Option(name.replace(/^nelibc-/, ''), name))
	if names.includes(selected)
		profile.value = selected
	profile.disabled = names.length < 2
	const fn = operation.value
	const key = [fn, alignment.value, size.value].join('/')
	const rows = Object.entries(group.entries).filter(do(pair) !profile.value or pair[0] == profile.value or pair[0] == 'glibc').map(do(pair)
		const [name, item] = pair
		{ name, item, time: item.times[key] })
	rows.sort(do(a,b) (a.time || Infinity) - (b.time || Infinity))
	const maximum = Math.max(0, ...rows.map(do(row) row.time || 0))
	const failed = new Set
	for control in [operation, size, alignment]
		control.disabled = emulated
	el('bench-machine').textContent = group.cpu
	el('bench-title').textContent = emulated ? 'Required checks' : "{fn} · {size.selectedOptions[0].textContent}"
	el('bench-unit').textContent = emulated ? 'Correctness only' : 'ns / call · lower is better'
	const list = el('bench-rows')
	list.replaceChildren()
	for row in rows
		const { name, item, time } = row
		const label = name.replace(/^nelibc-/, '')
		const reference = name == 'glibc'
		const errors = item.failed.filter(do(f) f[0] == fn)
		for error in item.failed
			failed.add(error.join(' · '))
		const reason = errors.length ? 'Excluded' : 'Unavailable'
		const value = time ? time.toFixed(3) : (emulated ? "{item.skipped} skipped" : reason)
		const bar = time ? 100 * time / maximum : 0
		const entry = document.createElement('div')
		entry.className = reference ? 'bench-row reference' : 'bench-row'
		const caption = document.createElement('span')
		caption.textContent = label
		const number = document.createElement('b')
		number.textContent = value
		if errors.length
			number.className = 'excluded'
		const count = document.createElement('small')
		count.textContent = "{item.passed}/{item.total} checks"
		const track = document.createElement('div')
		track.className = 'bench-track'
		if time
			const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg')
			svg.setAttribute('aria-hidden', 'true')
			const rect = document.createElementNS(svg.namespaceURI, 'rect')
			rect.setAttribute('width', "{bar}%")
			rect.setAttribute('height', '100%')
			rect.setAttribute('rx', '4')
			svg.append(rect)
			track.append(svg)
		entry.append(caption, track, number, count)
		list.append(entry)
	const note = el('bench-note')
	note.classList.toggle('excluded', failed.size > 0)
	note.textContent = failed.size ? "Excluded from timing after a required check failed — {Array.from(failed).join(', ')}" : 'All required checks that ran passed.'
	el('bench-revisions').textContent = "Nelibc {report.revision.slice(0, 8)} · Nelua {group.meta.nelua.slice(0, 8)} · libcBench {group.meta.harness.slice(0, 8)}"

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
		const runs = await readData('runs.json')
		for run in runs
			const label = run.tag || 'Manual'
			selector.add(new Option("{label} · {run.date.slice(0,10)} · #{run.id}", run.id))
		selector.addEventListener('change', loadReport)
		for control in [target, profile, operation, size, alignment]
			control.addEventListener('change', draw)
		await loadReport()
	catch error
		status.textContent = 'Reports are unavailable. View the source runs on GitHub.'

start()
