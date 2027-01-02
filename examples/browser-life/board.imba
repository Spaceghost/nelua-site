import { openGPU } from './webgpu.imba'
const board = document.querySelector('#life-board')
const step = document.querySelector('#life-step')
const play = document.querySelector('#life-play')
const pattern = document.querySelector('#life-pattern')
const reroll = document.querySelector('#life-reroll')
const speed = document.querySelector('#life-speed')
const counter = document.querySelector('#life-generation')
let timer = null
const reset = document.querySelector('#life-reset')
const status = document.querySelector('#life-status')
const context = board.getContext('2d')
let generation = 0
const initial = new Uint16Array(16)
let rows = new Uint16Array(16)

def draw
	context.fillStyle = '#172339'
	context.fillRect(0, 0, 320, 320)
	for y in [0...16]
		for x in [0...16]
			context.fillStyle = (rows[y] & (1 << x)) ? '#a5e2cc' : '#283b54'
			context.fillRect(x * 20 + 1, y * 20 + 1, 18, 18)
	board.setAttribute('aria-label', "Game of Life {pattern.value} at generation {generation}")
	counter.textContent = "Generation {generation}"

def pause
	if timer != null
		clearInterval(timer)
	timer = null
	play.textContent = 'Play · Wasm'
	status.textContent = 'Paused'

def restart
	pause!
	if navigator.gpu
		document.querySelector('#life-verdict').textContent = 'Ready to check this board.'
	rows.set(initial)
	generation = 0
	draw!

def load
	try
		const ruleURL = new URL('rule.mjs', document.baseURI).href
		const rules = await import(ruleURL)
		const response = await fetch('life.wasm')
		throw new Error("HTTP {response.status}") unless response.ok
		const rule = document.querySelector('#life-rule')
		const count = document.querySelector('#life-neighbors')
		const alive = document.querySelector('#life-alive')
		const answer = document.querySelector('#life-answer')
		const chart = document.querySelector('#life-table')
		const batch = document.querySelector('#life-batch')
		const compare = document.querySelector('#life-compare')
		const verdict = document.querySelector('#life-verdict')
		const decide = do(id, a, n) rules.default.decide(id >>> 0, a >>> 0, n >>> 0)
		const wasm = await WebAssembly.instantiate(await response.arrayBuffer!, {env: {decide}})
		const decisions = new Uint32Array(18)
		let gpu = null

		def inspect
			const a = Number(alive.value)
			const n = Number(count.value)
			const value = decide(Number(rule.value), a, n)
			answer.textContent = "decide({rule.value}, {a}, {n}) → {value} · " + (value ? 'Alive' : 'Empty')
			for cell, index in Array.from(chart.querySelectorAll('button'))
				cell.setAttribute('aria-pressed', String(index == 9 * a + n))

		# Every answer, including the ones sent to the GPU, comes from Bend JS.
		def selectRule
			chart.replaceChildren!
			for a in [0...2]
				const label = document.createElement('strong')
				label.textContent = a ? 'Alive' : 'Empty'
				chart.append(label)
				for n in [0...9]
					const index = 9 * a + n
					decisions[index] = decide(Number(rule.value), a, n)
					const cell = document.createElement('button')
					cell.type = 'button'
					cell.textContent = String(n)
					cell.dataset.output = String(decisions[index])
					const result = decisions[index] ? 'alive' : 'empty'
					cell.setAttribute('aria-label', "{label.textContent}, {n} neighbors becomes {result}")
					cell.title = result
					cell.dataset.index = String(index)
					chart.append(cell)
			inspect!
			restart!

		chart.addEventListener('click') do(event)
			return unless event.target.tagName == 'BUTTON'
			const index = Number(event.target.dataset.index)
			count.value = String(index % 9)
			alive.value = String(Math.floor(index / 9))
			inspect!
		for control in [alive, count]
			control.disabled = false
			control.addEventListener('change', inspect)
		rule.disabled = false
		rule.addEventListener('change', selectRule)

		def nextRows input
			const next = new Uint16Array(16)
			for y in [0...16]
				next[y] = wasm.instance.exports.next_row(input[(y + 15) % 16], input[y], input[(y + 1) % 16], Number(rule.value))
			return next

		def advance
			rows = nextRows(rows)
			generation += 1
			draw!

		if navigator.gpu
			compare.disabled = false
			batch.disabled = false
			verdict.textContent = 'Ready to check this board.'
			compare.addEventListener('click') do
				pause!
				const steps = Number(batch.value)
				const controls = [batch, compare, play, step, reset, rule, pattern, reroll]
				for control in controls
					control.disabled = true
				verdict.textContent = "Computing {steps} generations…"
				try
					unless gpu
						gpu = await openGPU!
					const history = await gpu.run(rows, decisions, steps)
					let expected = rows
					let errors = 0
					const finalRows = new Uint16Array(16)
					for tick in [0...steps]
						expected = nextRows(expected)
						for i in [0...256]
							const value = history[256 * tick + i]
							const bit = (expected[i >> 4] >> (i & 15)) & 1
							errors += 1 if value != bit
							if tick == steps - 1
								finalRows[i >> 4] |= value << (i & 15)
					if errors
						verdict.textContent = "{errors} differences. Board unchanged."
					else
						rows = finalRows
						generation += steps
						draw!
						verdict.textContent = "WebGPU → {steps} steps · All {history.length} cell updates matched Wasm."
				catch error
					gpu.device.destroy! if gpu
					gpu = null
					verdict.textContent = "WebGPU unavailable. {error.message}. Wasm playback still works."
				finally
					for control in controls
						control.disabled = false
		else
			verdict.textContent = 'WebGPU unavailable here. Try a supported browser on HTTPS or localhost. Wasm playback still works.'
		def start
			clearInterval(timer)
			timer = setInterval(advance, Number(speed.value))
			play.textContent = 'Pause'
			status.textContent = 'Playing'
		speed.addEventListener('change') do
			start! if timer != null
		speed.disabled = false
		step.addEventListener('click') do
			pause!
			advance!
		play.addEventListener('click') do
			if timer == null
				start!
			else
				pause!
		document.addEventListener('visibilitychange') do
			pause! if document.hidden
		def seed
			reroll.hidden = pattern.value != 'random'
			if pattern.value == 'random'
				crypto.getRandomValues(initial)
			else
				for y in [0...16]
					initial[y] = rules.default.seed_row(pattern.selectedIndex, y)
			restart!
		pattern.addEventListener('change', seed)
		play.disabled = false
		pattern.disabled = false
		reroll.addEventListener('click', seed)
		reset.addEventListener('click', restart)
		reset.disabled = false
		step.disabled = false
		selectRule!
		seed!
	catch error
		status.textContent = "Could not load the simulation: {error.message}"

load!
