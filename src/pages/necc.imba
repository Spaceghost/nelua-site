import { intro, results, choices, snippet } from '../project-guide.imba'
import { readFileSync } from 'node:fs'
import { comparisons, field, phaseComparison } from '../necc-timings.mjs'

export const title = 'necc · Native compiler driver · Nelua at spacegho.st'
export const description = 'Build C and Nelua programs for x86-64 or freestanding AArch64 Linux, run Lua, and compile x86-64 UEFI objects.'

const timings = [
	['Compile 128 functions', '16.038', '8.727', '1.506', 'TinyCC']
	['Run six million arithmetic iterations', '20.277', '9.371', '2.099', 'Zig cc -O2']
]

const neccPassRows = [
	["Run one million Lua calls", "227.21", "176.88", "68.89"]
	["Emit C for Nelua matrix multiplication", "1132.31", "1408.89", "1158.48"]
	["Compile the Lua VM to an object", "39.73", "38.32", "12.47"]
	["Compile the arithmetic kernel", "1.62", "1.58", "0.83"]
	["Run the arithmetic kernel", "0.53", "0.52", "8.98"]
]

def compilerView name, label, caption
	const data = comparisons.find(do(item) item.short == name)
	return {
		label, caption
		rows: [['Updated necc',data.after],['Earlier necc',data.before],[data.external,data.best]]
		note: 'Median of 23 warm rounds on an i7-11700F. Each workload shows the fastest external configuration in that test. Lower is faster.'
	}

export def body
	<div className="page-content">
		intro({
			name: 'necc'
			kicker: 'Core · Compiler driver'
			title: 'C and Nelua,'
			accent: 'one driver.'
			summary: 'Build a static Linux program from C and Nelua files with necc. The driver brings the compiler, linker and standalone Nelibc together behind one command.'
			primary: ['#compile','Compile a program']
			secondary: ['#benchmarks','Benchmarks']
		})
		results({
			title: 'Compiler timings'
			date: 'x86-64 · 22 Nov 2026'
			more: ['#benchmarks','All compiler timings']
			views: [
				compilerView('128 functions','C file','To compile a C file with 128 functions')
				compilerView('Bootstrap C','Bootstrap','To compile the bootstrap compiler')
				compilerView('Run arithmetic','Run loop','To run six million arithmetic iterations in code built by necc')
			]
		})
		choices('What are you building?', [
			['#compile','A Linux program','Use the x86-64 SDK to build a binary or run Lua from the command line.']
			['#aarch64','An ARM64 binary','Supply the entry point for a freestanding build. The hosted driver uses AArch64 GCC and Nelinker.']
			['#uefi','An EFI application','Compile an x86-64 object that calls UEFI firmware, then use Nelinker to write the EFI image.']
		])
		<h2 className="section" id="compile"> 'Compile a program'
		<p>
			'These commands assume the staged SDK is installed at the distro default or selected with '
			<code> 'NECC_SYSROOT'
			'.'
		snippet('Shell', "export NECC_SYSROOT=/path/to/sdk\nprintf '%s\\n' 'int main(void) \{ return 0; }' > hello.c\nnecc hello.c -o hello\n./hello\n\nprintf '%s\\n' \"print 'hello from Nelua'\" > hello.nelua\nnecc hello.nelua -o hello-nelua\n./hello-nelua\n\nnecc --lua -e 'print(_VERSION)'")
		<p> 'For a multi-file link, pass source files, object files and static archives together. Put archives after the objects that use them. Use -c to keep the object file from a single input.'
		<p><a href="https://github.com/Spaceghost/necc"> 'necc source on GitHub'
		<h2 className="section"> 'Choose a Nelua compilation path'
		<ul>
			<li>
				<code> 'necc program.nelua'
				' uses the full Nelua frontend and TinyCC as its C backend.'
			<li>
				<code> 'necc --native program.nelua'
				' sends the full frontend’s generated C through necc’s native C frontend. This path requires the program’s generated C to fit the supported subset.'
			<li>
				<code> 'necc --direct program.nelua'
				' selects the self-hosted Nelua subset frontend and the native C backend.'
		<p> 'The C frontend is written in Nelua. Its native backend uses the x86-64 System V calling convention by default.'
		<h2 className="section" id="aarch64"> 'AArch64 freestanding builds'
		<p> 'The hosted driver uses AArch64 GCC for C and assembly, the Nelua compiler for Nelua inputs, and Nelinker for the static link. Supply the program entry point and any runtime objects or archives.'
		snippet('Shell', 'necc-hosted --aarch64 start.s main.c math.nelua -o program')
		<p> 'The mixed-source and archive smoke tests compiled, linked and ran in Fedora Incus with QEMU. NeCC’s native code generator and standalone SDK still target x86-64.'
		<p><a href="https://github.com/Spaceghost/necc/tree/e880398#aarch64-freestanding-builds"> 'Build and test AArch64 NeCC'
		<h2 className="section" id="uefi"> 'Call x86-64 UEFI firmware'
		<p>
			'When the '
			<a href="/nelua/compiler/#freestanding"> 'Nelua frontend'
			' emits C for an EFI entry point or protocol function pointer, necc honors its '
			<code> 'ms_abi'
			' attribute. Firmware can call the entry point, and the application can call firmware through a pointer stored in a protocol table.'
		<p>
			'The '
			<a href="/nelua/neboot/#ovmf"> 'neboot verification'
			' exercises both directions. The compiler emits an ELF object for '
			<a href="/nelua/nelinker/#uefi"> 'nelinker’s EFI output mode'
			'.'
		<h2 className="section" id="linker"> 'Link with nelinker'
		<p>
			'The 19 November 2026 toolchain build accepts an absolute linker path in '
			<code> 'NECC_NELINKER'
			'. With both tools on your PATH and the same SDK selected, rebuild the C example above using '
			<a href="/nelua/nelinker/"> 'nelinker'
			' for its final static link.'
		snippet('Shell', 'export NECC_NELINKER="$(command -v nelinker)"\nnecc hello.c -o hello\n./hello')
		<p>
			'The SDK’s TinyCC still handles C preprocessing and assembly. When '
			<code> 'NECC_NELINKER'
			' is unset, TinyCC also handles the final link. To see which archive member supplies a symbol, try the '
			<a href="/nelua/nelinker/#archive"> 'direct archive example'
			'.'
		<h2 className="section" id="benchmarks"> 'Compiler timings'
		<h3 id="arithmetic"> 'Generated arithmetic'
		<p> 'On 22 November 2026 the six-million-iteration kernel took 1.629 ms with necc 7ed048c, 1.612 ms with 22180f5 and 3.048 ms with Zig cc -O2. Both necc revisions already include the loop optimization.'
		<p> 'When a register-only integer loop has a unit-stride counter and a state update that is linear in the state and counter, necc can combine 16 iterations. It uses the scalar loop for the remainder. The compiler derives the coefficients and any low-bit mask from the program. Calls, volatile accesses and other observable effects keep the original loop. Both necc builds emitted 154 bytes of machine code for this kernel.'
		<p>
			'Each time below is a median in milliseconds over 23 warm, interleaved rounds on one Intel Core i7-11700F core. The external field contains 13 compiler configurations. Text size is the number of bytes of machine code in necc’s object. The two Lua tables contain data.'
		<div className="table-wrap" html:role="region" aria-label="Updated compiler medians and object sizes" html:tabindex="0">
			<table>
				<caption> 'Static x86-64 Linux · 22 November 2026'
				<thead>
					<tr>
						<th scope="col"> 'Workload'
						<th className="num" scope="col"> 'necc before (ms)'
						<th className="num" scope="col"> 'Updated necc (ms)'
						<th scope="col"> 'Fastest external (ms)'
						<th className="num" scope="col"> 'necc text (B)'
				<tbody>
					for row in comparisons
						<tr>
							<th scope="row"> row.label
							<td className="num"> row.before
							<td className="num"> row.after
							<td> "{row.best} · {row.external}"
							<td className="num"> row.bytes
		<p> 'In the 21 November validation, the optimized executable finished ahead of Zig in all 42 rounds of an independent repeat. Across 57 loop shapes, both necc versions matched the reference on 26,299 inputs. Lua’s string-hash routine kept identical machine code and passed 263,688 output checks.'
		<details>
			<summary> 'Compare every compiler configuration'
			<div className="table-wrap" html:role="region" aria-label="Complete compiler field in milliseconds" html:tabindex="0">
				<table>
					<caption> 'Median milliseconds by workload'
					<thead>
						<tr>
							<th scope="col"> 'Compiler'
							for work in comparisons
								<th className="num" scope="col"> work.short
					<tbody>
						for tool in field
							<tr>
								<th scope="row"> tool.label
								for median in tool.medians
									<td className="num"> median
		<p className="upstream-links">
			<a href="/nelua/assets/core-shootout.zip"> '22 November medians and all 2,760 samples (ZIP)'
			<a href="/nelua/assets/necc-codegen-20261121/focused-samples.csv"> 'Three-way arithmetic repeat (CSV)'
			<a href="/nelua/assets/necc-codegen-20261121/method.txt"> 'Method and checks'
			<a href="/nelua/assets/necc-codegen-20261121/runtime-replay.py"> 'Replay the runtime comparison'
			<a href="/nelua/assets/necc-codegen-20261121/independent-checks.tar.gz"> 'Independent loop and Lua checks'
		<h3 id="switch-dispatch"> "Lua VM and arithmetic workloads"
		<p> "On 22 November 2026 we rebuilt the Lua VM with two necc revisions and SDK TinyCC on an Intel Core i7-11700F. The interpreter shares every other object. Medians exclude one warm-up and cover 15 million-call runs, nine frontend runs and 11 object-build or arithmetic runs."
		<div className="table-wrap" html:tabindex="0">
			<table>
				<thead>
					<tr>
						<th scope="col"> "Workload"
						<th scope="col"> "e1eab18 (ms)"
						<th scope="col"> "22180f5 (ms)"
						<th scope="col"> "TinyCC (ms)"
				<tbody>
					for row in neccPassRows
						<tr>
							<th scope="row"> row[0]
							<td className="num"> row[1]
							<td className="num"> row[2]
							<td className="num"> row[3]
		<p> "Each Lua workload returned the expected result. All three frontend runs emitted byte-identical C at the same output path. All three arithmetic programs returned the same eight bytes."
		<details id="vm-samples">
			<summary> 'Individual VM and arithmetic samples (nanoseconds)'
			<p> 'Million calls'
			<pre html:tabindex="0"> readFileSync('src/content/vm.csv', 'utf8').trimEnd()
			<p> 'Frontend'
			<pre html:tabindex="0"> readFileSync('src/content/frontend-vm.csv', 'utf8').trimEnd()
			<p> 'Object builds and arithmetic'
			<pre html:tabindex="0"> readFileSync('src/content/necc-three.csv', 'utf8').trimEnd()
		<p className="upstream-links">
			<a href="/nelua/assets/ecosystem-20261121/replay.tar.gz"> 'Replay scripts'
		<h3> 'Earlier SDK comparison'
		<p> 'Earlier on 21 November, changing the SDK preprocessor cut the 128-function compile from 9.370 to 5.425 ms. Both SDKs used the same necc executable and emitted byte-identical objects. The old arithmetic executable took 9.729 ms against Zig’s 3.071 ms. Zig combined four recurrence steps per group, while that necc build executed one step at a time.'
		<p className="upstream-links">
			<a href="/nelua/assets/necc-20261121/summary.csv"> 'SDK comparison (CSV)'
			<a href="/nelua/assets/necc-20261121/samples.csv"> 'Individual SDK timings (CSV)'
			<a href="/nelua/assets/necc-20261121/arithmetic-control.csv"> 'Zig loop-unrolling control (CSV)'
			<a href="/nelua/assets/necc-20261121/method.txt"> 'SDK comparison method'
		<h3 id="compiler-phases"> 'Compiler phase timings'
		<p>
			'Preprocessing the 128-function input fell from 5.337 to 1.979 ms in a separate 25-round comparison. The updated necc frontend took 2.736 ms on that preprocessed C, and the SDK assembler took 2.575 ms on its output. TinyCC compiled the original C directly in 2.371 ms. Each figure includes a separate process launch. The complete updated necc path took 5.231 ms. Standalone stage medians include repeated startup overhead and do not add up to the end-to-end time.'
		<div className="table-wrap" html:role="region" aria-label="Individual compilation phases in milliseconds" html:tabindex="0">
			<table>
				<caption> 'Median milliseconds for each SDK · necc 7ed048c · 22 November 2026'
				<thead>
					<tr>
						<th scope="col"> 'Phase'
						<th className="num" scope="col"> 'Tiny C, before'
						<th className="num" scope="col"> 'Tiny C, updated'
						<th className="num" scope="col"> '128 functions, before'
						<th className="num" scope="col"> '128 functions, updated'
				<tbody>
					for row in phaseComparison
						<tr>
							<th scope="row"> row.label
							for median in row.medians
								<td className="num"> median
		<p className="upstream-links">
			<a href="/nelua/assets/core-shootout.zip"> 'Phase medians, 600 samples and verified output hashes (ZIP)'
		<h3> '19 November 2026 toolchain comparison'
		<p>
			'In the '
			<time html:datetime="2026-11-19"> '19 November 2026'
			' static x86-64 Linux shootout, necc improved on its previous release. Other compilers led all six compile-time cases and both generated-program runtime cases. The table shows median milliseconds over 23 warm, interleaved rounds. Each tool had to produce the expected result.'
		<div className="table-wrap" html:role="region" aria-label="Median compiler and program times in milliseconds" html:tabindex="0">
			<table>
				<thead>
					<tr>
						<th scope="col"> 'Workload'
						<th className="num" scope="col"> 'Previous necc (ms)'
						<th className="num" scope="col"> 'GCC-built necc (ms)'
						<th scope="col"> 'Fastest external (ms)'
				<tbody>
					for row in timings
						<tr>
							<th scope="row"> row[0]
							<td className="num"> row[1]
							<td className="num"> row[2]
							<td> "{row[3]} · {row[4]}"
		<p> 'A separate 25-round measurement of the 128-function input put standalone preprocessing at 4.892 ms. TinyCC finished the entire compile in 1.526 ms in that run. For a larger correctness check, necc compiled all 42 C translation units of the Lua runtime and extensions. The resulting interpreter passed the portable Lua 5.4.6 test suite.'
		<p className="upstream-links">
			<a href="/nelua/assets/toolchain-20261119/toolchain.csv"> 'Compiler and object results (CSV)'
			<a href="/nelua/assets/toolchain-20261119/compiler-stages.csv"> 'Compiler phase timings (CSV)'
		<h2 className="section"> 'Build the distro'
		<p>
			<a href="/nelua/nebuild/"> 'nebuild'
			' runs the build graph that uses necc to compile Nebox and package the Theseus boot image.'
		<div className="actions">
			<a className="button" href="https://github.com/Spaceghost/nebuild"> 'nebuild repository'
			' '
			<a className="button button-ghost" href="/nelua/compiler/"> 'Full Nelua compiler'
