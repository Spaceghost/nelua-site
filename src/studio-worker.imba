import { WASI, File, OpenFile, ConsoleStdout } from '@bjorn3/browser_wasi_shim'

const tool = do(name) new URL('./toolchain/' + name, self.location.href)
const decoder = new TextDecoder
const encoder = new TextEncoder
let frontend
let clang
let editedSource
let generated
let binary
let binaryOptimization

def loadAsset name
	const response = await fetch(tool(name))
	throw new Error("Could not open {name} ({response.status}).") unless response.ok
	return response

def loadFrontend
	frontend ||= (do
		const files = loadAsset('nelua-files.json.gz').then(do(response)
			new Response(response.body.pipeThrough(new DecompressionStream('gzip'))).json()
		)
		const wasm = loadAsset('nelua-web.wasm').then(do(response) response.arrayBuffer())
		const [module, data, bytes] = await Promise.all([import(tool('nelua-web.mjs').href), files, wasm])
		{factory: module.default, data, bytes}
	)()
	return await frontend

def sink
	let total = 0
	let parts = []
	return {
		add: do(text)
			const available = 65536 - total
			if available > 0
				const chunk = text.slice(0, available)
				total += chunk.length
				parts.push(chunk)
		text: do
			parts.join('') + (total == 65536 ? '\n[Output limit reached]\n' : '')
	}

def translate source, kind
	const {factory, data, bytes} = await loadFrontend()
	const output = sink()
	const errors = sink()
	const runtime = await factory({
		wasmBinary: bytes
		print: do(text) output.add(text + '\n')
		printErr: do(text) errors.add(text + '\n')
	})
	for [name, text] in Object.entries(data)
		runtime.FS.mkdirTree(name.slice(0, name.lastIndexOf('/')))
		runtime.FS.writeFile(name, text)
	runtime.FS.writeFile('/program.nelua', source)
	const status = runtime.callMain(['/tool/bootstrap.lua', kind])
	if status != 0
		throw new Error(errors.text() || output.text() || 'Nelua could not translate this program.')
	const path = kind == 'header' ? '/generated.h' : '/generated.c'
	const text = runtime.FS.readFile(path, {encoding: 'utf8'})
	throw new Error('The generated file is too large for the studio.') if text.length > 2000000
	return {text, log: output.text() + errors.text()}

def compileC source, optimization
	clang ||= import(tool('clang.mjs').href)
	const {runClang} = await clang
	const stderr = sink()
	let files
	try
		files = await runClang([
			'clang', '--target=wasm32-unknown-wasip1', '-std=gnu11', '-' + optimization, '-lm',
			'-Wl,--max-memory=67108864', 'program.c', '-o', 'program.wasm'
		], {'program.c': source}, {
			stderr: do(bytes) if bytes then stderr.add(decoder.decode(bytes))
			fetchProgress: do return
		})
	catch error
		throw new Error(stderr.text() || error.message || 'Clang could not build this C program.')
	throw new Error('Clang did not return a WebAssembly program.') unless files['program.wasm']
	return {binary: files['program.wasm'], log: stderr.text()}

def execute wasm
	const output = sink()
	const errors = sink()
	const outputDecoder = new TextDecoder
	const errorDecoder = new TextDecoder
	const wasi = new WASI(['program'], [], [
		new OpenFile(new File([]))
		new ConsoleStdout(do(bytes) output.add(outputDecoder.decode(bytes, {stream: true})))
		new ConsoleStdout(do(bytes) errors.add(errorDecoder.decode(bytes, {stream: true})))
	])
	const {instance} = await WebAssembly.instantiate(wasm, {wasi_snapshot_preview1: wasi.wasiImport})
	const code = wasi.start(instance) ?? 0
	output.add(outputDecoder.decode())
	errors.add(errorDecoder.decode())
	return {code, output: output.text(), errors: errors.text()}

def send message
	self.postMessage(message)

self.onmessage = do(event)
	const {id, source, action} = event.data
	const optimization = event.data.optimization == 'O0' ? 'O0' : 'O2'
	let stage = 'c'
	try
		throw new Error('Use a source file smaller than 32 KiB.') if encoder.encode(source).byteLength > 32768
		if source != editedSource
			editedSource = source
			generated = null
			binary = null
		if action == 'header'
			send({id, kind: 'status', stage, label: 'Generating the C header…'})
			const result = await translate(source, 'header')
			send({id, kind: 'header', text: result.text, log: result.log})
		else
			if !generated
				send({id, kind: 'status', stage, label: 'Translating Nelua to C…'})
				generated = await translate(source, 'code')
			send({id, kind: 'c', text: generated.text, log: generated.log})
			if action == 'build' || action == 'run'
				stage = 'wasm'
				unless binary && binaryOptimization == optimization
					send({id, kind: 'status', stage, label: 'Loading Clang if needed and building WebAssembly…'})
					binary = await compileC(generated.text, optimization)
					binaryOptimization = optimization
				send({id, kind: 'wasm', bytes: binary.binary, log: binary.log})
			if action == 'run'
				stage = 'run'
				send({id, kind: 'status', stage, label: 'Running the WebAssembly program…'})
				const result = await execute(binary.binary)
				send({id, kind: 'run', ...result})
		send({id, kind: 'done', action})
	catch error
		send({id, kind: 'error', stage, text: error.message || String(error)})
