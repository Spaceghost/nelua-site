const search = document.querySelector('.learn-search')
const form = search.querySelector('form')
const input = form.elements.q
const results = document.querySelector('#learn-results')
const status = document.querySelector('#learn-status')
const normalize = do(value) value.toLowerCase().replace(/[^\p{L}\p{N}._-]+/gu, ' ').trim()
let indexRequest
let searchVersion = 0

def readIndex
	indexRequest ||= (do
		const response = await fetch(new URL('search-index.json', location.href))
		throw new Error('Documentation index unavailable') unless response.ok
		const entries = await response.json()
		entries.map(do(entry)
			{...entry, normalizedTitle: normalize(entry.title), body: normalize([entry.title, entry.chapter, entry.text].join(' '))}
		)
	)().catch(do(error)
		indexRequest = undefined
		throw error
	)
	return indexRequest

def score entry, query, terms
	return 0 unless terms.every(do(term) entry.body.includes(term))
	const title = entry.normalizedTitle
	return 100 if title == query
	return 90 if title.endsWith('.' + query) || title.endsWith(':' + query)
	return 80 if title.startsWith(query)
	return 60 if title.includes(query)
	return 40 if terms.every(do(term) title.includes(term))
	return 1 + 5 * terms.filter(do(term) title.includes(term)).length

def showResults
	const version = ++searchVersion
	const query = normalize(input.value)
	results.replaceChildren()
	unless query
		status.textContent = input.value ? 'Enter a word, module, or function name.' : ''
		return
	status.textContent = 'Searching…'
	try
		const entries = await readIndex()
		return if version != searchVersion
		const terms = query.split(/\s+/)
		const ranked = entries.map(do(entry) ({entry, score: score(entry, query, terms)}))
		const matches = ranked.filter(do(match) match.score > 0).sort(do(a,b) b.score - a.score).slice(0,12)
		status.textContent = matches.length ? "Showing {matches.length} results" : 'No matches. Try a shorter term.'
		for {entry} in matches
			const item = document.createElement('li')
			const link = document.createElement('a')
			link.href = new URL(entry.path, location.href).href
			link.textContent = entry.title
			item.append(link)
			if entry.chapter
				const context = document.createElement('span')
				context.textContent = entry.chapter
				item.append(context)
			results.append(item)
	catch
		status.textContent = 'Search is unavailable. You can open any guide below.' if version == searchVersion

form.addEventListener('submit', do(event)
	event.preventDefault()
	const url = new URL(location.href)
	if input.value.trim()
		url.searchParams.set('q', input.value.trim())
	else
		url.searchParams.delete('q')
	history.replaceState(null, '', url)
	showResults()
)
let typing
input.addEventListener('input', do
	searchVersion++
	clearTimeout(typing)
	typing = setTimeout(showResults, 140)
)
search.hidden = false
input.value = new URLSearchParams(location.search).get('q') ?? ''
showResults() if input.value
