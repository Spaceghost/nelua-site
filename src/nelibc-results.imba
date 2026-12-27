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
	for group, index in groups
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
const ftlcLink = document.getElementById('ftlc-results')
if ftlcLink
	ftlcLink.addEventListener('click', do(event)
		return if event.ctrlKey or event.metaKey or event.shiftKey or event.altKey
		query.value = outcome.value = ''
		profile.value = 'ftlc'
		filter()
	)
root.querySelector('#benchmark-clear').addEventListener('click', do
	query.value = profile.value = outcome.value = ''
	filter()
	query.focus()
)
root.querySelector('#benchmark-filters').hidden = false
filter()

# The commands, plots and their selectors also work in a static document.
if navigator.clipboard && navigator.clipboard.writeText
	for button in document.querySelectorAll('.copy-command')
		button.hidden = false
		button.addEventListener('click', do(e)
			const target = e.currentTarget
			const command = target.closest('.terminal').querySelector('code')
			try
				await navigator.clipboard.writeText(command.textContent)
				target.textContent = 'Copied'
			catch error
				window.getSelection().selectAllChildren(command)
				target.textContent = 'Text selected'
			const reset = do
				target.textContent = 'Copy'
			window.setTimeout(reset, 1800)
		)

for link in document.querySelectorAll('[data-select]')
	link.addEventListener('click', do(e)
		return if e.ctrlKey or e.metaKey or e.altKey or e.shiftKey
		document.getElementById(e.currentTarget.dataset.select).checked = true
	)

const menu = document.querySelector('.site-menu')
if menu
	document.addEventListener('focusin', do(e)
		menu.open = false unless menu.contains(e.target)
	)
	document.addEventListener('click', do(e)
		menu.open = false unless menu.contains(e.target)
	)
	document.addEventListener('keydown', do(e)
		if menu.open && e.key == 'Escape'
			menu.open = false
			menu.querySelector('summary').focus()
	)

# Preserve old links to reports now inside disclosures.
def revealReport
	const id = window.location.hash.slice(1)
	return unless id
	const section = document.getElementById(id)
	return unless section
	let report = section.closest('details')
	return unless report
	while report
		report.open = true
		report = report.parentElement.closest('details')
	section.scrollIntoView()

window.addEventListener('hashchange', revealReport)
revealReport()
