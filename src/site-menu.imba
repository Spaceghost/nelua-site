# <details> works without JavaScript. Dismiss it when focus moves on and
# return keyboard users to its trigger when they press Escape.
const menu = document.querySelector('.site-menu')
if menu
	document.addEventListener('focusin', do(event)
		menu.open = false unless menu.contains(event.target)
	)
	document.addEventListener('click', do(event)
		menu.open = false if !menu.contains(event.target) or event.target.closest('a')
	)
	document.addEventListener('keydown', do(event)
		if menu.open and event.key == 'Escape'
			menu.open = false
			menu.querySelector('summary').focus()
	)

const shortcuts = document.querySelectorAll('.local-nav a[href^="#"]')
def showLocation
	for link in shortcuts
		if link.hash == window.location.hash
			link.setAttribute('aria-current', 'location')
		else
			link.removeAttribute('aria-current')

if shortcuts.length
	window.addEventListener('hashchange', showLocation)
	showLocation()
