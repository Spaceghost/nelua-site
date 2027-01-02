import { chapter, snippet } from '../project-guide.imba'
import { firstCall, sha, p256, powers, squares, handwritten, verified, laws, proof } from '../bend2-examples.mjs'

export const title = 'Bend2 and bend2 nelua · Nelua compiler'
export const description = 'Compare Bend and Nelua proofs, import BendHub libraries, and run a parallel sum on CPU or CUDA. Copy working SHA-256 and ECDSA P-256 examples.'

# Each switch controls the complete source file directly below it.
def example key, filename, label, variants
	<div className="project-switch" html:role="group" aria-label=label>
		for variant, i in variants
			<input className="project-radio" type="radio" name=key html:id="{key}-{i}" html:checked=(i == 0 ? '' : null) aria-controls="{key}-panel-{i}">
			<label html:for="{key}-{i}"> variant[0]
			<div id="{key}-panel-{i}" className="project-result">
				snippet(filename, variant[1])

export def body
	<div className="page-content">
		chapter({
			name: 'compiler'
			back: ['/nelua/compiler/', 'Nelua compiler']
			title: 'Bend2'
			accent: 'in Nelua'
			summary: 'Write a function in Nelua or embed Bend directly. Prove a law about it, import a library, or choose when a parallel loop can use the GPU.'
		})
		<div className="chapter-links">
			<p className="meta">
				<a href="#first-call"> 'Compare the syntax'
				<a href="#laws"> 'Prove a law'
				<a href="#sha256"> 'Hash a message'
				<a href="#p256"> 'Verify a signature'
				<a href="#sum-squares"> 'Run a parallel sum'
		<div className="guide-layout">
			<nav className="guide-toc" html:aria-label="Bend2 guide">
				<p className="eyebrow"> 'On this page'
				<ol>
					<li><a href="#first-call"> 'Your first call'
					<li><a href="#types"> 'Types and exports'
					<li><a href="#laws"> 'Laws and proofs'
					<li><a href="#imports"> 'Library imports'
					<li><a href="#sha256"> 'SHA-256'
					<li><a href="#p256"> 'ECDSA P-256'
					<li><a href="#sum-squares"> 'Local modules'
					<li><a href="#dispatch"> 'CPU and CUDA'
					<li><a href="#interop"> 'IO and callbacks'
			<article className="guide-article">
				<h2 className="section" id="first-call"> 'One call, two ways to write it'
				<p>
					'Switch between the two definitions of '
					<code> 'twice'
					'. The caller stays the same. Save either version as '
					<code> 'twice.nelua'
					' in the '
					<a href="/nelua/compiler/#install"> 'compiler checkout'
					'.'
				example('twice', 'twice.nelua', 'Language for twice', firstCall)
				<p>
					'On Linux, use the fork’s C backend with Clang and Bend 2.0.40. The first command checks the Bend version. The second compiles the file and runs it. You should see '
					<code> '42'
					'.'
				snippet('Shell', "bend version\n./nelua --cc clang twice.nelua")
				<p>
					<code> 'bend2 nelua'
					' translates a subset of Nelua into Bend and derives the export signature from the function. '
					<code> 'bend2'
					' takes a handwritten Bend block and an explicit signature. The compiler links the generated C into your executable.'
				<h2 className="section" id="types"> 'Types and exports'
				<p>
					'List the functions your application will call in the parentheses after '
					<code> 'bend2 nelua'
					'. Keep helpers private by leaving them out of that list. Define helpers before the functions that call them.'
				<div className="table-wrap">
					<table>
						<thead>
							<tr>
								<th> 'Block type'
								<th> 'Nelua caller'
								<th> 'Bend value'
						<tbody>
							for row in [['uint32','uint32','U32'],['boolean','boolean','Bool'],['string','UTF-8 string','String'],['bytes','Binary string','List<&2, U32>']]
								<tr>
									<td><code> row[0]
									<td> row[1]
									<td><code textContent=row[2]>
				<p>
					'Give every parameter and result an explicit type. Text and byte buffers are copied. Use '
					<code> 'bytes'
					' for a signature or any input whose exact bytes matter. Handwritten blocks also support '
					<a href="/nelua/compiler/syntax-extensions/#values-across-the-boundary"> 'float32 and uint32 vectors'
					'.'
				<h2 className="section" id="laws"> 'Laws and proofs'
				<p>
					'If both choices are equal, which one you pick should never matter. We can state that rule for every Boolean flag and every 32-bit unsigned value.'
				<p className="lead">
					<code> 'choose(flag, x, x) == x'
				<p>
					'Both programs ask Bend to prove this equality before the program runs. Save either column in the compiler checkout. For the Nelua version, keep all three files together.'
				<div className="grid" id="proof-comparison">
					<div>
						<h3 className="section" id="bend-proof"><code> 'bend2'
						<p>
							'Write the function, law and proof in one Bend block. Match the flag to prove each case.'
						snippet('handwritten.nelua', handwritten)
					<div>
						<h3 className="section" id="nelua-proof"><code> 'bend2 nelua'
						<p>
							'Write the function in Nelua. Keep the law and its proof in separate files beside it.'
						snippet('main.nelua', verified)
						snippet('LAWS.nelua', laws)
						snippet('PROOF.nelua', proof)
				<h3 className="section" id="check-proof"> 'Check the law'
				<p>
					'Run the file containing '
					<code> 'verify'
					'. The first command checks the program without running it. The second runs it and prints '
					<code> '42'
					'.'
				<div className="grid">
					<div>
						snippet('Shell · bend2', "./nelua --cc clang --analyze handwritten.nelua\n./nelua --cc clang handwritten.nelua")
					<div>
						snippet('Shell · bend2 nelua', "./nelua --cc clang --analyze main.nelua\n./nelua --cc clang main.nelua")
				<p>
					'The law in '
					<code> 'LAWS.nelua'
					' returns one equality. Its left side calls a function defined in the block. In '
					<code> 'PROOF.nelua'
					', use the same function name and parameter names as the law, without the types. Each verified block checks the entire pair.'
				<p>
					'For either value of the flag, the chosen input reduces to x. '
					<code> 'refl()'
					' becomes Bend’s '
					<code textContent='{==}'>
					' and asks the checker to confirm that both sides reduce to the same term. A missing proof stops the build.'
				<h3 className="section" id="break-proof"> 'Try breaking the proof'
				<p>
					'Change '
					<code> 'return y'
					' in main.nelua to '
					<code> 'return y + 1_u32'
					' and run the analysis command again. Bend rejects the false branch because the two sides now reduce to x + 1 and x. Restore the original line before continuing.'
				<p>
					'There is a limit to this claim. A function that always returns x also satisfies the law about identical inputs. The separate assertion with 3 and 7 checks a case where the inputs differ.'
				<h3 className="section" id="verdict"> 'Recheck with BendTT'
				<p>
					'By default, '
					<code> 'verify'
					' runs Bend with '
					<code> '--check-only'
					'. For a second check with the BendTT kernel, put Lean 4.34.0 on your path for Bend 2.0.40 and run the command below. If the kernel is unavailable, the command fails.'
				snippet('Shell · optional kernel check', 'NELUA_BEND_VERDICT=1 ./nelua --cc clang --analyze main.nelua')
				<p>
					'The checker sees the translated Bend definitions and the stated laws. Its guarantee excludes translation to Bend, generated C, host effects and device execution.'
				<p>
					'The Nelua form supports equality, reflexivity and Boolean case splits. Use handwritten Bend for induction, rewrites or witnesses. '
					<a href="https://github.com/Spaceghost/nelua/tree/master/examples/bend2/laws"> 'Open both examples on GitHub'
					' or read about '
					<a href="https://bend-lang.com/"> 'Bend’s law and proof workflow'
					'.'
				<h2 className="section" id="imports"> 'Import a Bend library'
				<p>
					'Put '
					<code> "local Alias = require 'path.bend'"
					' before the functions in a '
					<code> 'bend2 nelua'
					' block. It becomes a Bend import. Call the module through its alias. A relative path starts at the directory containing the Nelua file.'
				<p>
					'For a '
					<a href="https://hub.bend-lang.com/packages"> 'BendHub'
					' package, choose a version or a content hash below. Switching changes the complete file you copy. Bend fetches uncached packages during compilation. Review the package and its imports first.'
				<h3 className="section" id="sha256"> 'SHA-256'
				<p>
					'Hash the three bytes of '
					<code> 'abc'
					' with bend-collections. The inner call returns digest bytes. The outer call converts them to lowercase hexadecimal text.'
				example('sha', 'sha.nelua', 'SHA-256 package reference', sha)
				snippet('Shell', './nelua --cc clang sha.nelua')
				<p>
					'The assertion checks the full digest before printing it. '
					<a href="/nelua/compiler/syntax-extensions/#sha-256-from-bendhub"> 'Compare the handwritten Bend version.'
				<h3 className="section" id="p256"> 'ECDSA P-256'
				<p>
					'Verify the '
					<a href="https://www.rfc-editor.org/rfc/rfc6979.html#appendix-A.2.5"> 'RFC 6979 test vector'
					' with element-crypto. The hex literals supply public key coordinates x and y and signature components r and s. Pass the original message. The verifier hashes it internally.'
				example('ecdsa', 'p256.nelua', 'ECDSA package reference', p256)
				snippet('Shell', './nelua --cc clang p256.nelua')
				<p>
					'The program prints '
					<code> 'P-256 checks passed'
					' after accepting '
					<code> 'sample'
					' and rejecting '
					<code> 'Sample'
					'. A content hash pins the direct package. Its own import of '
					<code> 'element-math@0.1.0.1'
					' stays versioned.'
				<h2 className="section" id="sum-squares"> 'Use a local module in a parallel sum'
				<p>
					'Save these two files together. The plus sign on '
					<code> '+x'
					' lets the Bend function use its argument twice.'
				snippet('powers.bend', powers)
				<p>
					'The Nelua loop adds the squares from zero up to, but excluding, the count. The compiler splits this reduction into a balanced tree of Bend tasks.'
				snippet('squares.nelua', squares)
				<p>
					'For four terms the sum is 0 + 1 + 4 + 9 = 14. For 4,096 terms the sum wraps modulo 2³² and the program prints '
					<code> '1423267840'
					'.'
				<h2 className="section" id="dispatch"> 'Choose CPU or CUDA'
				<p>
					<code> 'gpu_at(1, 4096)'
					' makes the call eligible for CUDA when the first argument reaches 4,096. This example crosses the cutoff on its second call. Measure your own workload before choosing a threshold.'
				snippet('Shell · automatic and CPU runs', "./nelua --cc clang -o squares squares.nelua\n./squares\nNELUA_BEND_DEVICE=cpu ./squares")
				<p>
					'For GPU support, build with Clang 19 or newer and CUDA 12 or 13 headers. Set '
					<code> 'CUDA_HOME'
					' if needed. Automatic mode uses the CPU when a compatible device, driver or NVRTC library is unavailable.'
				snippet('Shell · require CUDA', 'NELUA_BEND_DEVICE=gpu ./squares')
				<p>
					'Forcing the GPU bypasses the cutoff and reports an error if CUDA is unavailable. '
					<a href="/nelua/compiler/syntax-extensions/#automatic-cpu-and-gpu-dispatch"> 'See dispatch rules for handwritten Bend.'
				<h2 className="section" id="interop"> 'IO and callbacks'
				<p>
					'Keep the translated functions pure. Use a handwritten '
					<a href="/nelua/compiler/syntax-extensions/#io-and-local-imports"> 'Bend IO block'
					' for effects. To request a value from your application, '
					<a href="/nelua/compiler/syntax-extensions/#call-nelua-from-bend"> 'call back into Nelua through a C adapter'
					'.'
				<p>
					'For a browser example, '
					<a href="/nelua/examples/life/"> 'compare a Bend rule with Wasm and WebGPU'
					' on the same board.'

export def footerLinks
	<div className="footer-links">
		<a href="/nelua/compiler/"> 'Compiler'
		<a href="/nelua/compiler/syntax-extensions/#embed-bend2"> 'Syntax reference'
		<a href="https://github.com/Spaceghost/nelua/tree/master/examples/bend2"> 'Example programs'
