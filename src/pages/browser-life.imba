import { readFileSync } from 'node:fs'
import { highlight } from '../example-code.mjs'
export const title = 'Game of Life · Imba, Bend, Nelua and WebGPU'
export const description = 'Call Bend from Imba, play a Nelua WebAssembly simulation and run four Nelua rules on WebGPU.'

def listing label, path
	<details>
		<summary> label
		<pre>
			<code innerHTML=highlight(readFileSync(path, 'utf8').trimEnd())>

export def body
	<section className="hero">
		<p className="eyebrow"> 'Imba · Bend JS · Nelua Wasm · WebGPU'
		<h1> 'One board, four rules'
		<p className="tagline"> 'Start with Conway’s glider. Switch the rule to see what changes, inspect a single decision or run 256 generations on WebGPU.'
	<div className="grid life-lab">
		<section>
			<div className="life-pick">
				<label for="life-rule"> 'Rule written in Nelua'
				<select id="life-rule" html:disabled="">
					<option value="0"> 'Conway · B3/S23'
					<option value="1"> 'HighLife · B36/S23'
					<option value="2"> 'Seeds · B2/S'
					<option value="3"> 'Day & Night · B3678/S34678'
			<canvas id="life-board" width="320" height="320" aria-label="Game of Life board"> 'A 16 by 16 Game of Life board.'
			<p className="life-readout">
				<span id="life-status" html:role="status"> 'Loading…'
				<span id="life-generation">
			<div className="actions">
				<button id="life-play" type="button" className="button" html:disabled=""> 'Play · Wasm'
				<button id="life-step" type="button" className="button button-ghost" html:disabled=""> 'Step once'
				<button id="life-reset" type="button" className="button button-ghost" html:disabled=""> 'Restart pattern'
			<div className="life-settings">
				<div>
					<label for="life-pattern"> 'Seed pattern'
					<select id="life-pattern" html:disabled="">
						<option value="glider"> 'Glider (default)'
						<option value="blinker"> 'Blinker'
						<option value="beacon"> 'Beacon'
						<option value="block"> 'Block'
						<option value="random"> 'Random'
				<div>
					<label for="life-speed"> 'Playback speed'
					<select id="life-speed" html:disabled="">
						<option value="240"> 'Normal · 1× (default)'
						<option value="480"> 'Slow · 0.5×'
						<option value="120"> 'Fast · 2×'
						<option value="60"> 'Fastest · 4×'
				<button id="life-reroll" type="button" className="button button-ghost" html:hidden=""> 'New random seed'
			<div className="life-check">
				<p className="eyebrow"> 'WebGPU compute'
				<h2> 'Jump ahead'
				<p> 'The GPU keeps the board in two alternating buffers. Imba checks every generation against Nelua Wasm and displays the final GPU board only if they agree.'
				<div className="life-settings">
					<div>
						<label for="life-batch"> 'Generations'
						<select id="life-batch" html:disabled="">
							for n in [1, 16, 64, 256]
								<option value=n html:selected=(n == 16 ? '' : null)> n
					<button id="life-compare" className="button" type="button" html:disabled=""> 'Run on WebGPU'
				<p id="life-verdict" html:role="status">
			<noscript> 'Enable JavaScript to play the simulation.'
		<section>
			<div className="life-rule">
				<p className="eyebrow"> 'Imba → Bend JavaScript'
				<h2> 'Will this cell survive?'
				<p> 'Choose a neighbor count in either row. Green means the cell will be alive. The first row shows births (B), the second shows survivors (S).'
				<div id="life-table" html:role="group" aria-label="Rule outcomes for zero to eight neighbors">
				<div className="life-settings">
					<div>
						<label for="life-alive"> 'Cell now'
						<select id="life-alive" html:disabled="">
							<option value="1"> 'Alive'
							<option value="0"> 'Empty'
					<div>
						<label for="life-neighbors"> 'Live neighbors'
						<select id="life-neighbors" html:disabled="">
							for n in [0...9]
								<option value=n html:selected=(n == 2 ? '' : null)> n
				<output id="life-answer" html:for="life-alive life-neighbors">
				<pre><code> "const ruleURL = new URL('rule.mjs', document.baseURI).href\nconst rules = await import(ruleURL)\nconst alive = rules.default.decide(0, 1, 2)"
				<a href="/nelua/compiler/syntax-extensions/#bend-in-the-browser"> 'Use this bridge in your project →'
			<h2> 'Follow one decision'
			<p> 'Consider an empty cell with six neighbors. In Conway it stays empty. In HighLife it comes alive. Switch between the two rules with the empty row’s 6 selected to see the result change.'
			<p> 'For WebGPU, Imba asks Bend for every combination of two cell states and nine neighbor counts. It sends those 18 answers and the board to a WGSL compute shader. Imba reads back 256 cells and checks each against Wasm.'
			<p> 'The bendjs block holds all four rules and the fixed seed patterns in typed Nelua. The compiler lowers the functions to Bend and Bend emits a JavaScript module. Imba calls it for the preview and supplies its decision function to the Wasm row loop.'
			<p>
				<a href="/nelua/performance/#life-shootout"> 'Compare the row update across six tool configurations'
			listing('1 · Nelua rules, seeds and row loop', 'examples/browser-life/life.nelua')
			listing('Native variant · the same rules through bend2 nelua', 'public/nelua/examples/life/native.nelua')
			<a href="/nelua/examples/life/native.nelua" download> 'Download native.nelua'
			listing('2 · Bend generated from Nelua', 'public/nelua/examples/life/rule.bend')
			listing('3 · JavaScript emitted by Bend', 'public/nelua/examples/life/rule.mjs')
			listing('C emitted by Nelua for the WebAssembly guest', 'public/nelua/examples/life/life.c')
			listing('WebGPU compute shader', 'examples/browser-life/life.wgsl')
			listing('Imba WebGPU adapter', 'examples/browser-life/webgpu.imba')
			listing('Imba interface', 'examples/browser-life/board.imba')
			<p>
				<a href="/nelua/examples/life/demo.tar.gz"> 'Download the runnable demo'
				' · '
				<a href="/nelua/examples/life/starter.tar.gz"> 'Get the source and build instructions'
			<p> 'Extract the demo, then serve it from the extraction directory with Python 3.'
			<pre><code> 'python3 -m http.server 8000 --bind 127.0.0.1 --directory browser-life'
			<p> 'Open http://127.0.0.1:8000/ in your browser.'
