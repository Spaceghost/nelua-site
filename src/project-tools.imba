# Add a tab stop only when a sample or table needs keyboard scrolling.
const regions = document.querySelectorAll('main pre, main .table-wrap, main .guide-toc, main .coverage-scroll')
def checkOverflow element
	if element.scrollWidth > element.clientWidth + 1 or element.scrollHeight > element.clientHeight + 1
		element.tabIndex = 0
	else
		element.removeAttribute('tabindex')

const size = new ResizeObserver(do(entries)
	for entry in entries
		checkOverflow(entry.target)
)
for region in regions
	size.observe(region)
document.fonts.ready.then(do
	for region in regions
		checkOverflow(region)
)

def enableCopy button
	const code = button.closest('.project-snippet').querySelector('code')
	let reset
	const restore = do
		button.textContent = 'Copy'
	button.hidden = false
	button.addEventListener('click', do
		clearTimeout(reset)
		try
			await navigator.clipboard.writeText(code.textContent)
			button.textContent = 'Copied'
		catch
			const range = document.createRange()
			range.selectNodeContents(code)
			const selection = window.getSelection()
			selection.removeAllRanges()
			selection.addRange(range)
			button.textContent = 'Text selected'
		reset = setTimeout(restore, 2100)
	)

for button in document.querySelectorAll('.snippet-copy')
	enableCopy(button)
