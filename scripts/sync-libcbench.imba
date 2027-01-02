# Import only a completed matrix attached to a public Nelibc release.
import { execFileSync } from 'node:child_process'
import { readFileSync, writeFileSync } from 'node:fs'
import { createHash } from 'node:crypto'

const repo = 'repos/Spaceghost/nelibc'
const root = 'public/nelua/nelibc/performance/'
const index = root + 'runs.json'
const runs = JSON.parse(readFileSync(index, 'utf8'))
const known = new Set(runs.map(do(run) run.id))
const pages = JSON.parse(execFileSync('gh', ['api', repo + '/releases?per_page=100', '--paginate', '--slurp'], {maxBuffer: 33554432}))
let added = 0
for release in pages.flat()
	if release.draft or !release.published_at
		continue
	for asset in release.assets
		const match = /^libcbench-(\d+)-(\d+)\.json$/.exec(asset.name)
		if !match or asset.state != 'uploaded'
			continue
		const id = match[1] + '-' + match[2]
		if known.has(id)
			continue
		if asset.size > 2097152 or !Number.isSafeInteger(asset.id)
			throw new Error('Invalid report asset')
		const body = execFileSync('gh', ['api', repo + '/releases/assets/' + asset.id, '-H', 'Accept: application/octet-stream'], {maxBuffer: 2097152})
		if asset.digest != 'sha256:' + createHash('sha256').update(body).digest('hex')
			throw new Error('Invalid report digest')
		const data = JSON.parse(body)
		if data.schema != 1 or !/^[a-f0-9]{40}$/.test(data.revision)
			throw new Error('Unexpected report format')
		for target in ['x86_64', 'ftlc', 'aarch64', 'armv7']
			const group = data.groups[target]
			if group.meta.target != target or group.meta.nelibc != data.revision or group.meta.emulated != (target == 'armv7')
				throw new Error('Mismatched matrix')
			if !Object.keys(group.entries).length
				throw new Error('Empty report')
			for item in Object.values(group.entries)
				if !item.passed or item.passed + item.skipped + item.failed.length != item.total or !item.times
					throw new Error('Incomplete report')
		writeFileSync(root + id + '.json', body)
		runs.push({ id, tag: release.tag_name, date: release.published_at, uploaded: asset.created_at })
		known.add(id)
		added++
if added
	runs.sort(do(a,b) b.date.localeCompare(a.date) || (b.uploaded || '').localeCompare(a.uploaded || ''))
	writeFileSync(index, JSON.stringify(runs) + '\n')
console.log("Imported {added} libcBench reports")
