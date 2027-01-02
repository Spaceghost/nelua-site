# Run from the site root with a Nelibc checkout that contains both revisions.
# node_modules/.bin/imba scripts/nelibc-inventory.imba ../nelibc <revision>
import { execFileSync } from 'node:child_process'
import { writeFileSync } from 'node:fs'
import assert from 'node:assert/strict'

const checkout = process.argv[2]
const ref = process.argv[3]
assert.ok(checkout and ref, 'Expected a Nelibc checkout and commit ID')
assert.match(ref, /^[0-9a-f]{7,40}$/)

def git args
	execFileSync('git', ['-C', checkout].concat(args), {encoding: 'utf8'}).trim()

def inventory id
	const revision = git(['rev-parse', '--verify', id + '^{commit}'])
	const date = new Date(git(['show', '-s', '--format=%cI', revision])).toISOString().slice(0,10)
	const files = {}
	for area in ['src', 'examples', 'benchmarks', 'tools', 'include']
		files[area] = {nelua: 0, c: 0, S: 0, h: 0}
	for path in git(['ls-tree', '-r', '--name-only', '-z', revision]).split('\x00')
		const suffix = path.match(/\.(nelua|c|S|h)$/)
		continue unless suffix
		const area = path.split('/')[0]
		assert.ok(Object.hasOwn(files, area), "Add a row for {path}")
		files[area][suffix[1]] += 1
	{revision, date, files}

const before = inventory('4cea1be5f9d1d01b82de9bf2b534563d31cf0252')
const current = inventory(ref)
writeFileSync('public/nelua/assets/nelibc-inventory.json', JSON.stringify({before,current}, null, 2) + '\n')
