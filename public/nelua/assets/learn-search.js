const search = document.querySelector('.learn-search');
const form = search.querySelector('form');
const input = form.elements.q;
const results = document.querySelector('#learn-results');
const status = document.querySelector('#learn-status');
const normalize = value => value.toLowerCase().replace(/[^\p{L}\p{N}._-]+/gu, ' ').trim();
let indexRequest;
let searchVersion = 0;

function readIndex() {
  indexRequest ??= fetch(new URL('search-index.json', location.href))
    .then(response => {
      if (!response.ok) throw new Error('Documentation index unavailable');
      return response.json();
    })
    .then(entries => entries.map(entry => ({
      ...entry,
      normalizedTitle: normalize(entry.title),
      body: normalize([entry.title, entry.chapter, entry.text].join(' ')),
    })))
    .catch(error => {
      indexRequest = undefined;
      throw error;
    });
  return indexRequest;
}

function score(entry, query, terms) {
  if (!terms.every(term => entry.body.includes(term))) return 0;
  const title = entry.normalizedTitle;
  if (title === query) return 100;
  if (title.endsWith('.' + query) || title.endsWith(':' + query)) return 90;
  if (title.startsWith(query)) return 80;
  if (title.includes(query)) return 60;
  if (terms.every(term => title.includes(term))) return 40;
  return 1 + 5 * terms.filter(term => title.includes(term)).length;
}

async function showResults() {
  const version = ++searchVersion;
  const query = normalize(input.value);
  results.replaceChildren();
  if (!query) {
    status.textContent = input.value ? 'Enter a word, module, or function name.' : '';
    return;
  }
  status.textContent = 'Searching…';
  try {
    const entries = await readIndex();
    if (version !== searchVersion) return;
    const terms = query.split(/\s+/);
    const matches = entries.map(entry => ({ entry, score: score(entry, query, terms) }))
      .filter(match => match.score > 0).sort((a, b) => b.score - a.score).slice(0, 12);
    status.textContent = matches.length ? `Showing ${matches.length} results` : 'No matches. Try a shorter term.';
    for (const { entry } of matches) {
      const item = document.createElement('li');
      const link = document.createElement('a');
      link.href = new URL(entry.path, location.href).href;
      link.textContent = entry.title;
      item.append(link);
      if (entry.chapter) {
        const context = document.createElement('span');
        context.textContent = entry.chapter;
        item.append(context);
      }
      results.append(item);
    }
  } catch {
    if (version === searchVersion) status.textContent = 'Search is unavailable. You can open any guide below.';
  }
}

form.addEventListener('submit', event => {
  event.preventDefault();
  const url = new URL(location.href);
  if (input.value.trim()) url.searchParams.set('q', input.value.trim());
  else url.searchParams.delete('q');
  history.replaceState(null, '', url);
  showResults();
});

let typing;
input.addEventListener('input', () => {
  searchVersion++;
  clearTimeout(typing);
  typing = setTimeout(showResults, 140);
});

search.hidden = false;
input.value = new URLSearchParams(location.search).get('q') ?? '';
if (input.value) showResults();
