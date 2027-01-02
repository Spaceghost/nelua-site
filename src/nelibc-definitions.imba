# Both the static renderer and the browser use the same allowlist. A cached
# page can request a newer index during a rollout, so verify the revision too.
export def definitionIndex data, expected
	unless /^[0-9a-f]{40}$/.test(expected) and data.revision == expected
		throw new Error('Source index revision mismatch')
	const index = new Map
	for [name, paths] in Object.entries(data.files)
		unless /^[A-Za-z_]\w*$/.test(name) and Array.isArray(paths) and paths.length and paths.length == new Set(paths).size
			throw new Error("Invalid source list for {name}")
		for path in paths
			unless typeof path == 'string' and /^src\/(?:[\w-]+\/)*[\w-]+\.(?:nelua|S)(?:#L[1-9][0-9]*)?$/.test(path)
				throw new Error("Invalid source path for {name}")
		index.set(name, paths)
	return index

export def sourceLabel path
	path.slice(4).replace('#L', ' · line ')
