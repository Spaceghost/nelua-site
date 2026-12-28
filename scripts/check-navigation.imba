# Check the static documents Wrangler will publish, including both URL layouts.
import assert from 'node:assert/strict'
import { readFileSync, readdirSync } from 'node:fs'

const root = 'build/site/'
const pages = new Map
for file in readdirSync(root, {recursive: true})
	continue unless file.endsWith('.html')
	const path = '/' + file.replace(/index\.html$/, '')
	pages.set(path, readFileSync(root + file, 'utf8'))

def links markup
	Array.from(markup.matchAll(/<a [^>]*?href="([^"]+)"/g), do(match) match[1])

const menus = new Map
for [path, html] in Array.from(pages.entries())
	const prefix = path.startsWith('/nelua/') ? '/nelua/' : '/'
	const counterpart = prefix == '/' ? '/nelua' + path : path.slice('/nelua'.length)
	assert.ok(pages.has(counterpart), "Missing alternate layout {counterpart} for {path}")
	const parts = html.split('<header class="site-header">')
	assert.equal(parts.length, 2, "Expected one site header on {path}")
	const header = parts[1].split('</header>')[0]
	const menusOnPage = header.split('<details class="site-menu">')
	assert.equal(menusOnPage.length, 2, "Expected one site menu on {path}")
	const dropdown = menusOnPage[1].split('</details>')[0]
	assert.ok(dropdown.includes('<summary>'), "Missing dropdown control on {path}")
	const destinations = links(dropdown)
	assert.equal(new Set(destinations).size, destinations.length, "Duplicate menu links on {path}")
	assert.ok(destinations.includes(prefix) and destinations.includes(prefix + 'nelibc/'), "Incomplete menu on {path}")
	menus.set(prefix, destinations) unless menus.has(prefix)
	assert.deepEqual(destinations, menus.get(prefix), "Inconsistent site menu on {path}")
	const active = Array.from(dropdown.matchAll(/aria-current="/g))
	assert.equal(active.length, path.endsWith('/404.html') ? 0 : 1, "Incorrect current section on {path}")
	assert.ok(header.includes('class="repo-button"') and header.includes('class="local-nav"'), path)
	const shortcuts = links(header.split('<nav class="local-nav"')[1].split('</nav>')[0])
	assert.ok(shortcuts.length > 0 and new Set(shortcuts).size == shortcuts.length, "Missing or duplicate shortcuts on {path}")
	for href in links(header)
		continue if href.startsWith('https://')
		const target = new URL(href, 'https://nelua.tech' + path)
		const dest = target.pathname
		assert.equal(dest.startsWith('/nelua/'), prefix == '/nelua/', "Wrong domain layout on {path} for {href}")
		assert.ok(pages.has(dest), "Missing destination {href} on {path}")
		if target.hash
			const id = target.hash.slice(1)
			assert.ok(pages.get(dest).includes(' id="' + id + '"'), "Missing section {href} on {path}")

assert.equal(menus.size, 2, 'Expected the main site and the /nelua/ mirror')
console.log("Checked navigation on {pages.size} rendered documents")
