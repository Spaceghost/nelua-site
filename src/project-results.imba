import { readFileSync } from 'node:fs'
import { benchRoot } from './nebox-results.mjs'

# Boot series use different clocks. Keep each interval independent, including
# the direct-shell control with the same gzip image.
def samples file
	readFileSync('src/content/results-20261122/' + file + '.csv', 'utf8').trim().split('\n').slice(1).map(do(line) line.split(','))

def median values
	const times = values.map(do(n) Number(n)).sort(do(a,b) a - b)
	const midpoint = Math.floor(times.length / 2)
	const result = times.length % 2 ? times[midpoint] : (times[midpoint - 1] + times[midpoint]) / 2
	return result.toFixed(2)

export def firmware
	const rows = samples('efi')
	return {
		title: 'Boot stages'
		date: 'QEMU · 22 Nov 2026'
		more: ['#efi-boot-time','Boot timings']
		views: [{
			unit: 's'
			caption: 'From launching QEMU to seeing the boot menu'
			rows: [
				['Launch to menu',median(rows.map(do(r) r[1]))]
				['Choice to handoff',median(rows.map(do(r) r[2]))]
				['Handoff to shell',median(rows.map(do(r) r[3]))]
			]
			note: 'Separate medians from four boots on an i7-11700F. The handoff marker comes just before UEFI starts the kernel.'
		}]
	}

export def supervisor
	const rows = samples('boot')
	const seconds = do(series, init, image)
		median(rows.filter(do(r) r[0] == series and r[2] == init and r[3] == image).map(do(r) r[5]))
	return {
		title: 'Time to a shell'
		date: 'QEMU · 22 Nov 2026'
		more: ['#core-boot-time','Boot timings']
		views: [
			{
				label: 'Compression'
				unit: 's'
				caption: 'From launch to a shell command returning with the gzip image'
				rows: [['gzip',seconds('compression','theseus','gzip')],['Legacy LZ4',seconds('compression','theseus','lz4')]]
				note: 'Five pairs on an i7-11700F. Both images contained the same files and ran Theseus. An earlier machine favored LZ4.'
			}
			{
				label: 'First process'
				unit: 's'
				caption: 'From launch to a shell command returning with Theseus as PID 1'
				rows: [['Theseus',seconds('pid1','theseus','gzip')],['Direct shell',seconds('pid1','shell','gzip')]]
				note: 'A separate control on the same i7-11700F kept gzip fixed and changed which process Linux started first.'
			}
		]
	}

export def shellWorkload name, label, caption, note
	const path = "public{benchRoot}nsh-{name}/summary.json"
	const run = JSON.parse(readFileSync(path, 'utf8'))
	if run.status != 'verified'
		throw new Error("Missing shell verification for {name}")
	const ms = run.medians_ms
	return {
		label, caption, note
		rows: [['nsh',ms.nsh.toFixed(3)],['dash',ms.dash.toFixed(3)],['BusyBox ash',ms.busybox.toFixed(3)],['Bash',ms.bash.toFixed(3)]]
	}

export def catalogGroup catalog, label, source, note
	const rows = catalog.rows.filter(do(row) !source or row.upstream == source)
	return {
		label, note
		covered: rows.filter(do(row) row.status == 'covered').length
		total: rows.length
	}
