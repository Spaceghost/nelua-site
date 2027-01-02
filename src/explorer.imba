import { definitionIndex, sourceLabel } from './nelibc-definitions.imba'

# Use the page's versioned download link in both URL layouts. A cached older
# page may lack the link ID while the new bundle is already available.
const dataLink = document.getElementById('coverage-data')
const sourceLink = document.getElementById('source-data')
const sourceRepo = 'https://github.com/Spaceghost/nelibc'
const sourceRevision = sourceLink and sourceLink.dataset.revision
const sourceBase = sourceRepo + '/blob/' + sourceRevision + '/'
const sourceTree = sourceRepo + '/tree/' + sourceRevision
const ftlcLink = document.getElementById('ftlc-coverage')
const coverageURL = dataLink ? dataLink.href : '../assets/nelibc-coverage-profiles.json'

const addedNames = dataLink and dataLink.dataset.added
const additions = new Set((addedNames or '').split(' ').filter(Boolean))
const PREVIEW = 8
const PAGE = 30
const STATUS_LABELS = {
	'nelibc': 'Nelibc',
	'runtime-only': 'Runtime only',
	'missing': 'Missing'
}

tag coverage-explorer
	prop rows = []
	prop inventories = []
	prop profiles = []
	prop query = ''
	prop header = ''
	prop status = ''
	prop inventoryId = ''
	prop profileId = ''
	prop members = {}
	prop definitions = new Map
	prop generated = ''
	prop sourceCommit = ''
	prop comparisonHref = ''
	prop limit = PREVIEW
	prop headers = []
	prop largestHeaders = []
	prop loaded = no
	prop failed = no

	# Source links enhance the results. Coverage and filters also work when
	# an older page lacks the download link or a cached index has expired.
	def loadDefinitions
		return unless sourceLink
		try
			const res = await window.fetch(sourceLink.href)
			return unless res.ok
			const index = definitionIndex(await res.json!, sourceLink.dataset.revision)
			definitions = index
			render! if loaded
		catch e
			return

	def mount
		loadDefinitions!
		for link in document.querySelectorAll('[data-inspect]')
			link.addEventListener('click', do(e)
				return if e.ctrlKey or e.metaKey or e.altKey or e.shiftKey
				profileId = e.currentTarget.dataset.inspect
				inventoryId = 'musl-1.2.5'
				clearFilters!
				status = e.currentTarget.dataset.status or ''
				status = 'nelibc' if profileId == 'ftlc'
				return unless loaded
				refreshHeaders!
				render!
			)
		try
			const res = await window.fetch(coverageURL)
			if !res.ok
				throw new Error('coverage data unavailable')
			const data = await res.json!
			rows = data.rows
			inventories = data.inventories
			profiles = data.profiles
			const headerInventory = inventories.find do(item)
				item.id == 'musl-1.2.5'
			# FTLC reports public Nelua definitions in the archive. Its runtime
			# has no comparable ELF name census, so restrict the inventory.
			if ftlcLink and headerInventory
				const names = new Set(ftlcLink.dataset.names.split(' '))
				const indices = headerInventory.indices.filter do(i) names.has(rows[i][0])
				if indices.length == names.size
					profiles.push({id: 'ftlc', label: 'FTLC archive', owned: indices, runtime: []})
			for item in profiles
				const wrappers = item.wrapped or []
				members[item.id] = {owned: new Set(item.owned.concat(wrappers)), wrapped: new Set(wrappers), runtime: new Set(item.runtime)}
			generated = data.generated
			sourceCommit = data.source_commit
			comparisonHref = data.comparison

			const defaultInventory = headerInventory or inventories[0]
			inventoryId = defaultInventory.id if defaultInventory

			const chosen = profiles.find do(item)
				item.id == (profileId or 'standalone')
			const defaultProfile = chosen or profiles[0]
			profileId = defaultProfile.id if defaultProfile
			status = 'nelibc' if profileId == 'ftlc'
			refreshHeaders!
			loaded = yes
			const fallback = document.getElementById('added-functions')
			fallback.hidden = true if fallback and window.location.hash != '#added-functions'
			for link in document.querySelectorAll('[data-inspect]')
				link.href = '#explorer'
		catch e
			failed = yes
		render!

	get selectedInventory
		inventories.find do(item)
			item.id == inventoryId

	get selectedProfile
		profiles.find do(item)
			item.id == profileId

	get hasHeaderFilter
		const item = selectedInventory
		return no unless item
		item.id == 'musl-1.2.5'

	def refreshHeaders
		const found = {}
		const inventory = selectedInventory
		if hasHeaderFilter
			for i in inventory.indices
				for h in (rows[i][1] or '').split(';')
					continue unless h
					found[h] ||= []
					found[h].push(i)
		headers = Object.keys(found).sort!
		const groups = headers.map do(name)
			{name, indices: found[name]}
		largestHeaders = groups.sort(do(a,b) b.indices.length - a.indices.length).slice(0,8)

	def clearFilters
		query = header = status = ''
		resetLimit!

	def browseHeader name
		header = name
		resetLimit!
		render!
		document.getElementById('symbol-results').focus!

	get owned
		members[profileId].owned

	get runtime
		members[profileId].runtime

	get wrapped
		members[profileId].wrapped

	def resetProfileFilters
		status = '' if status == 'wrapped' or status == 'added'
		if profileId == 'ftlc'
			inventoryId = 'musl-1.2.5'
			status = '' if status == 'runtime-only'
			refreshHeaders!
		resetLimit!

	def resetInventoryFilters
		status = '' if status == 'added'
		header = ''
		resetLimit!

	def resetLimit
		limit = PREVIEW

	def category index
		return 'nelibc' if owned.has(index)
		return 'runtime-only' if runtime.has(index)
		'missing'

	get counts
		const result = {'nelibc': 0, 'runtime-only': 0, 'missing': 0, 'wrapped': 0}
		const inventory = selectedInventory
		if inventory
			for i in inventory.indices
				result[category(i)] += 1
				result.wrapped += 1 if wrapped.has(i)
		result

	get filtered
		const q = query.trim!.toLowerCase!
		const inventory = selectedInventory
		return [] unless inventory
		inventory.indices.filter do(i)
			const row = rows[i]
			const rowStatus = category(i)
			if status == 'wrapped'
				return no unless wrapped.has(i)
			elif status == 'added'
				return no unless owned.has(i) and additions.has(row[0])
			elif status and rowStatus != status
				return no
			return no if header and !(row[1] or '').split(';').includes(header)
			return no if q and !row[0].toLowerCase!.includes(q)
			yes

	<self role="region" aria-label="Nelibc coverage explorer" aria-busy=(!loaded and !failed)>
		if failed
			<p className="muted" role="alert">
				"The coverage data could not be loaded. You can still download the "
				<a html:href=coverageURL> "profile coverage data"
				" or view the "
				<a html:href="../assets/nelibc-coverage.json"> "historical coverage snapshot"
				"."
		elif !loaded
			<p className="muted count" role="status" aria-live="polite"> "Loading coverage inventories and profiles…"
		else
			const inventory = selectedInventory
			const profile = selectedProfile
			const totals = counts
			const list = filtered
			const archive = profileId == 'ftlc'
			const revision = archive ? ftlcLink.dataset.revision : sourceCommit
			const measured = archive ? ftlcLink.dataset.date : generated
			<h3> "Look up a function"
			<div className="controls">
				<label className="field search-field">
					<span> "Function name"
					<input type="search" placeholder="e.g. strtol" aria-label="Function name" bind=query @input=resetLimit>
				<label className="field">
					<span> "Runtime profile"
					<select aria-label="Runtime profile" bind=profileId @change=resetProfileFilters>
						for item in profiles
							<option value=item.id> item.label
				<label className="field">
					<span> "Symbol inventory"
					<select aria-label="Symbol inventory" disabled=archive bind=inventoryId @change=resetInventoryFilters>
						for item in inventories
							<option value=item.id> item.label
				<label className="field">
					<span> "Header"
					<select aria-label="Header" bind=header disabled=(!hasHeaderFilter) @change=resetLimit>
						<option value=""> (hasHeaderFilter ? 'Every header' : 'Musl headers only')
						for h in headers
							<option value=h> h
				<label className="field">
					<span> "Coverage"
					<select aria-label="Coverage" bind=status @change=resetLimit>
						<option value=""> "Every status"
						<option value="nelibc"> "Nelibc"
						if additions.size and profileId == 'standalone' and inventoryId == 'musl-1.2.5'
							<option value="added"> "Added since 27 Dec ({additions.size})"
						if wrapped.size
							<option value="wrapped"> "Linker wrappers only"
						unless archive
							<option value="runtime-only"> "Runtime only"
						<option value="missing"> (archive ? 'Outside archive' : 'Missing')
			<p className="inventory-description">
				if archive
					'FTLC uses the musl 1.2.5 reference list. A name outside the Nelibc archive may still be available from FTLC’s runtime.'
				else
					inventory.description
			<dl className="explorer-summary" aria-label="Coverage counts for selected inventory and runtime">
				<div>
					<dt> (totals.wrapped ? "Nelibc (incl. {totals.wrapped} wrappers)" : 'Nelibc')
					<dd> totals['nelibc']
				<div>
					<dt> (archive ? 'Reference names' : 'Runtime only')
					<dd> (archive ? inventory.indices.length : totals['runtime-only'])
				<div>
					<dt> (archive ? 'Outside archive' : 'Missing')
					<dd> totals['missing']
			if hasHeaderFilter and !query and !status and !header
				<div className="by-header">
					<h4> "Nelibc coverage by header"
					<p> "These eight headers declare the most functions. Select a header to see the full list for {profile.label}."
					<div className="header-bars">
						for group in largestHeaders
							const n = group.indices.length
							const covered = group.indices.filter(do(i) owned.has(i)).length
							<button type="button" aria-controls="symbol-results" @click=browseHeader(group.name)>
								<code> group.name
								<svg viewBox="0 0 {n} 10" preserveAspectRatio="none" aria-hidden="true">
									<rect html:class="fill-track" width=n height="10">
									<rect html:class="fill-owned" width=covered height="10">
								<span> "{covered} / {n}"
			<div className="result-summary">
				<p className="count" role="status" aria-live="polite">
					"Showing {Math.min(list.length, limit)} of {list.length} matching symbols."
				if query or status or header
					<button className="chip" type="button" @click=clearFilters> "Clear filters"
			if definitions.size
				<p className="source-help">
					'Open a linked name to read the source at '
					<a html:href=(sourceTree + '/src')>
						<code> sourceRevision.slice(0, 7)
					'. A file list shows variants across builds.'
			<div id="symbol-results" className="table-wrap" role="region" tabindex="0" aria-label="Function search results">
				<table>
					<caption> "Who provides each function?"
					<thead>
						<tr>
							<th scope="col"> "Symbol"
							<th scope="col"> "musl header"
							<th scope="col"> "Coverage"
					<tbody>
						for i in list.slice(0, limit)
							const row = rows[i]
							const rowStatus = category(i)
							const paths = rowStatus == 'nelibc' and definitions.get(row[0])
							<tr>
								<td>
									if paths and paths.length == 1
										const label = sourceLabel(paths[0])
										<a className="symbol-link" html:href=(sourceBase + paths[0]) title=label aria-label="{row[0]} source in {label}">
											<code> row[0]
											<span aria-hidden="true"> '↗'
									elif paths
										<details className="variants">
											<summary>
												<code> row[0]
												<span> "{paths.length} files"
											for path in paths
												<a html:href=(sourceBase + path)> sourceLabel(path)
									else
										<code> row[0]
								<td> (row[1] or '').split(';').join(' ') or '—'
								<td>
									if archive and rowStatus == 'missing'
										<span className="muted"> 'Outside archive'
									else
										<span className=('st-' + rowStatus)> STATUS_LABELS[rowStatus]
									if wrapped.has(i)
										<span className="also-runtime"> "Linker wrapper"
									if owned.has(i) and runtime.has(i)
										<span className="also-runtime"> "Also in runtime"
			if list.length > limit
				<p className="more">
					<button className="chip" type="button" @click=(limit += PAGE)>
						"Show {Math.min(PAGE, list.length - limit)} more"
			<div className="explorer-meta">
				<p className="muted">
					<time html:datetime=measured> measured
					" · coverage revision "
					<code title=revision> revision.slice(0, 8)
					" · "
					<a html:href=(archive ? ftlcLink.href : comparisonHref)> "Comparison data"
const host = document.getElementById('explorer')
imba.mount(<coverage-explorer>, host) if host
