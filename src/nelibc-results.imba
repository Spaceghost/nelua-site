const root = document.getElementById('benchmark-results')
const query = root.querySelector('#benchmark-query')
const profile = root.querySelector('#benchmark-profile')
const outcome = root.querySelector('#benchmark-outcome')
const count = root.querySelector('#benchmark-count')
const groups = Array.from(root.querySelectorAll('details')).map(do(element)
	{element, rows: Array.from(element.querySelectorAll('tbody tr'))}
)
const total = groups.reduce((do(n, group) n + group.rows.length), 0)
let previousOpen

def filter
	const term = query.value.trim().toLowerCase()
	const active = Boolean(term || profile.value || outcome.value)
	previousOpen = groups.map(do(group) group.element.open) if active && !previousOpen
	let visible = 0
	for [index, group] in groups.entries()
		const {element, rows} = group
		const inProfile = !profile.value || profile.value == element.dataset.benchmarkProfile
		let matches = 0
		for row in rows
			row.hidden = !inProfile || !row.dataset.case.includes(term) || Boolean(outcome.value && row.dataset.outcome != outcome.value)
			matches++ unless row.hidden
		element.querySelector('[data-count]').textContent = matches
		element.hidden = matches == 0
		if active
			element.open = matches > 0
		elif previousOpen
			element.open = previousOpen[index]
		visible += matches
	previousOpen = undefined unless active
	count.textContent = visible ? "{visible} of {total} results" : 'No matching results.'
	count.hidden = !active

query.addEventListener('input', filter)
profile.addEventListener('change', filter)
outcome.addEventListener('change', filter)
root.querySelector('#benchmark-clear').addEventListener('click', do
	query.value = profile.value = outcome.value = ''
	filter()
	query.focus()
)
root.querySelector('#benchmark-filters').hidden = false
filter()
