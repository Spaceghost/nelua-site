const filters = document.querySelectorAll('[data-map-filter]');
const rows = document.querySelectorAll('[data-map-category]');

for (const button of filters) {
  button.addEventListener('click', () => {
    const selected = button.dataset.mapFilter;
    for (const option of filters) {
      option.setAttribute('aria-pressed', String(option === button));
    }
    for (const row of rows) {
      row.hidden = selected !== 'all' && row.dataset.mapCategory !== selected;
    }
  });
}

function openTarget() {
  const id = decodeURIComponent(location.hash.slice(1));
  if (!id) return;
  const target = document.getElementById(id);
  if (!target) return;
  for (let node = target; node; node = node.parentElement) {
    if (node.matches('details')) node.open = true;
  }
  target.scrollIntoView({ block: 'start' });
}

window.addEventListener('hashchange', openTarget);
openTarget();
