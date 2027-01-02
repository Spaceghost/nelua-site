const siteLinks = [
	['/nelua/', 'Overview']
	['/nelua/learn/', 'Learn']
	['/nelua/studio/', 'Compiler Studio', 'Studio']
	['/nelua/examples/workshop/', 'Examples']
	['/nelua/performance/', 'Performance']
	['/nelua/community/', 'Community']
]

const sections = siteLinks.slice(1)
const projects = {
	'/nelua/compiler/': {
		name: 'Compiler'
		repo: 'nelua'
		links: [
			['#features', 'Features']
			['#install', 'Install']
			['/nelua/compiler/comptime/', 'Comptime']
			['/nelua/compiler/bend2/', 'Bend2']
			['/nelua/compiler/syntax-extensions/', 'Syntax']
			['#ftlc', 'FTLC']
		]
	}
	'/nelua/nelibc/': {
		name: 'nelibc'
		links: [
			['#profiles', 'Why Nelibc']
			['#completion', 'Coverage']
			['/nelua/nelibc/performance/', 'Benchmarks']
			['#ftlc', 'FTLC']
			['#platforms', 'Platforms']
		]
	}
	'/nelua/nebox/': {
		name: 'nebox'
		links: [
			['#applet-coverage', 'Coverage']
			['/nelua/nebox/applet-coverage/', 'Applets']
			['#multicall', 'Benchmarks']
			['/nelua/nebox/nsh/', 'Shell']
			['#build', 'Build']
		]
	}
	'/nelua/nebox/nsh/': {
		name: 'nsh'
		repo: 'nebox'
		links: [
			['/nelua/nebox/', 'Nebox']
			['#shell-loops', 'Timings']
			['#session', 'Session']
			['#keys', 'Keys']
			['#install', 'Install']
		]
	}
	'/nelua/neboot/': {
		name: 'neboot'
		links: [
			['#browser-boot', 'Boot']
			['#efi-boot-time', 'Timings']
			['#aarch64', 'ARM64']
			['#run', 'QEMU']
			['#build', 'Build']
		]
	}
	'/nelua/necc/': {
		name: 'necc'
		links: [
			['#compile', 'Compile']
			['#aarch64', 'ARM64']
			['#uefi', 'UEFI']
			['#linker', 'Linker']
			['#benchmarks', 'Timings']
		]
	}
	'/nelua/nelinker/': {
		name: 'nelinker'
		links: [
			['#aarch64', 'ARM64']
			['#archive', 'Archives']
			['#inputs', 'Inputs']
			['#uefi', 'UEFI']
			['#benchmarks', 'Timings']
		]
	}
	'/nelua/nebuild/': {
		name: 'nebuild'
		links: [
			['#recipes', 'Recipes']
			['#rebuilds', 'Rebuilds']
			['#benchmarks', 'Timings']
			['#build', 'Build']
		]
	}
	'/nelua/init/': {
		name: 'Theseus'
		repo: 'theseus-init'
		links: [
			['#browser-demo', 'Demo']
			['#graphics-proof', 'Graphics']
			['#services', 'Services']
			['/nelua/init/wayland/', 'Wayland']
			['/nelua/init/wayland/sources/', 'Sources']
		]
	}
}

# A chapter belongs to its parent in the site menu. Its project shortcuts
# still point to the parent's sections when the chapter has its own URL.
export def header page, core
	const active = page.active || page.path
	const current = page.path == active ? 'page' : 'location'
	const project = projects[active]
	const name = project ? project.name : 'Nelua'
	const repo = project ? (project.repo || name) : 'nelua'
	const home = project ? (active == page.path ? '#main' : active) : '/nelua/'
	const links = project ? project.links : sections
	<header className="site-header">
		<div className="site-brand">
			<a className="wordmark" href=home aria-label="{name} home">
				<span className="mark" aria-hidden="true"><span>
				name
			<details className="site-menu">
				<summary> (project ? 'Nelua' : 'Explore')
				<nav aria-label="Nelua site">
					<div>
						<strong> 'Nelua'
						for item in siteLinks
							<a href=item[0] aria-current=(item[0] == active ? current : null)> item[1]
						<strong> 'Workshop'
						<a href="/nelua/init/" aria-current=(active == '/nelua/init/' ? current : null)> 'Theseus Init'
					<div>
						<strong> 'Projects'
						for item in core
							<a href=item.path aria-current=(item.path == active ? current : null)> item.title
						<a href="https://nelua.io/" rel="external"> 'nelua.io'
		<nav className="local-nav" aria-label=(project ? "{name} sections" : 'Sections')>
			for item in links
				const path = item[0]
				const href = (path.startsWith('#') and page.path != active) ? active + path : path
				<a href=href aria-current=(href == page.path ? 'page' : (href == active ? 'location' : null))> (item[2] || item[1])
		<a className="repo-button" href="https://github.com/Spaceghost/{repo}">
			'GitHub'
			<span aria-hidden="true"> '↗'
