const filters = document.getElementById('coverage-filters')
const query = document.getElementById('coverage-query')
const status = document.getElementById('coverage-status')
const upstream = document.getElementById('coverage-upstream')
const results = document.getElementById('coverage-results')
const rows = Array.from(document.querySelectorAll('.coverage-page tbody tr')).map(do(element)
	{element, name: element.querySelector('code').textContent.toLowerCase()}
)

def update
	const term = query.value.trim().toLowerCase()
	let count = 0
	for {element, name} in rows
		const matches = name.includes(term) && (!status.value || status.value == element.dataset.status) && (!upstream.value || upstream.value == element.dataset.upstream)
		element.hidden = !matches
		count++ if matches
	results.textContent = if count == rows.length
		"{count} commands"
	elif count == 0
		'No commands match these filters.'
	else
		"{count} of {rows.length} commands"

query.addEventListener('input', update)
status.addEventListener('change', update)
upstream.addEventListener('change', update)
document.getElementById('coverage-clear').addEventListener('click', do
	query.value = ''
	status.value = ''
	upstream.value = ''
	update()
	query.focus()
)
update()
filters.hidden = false
