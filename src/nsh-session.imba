# The transcript is real HTML. Replay reveals it a line at a time on request.
const replay = document.getElementById('replay')
const lines = Array.from(document.querySelectorAll('#screen p'))
const motion = window.matchMedia('(prefers-reduced-motion: reduce)')
let timer

def finish
	clearTimeout(timer)
	for line in lines
		line.hidden = false
	replay.hidden = motion.matches

def showLine index
	if index == lines.length
		return finish()
	lines[index].hidden = false
	timer = setTimeout(showLine, 670, index + 1)

replay.addEventListener('click', do
	clearTimeout(timer)
	for line in lines
		line.hidden = true
	showLine(0)
)
motion.addEventListener('change', finish)
finish()
