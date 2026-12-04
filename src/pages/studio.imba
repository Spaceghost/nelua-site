import { examples } from '../studio-examples.imba'

export const title = 'Compiler Studio · Nelua.tech'
export const description = 'Edit Nelua, inspect the real generated C and C header, then compile and run WebAssembly in your browser.'

export def body
	<div className="page-content studio">
		<section className="studio-hero">
			<div>
				<h1> 'Compiler Studio'
				<p className="tagline"> 'Write Nelua. Read the C. Run the result.'
				<p> 'Use the Spaceghost Nelua compiler and Clang in your browser. Build for WebAssembly, inspect what each stage produces, and take the files with you.'
			<p className="studio-credit">
				'Nelua began with '
				<a href="https://github.com/edubart" rel="external"> 'Eduardo Bart'
				'. Thank you, Eduardo, for creating the language and making its compiler open to exploration. '
				<a href="https://nelua.io/" rel="external"> 'Visit the original Nelua site'
				'.'
		<section id="studio-app" aria-label="Nelua editor and compiler">
			<div className="studio-toolbar">
				<div className="studio-example-picker">
					<label for="studio-example"> 'Example'
					<select id="studio-example">
						for example in examples
							<option value=example.id> example.name
				<div className="studio-example-picker">
					<label for="studio-optimization"> 'Optimization'
					<select id="studio-optimization">
						<option value="O0"> 'None (-O0)'
						<option value="O2" html:selected=""> 'Optimize (-O2)'
				<div className="studio-actions">
					<button type="button" className="button" id="studio-run" html:disabled=""> 'Build & run'
					<button type="button" id="studio-emit" html:disabled=""> 'Generate C'
					<button type="button" id="studio-header" html:disabled=""> 'Generate header'
					<button type="button" id="studio-build" html:disabled=""> 'Build Wasm'
					<button type="button" id="studio-stop" html:hidden=""> 'Stop'
			<p id="studio-example-note"> examples[0].note
			<div className="studio-flow" aria-label="Build stages">
				<span id="studio-stage-source"> 'Nelua source'
				<span id="studio-stage-c"> 'Generated C'
				<span id="studio-stage-wasm"> 'WebAssembly'
				<span id="studio-stage-run"> 'Program output'
			<div className="studio-panes">
				<section className="studio-editor" aria-labelledby="studio-source-label">
					<div className="studio-panel-top">
						<label for="studio-source" id="studio-source-label"> 'program.nelua'
						<button type="button" id="studio-source-download"> 'Download source'
					<textarea id="studio-source" spellcheck="false" autocapitalize="off" autocomplete="off" rows="22"> examples[0].source
				<section className="studio-results" aria-label="Build results">
					<div className="studio-panel-top">
						<label for="studio-view"> 'View'
						<select id="studio-view">
							<option value="console"> 'Console'
							<option value="c"> 'Generated C'
							<option value="header"> 'C header'
						<button type="button" id="studio-download" html:disabled=""> 'Download'
					<pre id="studio-result" tabindex="0"> 'Run a program or generate C to see the result here.'
			<p id="studio-status" role="status"> 'Target: wasm32-wasip1. The first Wasm build loads Clang. Your code stays in this browser.'
			<noscript> 'Enable JavaScript to edit and compile here. The workshop and guides also have readable source and generated C.'
		<section className="studio-next" aria-labelledby="studio-next-title">
			<h2 id="studio-next-title"> 'Take it beyond the browser'
			<div className="grid">
				<article className="card">
					<h3><a href="/nelua/learn/installing/"> 'Build native programs'
					<p> 'Install the compiler and use your local C toolchain for a native executable.'
				<article className="card">
					<h3><a href="/nelua/learn/runtime-free/#generate-the-host-header"> 'Embed a Nelua component'
					<p> 'Export a C ABI and generate a header for the host application.'
				<article className="card">
					<h3><a href="/nelua/examples/workshop/"> 'See the language in use'
					<p> 'Run the workshop examples, inspect living systems code, or boot a Nelua-powered Linux guest.'
			<p className="meta">
				<a href="/nelua/studio/toolchain/NOTICE.txt"> 'Toolchain sources and licenses'
