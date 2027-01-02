# Inspect the HTML actually staged for both domains. Imba renders the
# interactive figures on the server, including a complete first view.
import assert from 'node:assert/strict'
import { readFileSync, statSync } from 'node:fs'

const projects = ['compiler','nebox','nebox/nsh','neboot','necc','nelinker','nebuild','init']
const chapters = ['compiler/bend2','compiler/comptime','compiler/syntax-extensions','nebox/applet-coverage']
let figures = 0
let views = 0
for prefix in ['','nelua/']
	for name in projects.concat(chapters)
		const file = "build/site/{prefix}{name}/index.html"
		const html = readFileSync(file, 'utf8')
		assert.ok(html.includes('href="/' + prefix + 'assets/projects.css?v='), file)
		assert.ok(html.includes('src="/' + prefix + 'assets/project-tools.js?v='), file)
		const ids = Array.from(html.matchAll(/\sid="([^"]+)"/g), do(m) m[1])
		assert.equal(new Set(ids).size, ids.length, "Duplicate id in {file}")
		assert.equal(html.split('class="project-art"').length, 2, "Missing or duplicate illustration in {file}")
		assert.equal(html.split('<h1').length, 2, "Expected one title in {file}")
		assert.ok(!html.match(/<(script(?! [^>]*src=)|style)\b| style="/), "Inline script or style in {file}")
		for match in Array.from(html.matchAll(/<a [^>]*href="#([^"]+)"/g))
			assert.ok(ids.includes(match[1]), "Missing {match[1]} in {file}")
		# A dynamic string child used to turn Nelua annotations into HTML.
		# Require literal source inside each copyable example.
		for block in html.split('<div class="project-snippet">').slice(1)
			const code = block.split('</pre>')[0].match(/<code[^>]*>([^<]+)<\/code>$/)
			assert.ok(code, "Code is empty or contains markup in {file}")
		if name == 'compiler/bend2'
			const syntax = readFileSync("build/site/{prefix}compiler/syntax-extensions/index.html", 'utf8')
			const intro = syntax.split('id="embed-bend2">')[1].split('</p>')[0]
			assert.ok(intro.includes('href="/' + prefix + 'compiler/bend2/"'), file)
			const interop = html.split('id="interop"')[1].split('</article>')[0]
			for anchor in ['io-and-local-imports','call-nelua-from-bend','bend-in-the-browser']
				assert.ok(ids.includes(anchor), file)
				const source = syntax.split('id="' + anchor + '">')[1].split(/<h[23] /)[0]
				const examples = Array.from(source.matchAll(/<pre><code[^>]*>([\s\S]*?)<\/code><\/pre>/g))
				assert.ok(examples.length > 0, anchor)
				for example in examples
					# Marked escapes apostrophes in code and Imba keeps them literal.
					const text = example[1].trimEnd().replaceAll('&#39;', "'")
					assert.ok(interop.includes('<code>' + text + '</code>'), "Missing {anchor} example in {file}")
			assert.ok(ids.includes('laws') and ids.includes('proof-comparison'), file)
			for part in ['handwritten.nelua','main.nelua','LAWS.nelua','PROOF.nelua']
				assert.ok(html.includes('<span>' + part + '</span>'), "Missing {part} in {file}")
			for key in ['twice','sha','ecdsa']
				const options = Array.from(html.matchAll(/<input [^>]*class="project-radio"[^>]*>/g)).filter(do(m) m[0].includes('name="' + key + '"'))
				assert.equal(options.length, 2, "Missing {key} example in {file}")
				assert.equal(options.filter(do(m) m[0].includes(' checked=')).length, 1, file)
				for option, i in options
					const panel = key + '-panel-' + i
					assert.ok(html.includes('for="' + key + '-' + i + '"'), file)
					assert.ok(option[0].includes('aria-controls="' + panel + '"') and ids.includes(panel), file)
			for match in Array.from(html.matchAll(/<a [^>]*href="(\/[^"]+)"/g))
				const [path, hash] = match[1].split('#')
				if !path.endsWith('/')
					assert.ok(statSync('build/site' + path).isFile(), path)
					continue
				const dest = readFileSync('build/site' + path + 'index.html', 'utf8')
				if hash
					assert.ok(dest.includes(' id="' + hash + '"'), "Missing {match[1]} in {file}")
		continue if chapters.includes(name)
		const inputs = Array.from(html.matchAll(/<input [^>]*class="project-radio"[^>]*>/g), do(m) m[0])
		assert.ok(inputs.length > 0, "Missing results in {file}")
		assert.equal(inputs.filter(do(s) s.includes(' checked=')).length, 1, "Select one result in {file}")
		assert.equal(html.split('class="project-result"').length - 1, inputs.length, file)
		for control, i in inputs
			assert.ok(control.includes('id="work-' + i + '"'), file)
			assert.ok(html.includes('for="work-' + i + '"'), file)
			const target = 'plot-' + i
			assert.ok(control.includes('aria-controls="' + target + '"') and ids.includes(target), file)
			views++
		const panel = html.split('class="project-panel"')[1].split('</section>')[0]
		assert.ok(!panel.match(/NaN|Infinity|undefined/), "Invalid result in {file}")
		figures++

console.log("Checked {views} result views in {figures} project overviews and {chapters.length * 2} guide pages")
