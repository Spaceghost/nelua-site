import { chapter, snippet } from '../project-guide.imba'
import { agentInstructions, firstCall, sha, p256, powers, squares, handwritten, verified, laws, proof } from '../bend2-examples.mjs'
import { collections, vectorMain, vectorLaws, vectorProof } from '../bend2-examples.mjs'
import { flags, rewriteFiles, inductionFiles, witnessFiles } from '../bend2-examples.mjs'
import { reportIO, callbackHost, callbackEffect, browserRule, loadRules, wasmRules, gpuRules } from '../bend2-examples.mjs'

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

def proofPair key, files
	<div>
		<div className="grid" id="{key}-comparison">
			<div>
				<h3><code> 'bend2'
				snippet('handwritten.nelua', files.bend)
			<div>
				<h3><code> 'bend2 nelua'
				snippet('main.nelua', files.main)
				snippet('LAWS.nelua', files.laws)
				snippet('PROOF.nelua', files.proof)
		snippet('Shell · compiler checkout', "./nelua --cc clang examples/bend2/{key}/handwritten.nelua\n./nelua --cc clang examples/bend2/{key}/main.nelua")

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
					<li><a href="#agents"> 'Agent instructions'
					<li><a href="#first-call"> 'Your first call'
					<li><a href="#types"> 'Types and exports'
					<li><a href="#operators"> 'Flags and comparisons'
					<li><a href="#collections"> 'Parallel loops'
					<li><a href="#laws"> 'Laws and proofs'
					<li><a href="#rewrite"> 'Reuse an equality'
					<li><a href="#induction"> 'Prove by induction'
					<li><a href="#witness"> 'Give a witness'
					<li><a href="#vector-laws"> 'Vector laws'
					<li><a href="#shared-laws"> 'Shared proofs'
					<li><a href="#imports"> 'Library imports'
					<li><a href="#sha256"> 'SHA-256'
					<li><a href="#p256"> 'ECDSA P-256'
					<li><a href="#sum-squares"> 'Local modules'
					<li><a href="#dispatch"> 'CPU and CUDA'
					<li><a href="#interop"> 'IO and callbacks'
					<li><a href="#bend-in-the-browser"> 'Bend in the browser'
			<article className="guide-article">
				<h2 className="section" id="agents"> 'Add instructions to AGENTS.md'
				<p>
					'Copy this section into your project’s '
					<code> 'AGENTS.md'
					'. Replace '
					<code> 'main.nelua'
					' with the path to your '
					<a href="#laws"> 'verified block'
					'. In a compiler checkout, use '
					<code> './nelua'
					' for the local compiler.'
				snippet('AGENTS.md', agentInstructions, 'agent-instructions')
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
							for row in [['uint32','uint32','U32'],['float32','float32','F32'],['vector(uint32)','vector(uint32)','List<&2, U32>'],['boolean','boolean','Bool'],['string','UTF-8 string','String'],['bytes','Binary string','List<&2, U32>']]
								<tr>
									<td><code> row[0]
									<td> row[1]
									<td><code textContent=row[2]>
				<p>
					'Give every parameter and result an explicit type. Text and byte buffers are copied. Use '
					<code> 'bytes'
					' for a signature or any input whose exact bytes matter. The '
					<a href="/nelua/compiler/syntax-extensions/#values-across-the-boundary"> 'handwritten export signature'
					' uses '
					<code> 'u32s'
					' for a vector.'
				<p>
					'An exported function returns one value. Private helpers can return several values together. For example, '
					<code> 'local lo, hi = ordered(x, y)'
					' binds both results. Two independent calls in a simultaneous assignment can run in parallel.'
				<p>
					'Use inferred locals, reassignment, early returns and '
					<code> 'switch'
					' inside a pure function. The '
					<a href="/nelua/compiler/syntax-extensions/#write-nelua-and-run-it-through-bend2"> 'syntax reference'
					' covers UTF-8 text, fixed arrays, private records, enums and bounded loops.'
				<h2 className="section" id="operators"> 'Test a flag and combine conditions'
				<p>
					'The low bit tells us whether a job is active. The job is ready only when it is active, unpaused and within the allowed counts. Return a comparison directly or combine Boolean expressions with '
					<code> 'not'
					', '
					<code> 'and'
					' and '
					<code> 'or'
					'.'
				<p>
					'On unsigned 32-bit words, '
					<code> '&'
					' masks bits, '
					<code> '|'
					' sets them and '
					<code> '~'
					' flips all bits with one operand or computes XOR with two. A left or right shift by 32 or more returns zero.'
				<div id="flags-example">
					snippet('flags.nelua', flags)
				snippet('Shell · compiler checkout', './nelua --cc clang examples/bend2/flags.nelua')
				<h2 className="section" id="collections"> 'Count, filter and find a maximum'
				<p>
					'The three loops below read a vector in order. Each element contributes independently, so Bend can split the work. The filter keeps the original order, even when the two halves finish at different times.'
				<p>
					'Only '
					<code> 'count_above'
					' requests automatic CUDA dispatch in this example. The checks compare the results with ordinary Nelua for empty inputs and sizes on both sides of the cutoff.'
				<div id="collections-example">
					snippet('collections.nelua', collections)
				snippet('Shell · compiler checkout', './nelua --cc clang examples/bend2/collections.nelua')
				<p>
					'If each iteration needs the running result to compute its next contribution, the compiler keeps the loop sequential. Floating-point sums also keep their evaluation order. Read '
					<a href="/nelua/compiler/syntax-extensions/#which-loops-run-in-parallel"> 'which loops run in parallel'
					' before choosing a cutoff.'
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
					<a href="https://github.com/Spaceghost/nelua/tree/master/examples/bend2/laws"> 'Open both examples on GitHub'
					' or read about '
					<a href="https://bend-lang.com/"> 'Bend’s law and proof workflow'
					'.'
				<h2 className="section" id="rewrite"> 'Reuse an equality inside a larger expression'
				<p>
					'We already proved that choosing between two copies of x gives x. Can we use that fact after adding one? Declare '
					<code> 'same_choice'
					' first in '
					<code> 'LAWS.nelua'
					'. A later proof can return that lemma directly or use '
					<code> 'rewrite'
					' inside a larger equality.'
				<p>
					'The single '
					<code> '_'
					' marks the term to replace. Bend checks that the earlier equality fits there. After the rewrite, both sides reduce to the same expression, even when the addition wraps.'
				<p>
					'Each example below lives in its own directory. Run either version from the compiler checkout or copy one column into a fresh directory. Keep each pair of companion files beside its own main file.'
				proofPair('rewrite', rewriteFiles)
				<h2 className="section" id="induction"> 'Prove a recursive function by induction'
				<p>
					<code> 'count'
					' strips off one successor per call and puts it back on the way out. The law says the result equals the input for every natural number. Zero is immediate. For the successor case, reuse the proof for the smaller number inside '
					<code> 'succ(_)'
					'.'
				<p>
					'Use a first parameter of type '
					<code> 'nat'
					' and make the zero test the entire function body, with one return per branch. Only the successor branch may call itself on '
					<code> 'n - 1_nat'
					'. The same restriction applies to the induction hypothesis.'
				<p>
					'Keep naturals inside helpers and proofs. The exported wrapper converts a small '
					<code> 'uint32'
					' to a unary natural and back. Large inputs are expensive. Conversion back wraps at 32 bits. The law covers the recursive helper. The assertions exercise the wrapper.'
				proofPair('induction', inductionFiles)
				<h2 className="section" id="witness"> 'Give a value and prove it works'
				<p>
					'For every flag and x, there exists a value y equal to the result of choosing between x and x. The anonymous function inside '
					<code> 'exists'
					' introduces one typed name, visible only inside the equality. The proof supplies x and the earlier proof that x works.'
				<p>
					'Change the first argument of '
					<code> 'witness'
					' to '
					<code> 'x + 1_u32'
					'. Bend rejects the proof because the evidence still establishes equality with x.'
				proofPair('witness', witnessFiles)
				<h2 className="section" id="vector-laws"> 'Prove that copying preserves every element'
				<p>
					'The first law covers every vector of unsigned words. An empty vector copies to itself. For a nonempty vector, the proof reuses the result for '
					<code> 'tail(xs)'
					' and puts the first element back with '
					<code> 'cons'
					'. This establishes equality of the entire sequence, including its order.'
				<div className="grid" id="vector-laws-example">
					<div>
						snippet('main.nelua', vectorMain)
					<div>
						snippet('LAWS.nelua', vectorLaws)
						snippet('PROOF.nelua', vectorProof)
				<p>
					'The second law uses '
					<code> 'implies'
					' to assume the inputs are equal. The proof calls '
					<code> 'premise()'
					' when it needs that equality. The last law nests two existential claims and supplies a witness for each one.'
				snippet('Shell · compiler checkout', './nelua --cc clang examples/bend2/vector-laws/main.nelua')
				<h2 className="section" id="shared-laws"> 'Reuse a proof in another block'
				<p>
					'Put shared declarations in a child directory. Include its laws and proofs in the same order in the two companion files. The compiler reads local function declarations one level deep and checks them against the current implementation.'
				<div className="grid">
					<div>
						snippet('LAWS.nelua · first line', "require './choice/LAWS.nelua'")
					<div>
						snippet('PROOF.nelua · first line', "require './choice/PROOF.nelua'")
				snippet('Shell · compiler checkout', './nelua --cc clang examples/bend2/shared-laws/main.nelua')
				<p>
					<a href="https://github.com/Spaceghost/nelua/tree/master/examples/bend2/shared-laws"> 'Open the shared proof example'
					'. When Bend identifies a failed proof, the diagnostic points to the original law and proof declarations. Use handwritten Bend for other recursive types and proof steps outside these forms.'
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
				<h3 className="section" id="io-and-local-imports"> 'Run an IO action from Nelua'
				<p>
					'Save this as '
					<code> 'report.nelua'
					' in the compiler checkout. The '
					<code> 'io void'
					' signature runs a Bend '
					<code> 'IO(Unit)'
					' action. Nelua waits for it to finish before continuing.'
				snippet('report.nelua', reportIO)
				snippet('Shell', './nelua --cc clang report.nelua')
				<p>
					'You should see '
					<code> 'Hello from Bend2'
					'. The event loop waits for spawned actions. IO calls into a single block run one at a time. Pass arguments explicitly because '
					<code> 'IO.args'
					' does not inherit the host command line. '
					<code> 'IO.exit'
					' and '
					<code> 'IO.die'
					' exit the host process.'
				<h3 className="section" id="call-nelua-from-bend"> 'Call Nelua back from Bend'
				<p>
					'Here the application owns the answer. Nelua calls '
					<code> 'ask_host()'
					', Bend requests an IO effect, and a C handler calls the exported Nelua function '
					<code> 'host_answer()'
					'. The result travels back to the caller.'
				<p>
					'Save both files together in the compiler checkout. The compiler resolves '
					<code> './effect.c'
					' relative to the file containing the Bend block.'
				snippet('callback.nelua', callbackHost)
				<p>
					'The C constructor registers the handler with Bend. The generated runtime supplies the effect ID and the types used by the handler.'
				snippet('effect.c', callbackEffect)
				snippet('Shell', './nelua --cc clang callback.nelua')
				<p>
					'The assertion checks that the call returned 42. A successful run is silent. The cast to '
					<code> 'Term'
					' works for this unsigned scalar. Strings and lists need Bend’s runtime encoding.'
				<p>
					<strong> 'Avoid reentry. '
					'The block holds a lock while the callback runs. Calling another export from the same block inside the handler can deadlock.'
				<p>
					'The '
					<a href="https://github.com/Spaceghost/nelua/blob/master/examples/bend2/interop.nelua"> 'combined interop example'
					' also covers local modules, buffers, vectors and IO results.'
				snippet('Shell · compiler checkout', './nelua --cc clang examples/bend2/interop.nelua')
				<h3 className="section" id="bend-in-the-browser"> 'Bend in the browser'
				<p>
					'For a browser example, '
					<a href="/nelua/examples/life/"> 'compare a Bend rule with Wasm and WebGPU'
					' on the same board.'
				<p>
					'Select an empty cell with six live neighbors. Switch from Conway to HighLife. The answer changes from 0 to 1 because HighLife adds a birth at six neighbors.'
				<p>
					<a href="/nelua/examples/life/demo.tar.gz"> 'Download the compiled demo'
					' or '
					<a href="/nelua/examples/life/starter.tar.gz"> 'get the source and build instructions'
					'. Extract the demo and run this command in the directory containing '
					<code> 'browser-life'
					'.'
				snippet('Shell · compiled demo', 'python3 -m http.server 8000 --bind 127.0.0.1 --directory browser-life')
				<p>
					'Open '
					<code> 'http://127.0.0.1:8000/'
					'. The compiled demo runs without a local Bend installation.'
				<h4 className="section" id="write-the-rules-once-in-nelua"> 'Write a rule in Nelua'
				<p>
					'The lab’s '
					<a href="https://github.com/Spaceghost/nelua-site/tree/main/examples/browser-life"> 'local bendjs extension'
					' reuses the Bend2 lowering pass. This excerpt shows two functions from the rule set. For a native build, use '
					<code> "#syntax 'syntax.bend2'"
					' and '
					<code> 'bend2 nelua (survives, highlife) do'
					'.'
				snippet('Nelua · browser rule', browserRule)
				<p>
					<a href="/nelua/examples/life/native.nelua"> 'Download native.nelua'
					' and run it from the compiler checkout to check all four rules.'
				snippet('Shell', './nelua --cc clang native.nelua')
				<h4 className="section" id="call-the-generated-javascript-from-imba"> 'Call Bend from Imba'
				<p>
					'The next three snippets belong in the '
					<a href="https://github.com/Spaceghost/nelua-site/blob/main/examples/browser-life/board.imba"> 'Imba loader'
					'. They use the full demo’s generated module, which exports '
					<code> 'decide'
					' and '
					<code> 'seed_row'
					'. The unsigned shifts preserve the bit patterns of the incoming 32-bit values.'
				snippet('Imba · load rule.mjs', loadRules)
				<h4 className="section" id="pass-the-same-function-into-nelua-wasm"> 'Pass the rule to Nelua Wasm'
				<p>
					'Wasm imports the same function as '
					<code> 'env.decide'
					'. Nelua counts each cell’s neighbors, calls the rule and returns a packed row. For the three live cells in this example, only the center bit survives.'
				snippet('Imba · instantiate life.wasm', wasmRules)
				<h4 className="section" id="run-a-batch-on-webgpu"> 'Send the decisions to WebGPU'
				<p>
					'Imba evaluates two cell states and nine neighbor counts to make an 18-entry lookup table. The '
					<a href="/nelua/examples/life/life.wgsl"> 'shader'
					' reads the selected decision at '
					<code> '9 * alive + neighbors'
					'.'
				snippet('Imba · HighLife decisions', gpuRules)
				<p>
					'Two buffers alternate between generations. The lab compares every GPU generation with Wasm before drawing it. Both paths share the same rule. The '
					<a href="/nelua/compiler/syntax-extensions/#bend-in-the-browser"> 'birth and survival table'
					' gives independent expectations for all four rules.'
				<p>
					'WebGPU needs a compatible browser on HTTPS or localhost. You can still inspect rules and play the Wasm simulation without it.'

export def footerLinks
	<div className="footer-links">
		<a href="/nelua/compiler/"> 'Compiler'
		<a href="/nelua/compiler/syntax-extensions/#embed-bend2"> 'Syntax reference'
		<a href="https://github.com/Spaceghost/nelua/tree/master/examples/bend2"> 'Example programs'
