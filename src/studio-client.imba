import { examples } from './studio-examples.imba'
import './studio-style.imba'

const select = do(id) document.getElementById(id)
const source = select('studio-source')
const result = select('studio-result')
const view = select('studio-view')
const status = select('studio-status')
const examplesMenu = select('studio-example')
const optimization = select('studio-optimization')
const stop = select('studio-stop')
const download = select('studio-download')
const commands = ['run', 'emit', 'header', 'build']
const script = document.currentScript
const workerURL = new URL('./worker.js', script.src)
const stageNames = ['source', 'c', 'wasm', 'run']
let compilerWorker
let active
let timer
let request = 0
let outputs = {}
let wasm
let consoleText = ''
let chosen = examples[0]

def mark name, state
	const element = select('studio-stage-' + name)
	if state
		element.dataset.state = state
	else
		delete element.dataset.state

def display
	const name = view.value
	result.textContent = if name == 'console'
		consoleText || 'Build messages and program output will appear here.'
	else
		outputs[name] || 'Generate this file from the current Nelua source.'
	download.disabled = name == 'console' ? !wasm : !outputs[name]
	download.textContent = name == 'console' ? 'Download Wasm' : 'Download ' + (name == 'c' ? 'C' : 'header')

def invalidate
	outputs = {}
	wasm = null
	consoleText = ''
	for name in stageNames
		mark(name, name == 'source' ? 'ready' : '')
	display()

def pick name
	chosen = examples.find(do(example) example.id == name) || examples[0]
	examplesMenu.value = chosen.id
	source.value = chosen.source
	select('studio-example-note').textContent = chosen.note
	invalidate()
	status.textContent = 'Example loaded. Choose a build action to begin.'

def busy value
	examplesMenu.disabled = value
	optimization.disabled = value
	source.readOnly = value
	for name in commands
		select('studio-' + name).disabled = value
	stop.hidden = !value

def finish label
	clearTimeout(timer)
	active = null
	busy(false)
	status.textContent = label
	display()

def endWorker label
	compilerWorker.terminate() if compilerWorker
	compilerWorker = null
	if active
		mark(active.stage, '')
		finish(label)

def restartTimeout seconds
	clearTimeout(timer)
	timer = setTimeout((do endWorker('The current stage timed out. Edit the program or try again.')), seconds * 1000)

def append text
	consoleText += text
	consoleText = consoleText.slice(-131072)

def receive event
	const data = event.data
	return unless active && data.id == active.id
	switch data.kind
		when 'status'
			active.stage = data.stage
			mark(data.stage, 'active')
			status.textContent = data.label
			restartTimeout(data.stage == 'wasm' ? 120 : 8)
		when 'c'
			outputs.c = data.text
			mark('c', 'ready')
			append(data.log)
		when 'header'
			outputs.header = data.text
			mark('c', 'ready')
			append(data.log)
			view.value = 'header'
		when 'wasm'
			wasm = data.bytes
			mark('wasm', 'ready')
			append(data.log)
			unless active.action == 'run'
				append('WebAssembly built. ' + wasm.byteLength.toLocaleString() + ' bytes.\n')
		when 'run'
			mark('run', data.code == 0 ? 'ready' : 'error')
			append(data.output)
			append(data.errors)
			append('\nProcess exit: ' + data.code + '\n')
			active.exitCode = data.code
		when 'done'
			const label = {
				emit: 'Generated C is ready.'
				header: 'The C header is ready.'
				build: 'WebAssembly built. Run it or download the module.'
				run: active.exitCode == 0 ? 'Program finished.' : 'Program exited with an error.'
			}
			finish(label[data.action])
		when 'error'
			mark(data.stage, 'error')
			append(data.text)
			view.value = 'console'
			finish('Build or execution stopped. See the console.')
	display()

def start action
	return if active
	if !source.value.trim()
		status.textContent = 'Enter a Nelua program before building.'
		source.focus()
		return
	unless compilerWorker
		compilerWorker = new Worker(workerURL)
		compilerWorker.onmessage = receive
		compilerWorker.onerror = do endWorker('The browser could not load the compiler worker. Reload and try again.')
	active = {id: ++request, stage: 'c', action}
	consoleText = ''
	if action == 'run'
		mark('run', '')
	view.value = action == 'emit' ? 'c' : action == 'header' ? 'header' : 'console'
	busy(true)
	status.textContent = 'Opening the compiler…'
	display()
	restartTimeout(20)
	compilerWorker.postMessage({id: active.id, source: source.value, action, optimization: optimization.value})

def save value, filename, type
	const url = URL.createObjectURL(new Blob([value], {type}))
	const link = document.createElement('a')
	link.href = url
	link.download = filename
	link.click()
	setTimeout((do URL.revokeObjectURL(url)), 1000)

for name in commands
	select('studio-' + name).addEventListener('click', do start(name))
source.addEventListener('input', do
	invalidate()
	status.textContent = 'Source changed. Build again to refresh the results.'
)
optimization.addEventListener('change', do
	wasm = null
	consoleText = ''
	mark('wasm', '')
	mark('run', '')
	display()
	status.textContent = 'Optimization changed. Build again to compare the WebAssembly.'
)
view.addEventListener('change', display)
examplesMenu.addEventListener('change', do
	pick(examplesMenu.value)
	const url = new URL(location.href)
	url.searchParams.set('example', chosen.id)
	history.replaceState(null, '', url)
)
stop.addEventListener('click', do endWorker('Stopped. The editor is ready.'))
select('studio-source-download').addEventListener('click', do save(source.value, 'program.nelua', 'text/plain'))
download.addEventListener('click', do
	if view.value == 'console' && wasm
		save(wasm, 'program.wasm', 'application/wasm')
	elif outputs[view.value]
		save(outputs[view.value], view.value == 'c' ? 'program.c' : 'program.h', 'text/plain')
)
source.addEventListener('keydown', do(event)
	if event.key == 'Enter' && (event.ctrlKey || event.metaKey)
		event.preventDefault()
		start('run')
)
const preset = new URLSearchParams(location.search).get('example')
pick(preset) if preset
mark('source', 'ready')
busy(false)
