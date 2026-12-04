import './imba-theme.imba'

const tabList = document.querySelector('.source-tabs')
const tabs = Array.from(tabList.querySelectorAll('[role="tab"]'))

def selectFile selected
	for tab in tabs
		const active = tab == selected
		tab.tabIndex = active ? 0 : -1
		tab.setAttribute('aria-selected', String(active))
		document.getElementById(tab.getAttribute('aria-controls')).hidden = !active

for [index, tab] in tabs.entries()
	const panel = document.getElementById(tab.getAttribute('aria-controls'))
	panel.setAttribute('role', 'tabpanel')
	panel.setAttribute('aria-labelledby', tab.id)
	panel.tabIndex = 0
	tab.addEventListener('click', do selectFile(tab))
	tab.addEventListener('keydown', do(event)
		const next = {
			ArrowLeft: (index + tabs.length - 1) % tabs.length
			ArrowRight: (index + 1) % tabs.length
			Home: 0
			End: tabs.length - 1
		}[event.key]
		return if next == undefined
		event.preventDefault()
		selectFile(tabs[next])
		tabs[next].focus()
		tabs[next].scrollIntoView({block: 'nearest', inline: 'nearest'})
	)
selectFile(tabs[0])
tabList.hidden = false

const opcode = document.getElementById('opcode-name')
const declaration = document.getElementById('opcode-result')
def showDeclaration
	declaration.textContent = "local asm.{opcode.value}: uint8 <comptime> = {opcode.selectedIndex}"
opcode.addEventListener('change', showDeclaration)
showDeclaration()
opcode.labels[0].hidden = false
opcode.hidden = false
