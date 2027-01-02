import { createHash } from 'node:crypto'
import { copyFileSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { header } from './navigation.imba'
import * as workshop from './pages/workshop.imba'
import * as browserLife from './pages/browser-life.imba'
import * as overview from './pages/overview.imba'
import * as performancePage from './pages/performance.imba'
import * as shootouts from './pages/shootouts.imba'
import * as compiler from './pages/compiler.imba'
import * as comptime from './pages/comptime.imba'
import * as bend2 from './pages/bend2.imba'
import * as syntaxGuide from './pages/syntax-guide.imba'
import * as nelibc from './pages/nelibc.imba'
import * as benchLab from './pages/nelibc-performance.imba'
import * as results from './pages/nelibc-report.imba'
import * as nebox from './pages/nebox.imba'
import * as neboxCoverage from './pages/nebox-coverage.imba'
import * as nsh from './pages/nsh.imba'
import * as init from './pages/init.imba'
import * as wayland from './pages/wayland.imba'
import * as neboot from './pages/neboot.imba'
import * as necc from './pages/necc.imba'
import * as nelinker from './pages/nelinker.imba'
import * as nebuild from './pages/nebuild.imba'
import * as community from './pages/community.imba'
import * as notFound from './pages/not-found.imba'
import * as learn from './pages/learn.imba'
import * as studio from './pages/studio.imba'
import { docsRoot, advancedGuides, loadLearningDocs } from './learn-docs.mjs'

const learningDocs = loadLearningDocs()
const projectLinks = overview.core.filter(do(project) project.inMenu !== false)

def content filename
	readFileSync("src/content/{filename}.html", 'utf8').trim()

def combinedPerformance comparison
	<div>
		shootouts.body()
		performancePage.body(comparison)

def asset path
	const hash = createHash('sha256').update(readFileSync('public' + path)).digest('hex').slice(0, 12)
	"{path}?v={hash}"

const monogram = asset('/nelua/assets/icon.svg')

def documentFor page
	const view = page.source
	<html lang="en">
		<head>
			<meta charset="utf-8">
			<meta name="viewport" content="width=device-width, initial-scale=1">
			<meta name="theme-color" content="#ffffff">
			<title> view.title
			if view.description
				<meta name="description" content=view.description>
			if page.path != '/nelua/404.html'
				<link rel="canonical" href=('https://nelua.tech' + page.path.slice('/nelua'.length))>
			unless page.lab
				<link rel="stylesheet" href=asset('/nelua/assets/site.css')>
				<link rel="stylesheet" href=asset('/nelua/assets/imba-theme.css')>
			<link rel="icon" href=monogram type="image/svg+xml">
			if page.stylesheet
				<link rel="stylesheet" href=asset(page.stylesheet)>
			for stylesheet in page.extraStylesheets || []
				<link rel="stylesheet" href=asset(stylesheet)>
			if page.bootLab
				<link rel="stylesheet" href=asset('/nelua/assets/boot-lab.css')>
			<link rel="stylesheet" href=asset('/nelua/assets/navigation.css')>
			<script src=asset('/nelua/assets/site-menu.js') html:defer="">
			if page.module
				<script type="module" src=asset(page.module)>
			for script in page.scripts || []
				<script src=asset(script) html:defer="">
		<body>
			<a className="skip-link" href="#main"> 'Skip to content'
			header(page, projectLinks)
			<div className="wrap">
				<main id="main" html:tabindex="-1">
					page.body
				unless page.lab
					<footer>
						<p className="creator-credit">
							'With love and admiration for '
							<a href="https://github.com/edubart"> 'Eduardo Bart'
							', the creator of Nelua. Thank you for giving us a language that makes writing systems code such a joy.'
						<a className="footer-home" href="/nelua/"> 'Nelua'
						if view.footerLinks
							view.footerLinks()
						else
							<div className="footer-links">
								<a href="https://github.com/Spaceghost/nelua-site"> 'Site source'
								<a href="https://johnneylee.com/"> 'Johnneylee Rollins'

const projectTools = '/nelua/assets/project-tools.js'
const project = { extraStylesheets: ['/nelua/assets/projects.css'], scripts: [projectTools] }
const pages = [
	{ source: studio, path: '/nelua/studio/', body: studio.body(), stylesheet: '/nelua/studio/studio.css', scripts: ['/nelua/studio/studio.js'] }
	{ source: learn, path: docsRoot, body: learn.hub(), stylesheet: '/nelua/assets/learn.css', scripts: ['/nelua/assets/learn-search.js'] }
	...learningDocs.map(do(doc)
		{ source: { title: doc.title + ' · Nelua.tech', description: doc.description }, path: doc.path, active: docsRoot, body: learn.chapter(doc), stylesheet: '/nelua/assets/learn.css' })
	{ source: workshop, path: '/nelua/examples/workshop/', body: workshop.body(), stylesheet: '/nelua/examples/workshop/workshop.css', scripts: ['/nelua/examples/workshop/workshop.js'] }
	{ source: browserLife, path: '/nelua/examples/life/', active: '/nelua/examples/workshop/', body: browserLife.body(), stylesheet: '/nelua/examples/life/lab.css', scripts: ['/nelua/examples/life/board.js'] }
	{ source: overview, path: '/nelua/', body: overview.body(), stylesheet: '/nelua/assets/language.css', scripts: ['/nelua/assets/source-tabs.js'] }
	{ source: performancePage, path: '/nelua/performance/', body: combinedPerformance(results.overview()), stylesheet: '/nelua/assets/shootouts.css', extraStylesheets: ['/nelua/assets/performance.css'], scripts: ['/nelua/assets/shootouts.js'] }
	{ source: shootouts, path: '/nelua/shootouts/', active: '/nelua/performance/', body: shootouts.body(), stylesheet: '/nelua/assets/shootouts.css', scripts: ['/nelua/assets/shootouts.js'] }
	{ source: compiler, ...project, path: '/nelua/compiler/', body: compiler.body() }
	{ source: comptime, ...project, path: '/nelua/compiler/comptime/', active: '/nelua/compiler/', body: comptime.body() }
	{ source: bend2, ...project, path: '/nelua/compiler/bend2/', active: '/nelua/compiler/', body: bend2.body() }
	{ source: syntaxGuide, ...project, path: '/nelua/compiler/syntax-extensions/', active: '/nelua/compiler/', body: syntaxGuide.body(content('syntax-guide'), content('syntax-toc')) }
	{ source: benchLab, path: '/nelua/nelibc/performance/', active: '/nelua/nelibc/', body: benchLab.body(), stylesheet: '/nelua/nelibc/results.css', extraStylesheets: ['/nelua/nelibc/lab.css'], scripts: ['/nelua/nelibc/lab.js'] }
	{ source: nelibc, path: '/nelua/nelibc/', body: nelibc.body({
		definitionsPath: asset('/nelua/assets/nelibc-definitions.json')
		coveragePath: asset('/nelua/assets/nelibc-coverage-profiles.json')
		stack: asset('/nelua/nelibc/stack.svg')
	}), stylesheet: '/nelua/nelibc/results.css', scripts: ['/nelua/assets/explorer.js', '/nelua/nelibc/results.js'] }
	{ source: nebox, ...project, path: '/nelua/nebox/', body: nebox.body(), stylesheet: '/nelua/nebox/guide.css' }
	{ source: nsh, ...project, path: '/nelua/nebox/nsh/', body: nsh.body(), scripts: [projectTools, '/nelua/assets/nsh-session.js'] }
	{ source: neboxCoverage, ...project, path: '/nelua/nebox/applet-coverage/', active: '/nelua/nebox/', body: neboxCoverage.body(readFileSync('public/nelua/nebox/applet-coverage.txt', 'utf8')), stylesheet: '/nelua/nebox/applet-coverage.css', scripts: [projectTools, '/nelua/nebox/applet-coverage.js'] }
	{ source: neboot, ...project, path: '/nelua/neboot/', body: neboot.body(), bootLab: true }
	{ source: init, ...project, path: '/nelua/init/', body: init.body(), bootLab: true, stylesheet: '/nelua/init/vm/demo.css', scripts: [projectTools, '/nelua/init/vm/demo.js'] }
	{ source: wayland, path: '/nelua/init/wayland/', active: '/nelua/init/', lab: true, body: wayland.body(), stylesheet: '/nelua/init/wayland/lab.css', module: '/nelua/init/wayland/app.mjs' }
	{ source: wayland.sources, path: '/nelua/init/wayland/sources/', active: '/nelua/init/', lab: true, body: wayland.licenses(), stylesheet: '/nelua/init/wayland/lab.css' }
	{ source: necc, ...project, path: '/nelua/necc/', body: necc.body() }
	{ source: nelinker, ...project, path: '/nelua/nelinker/', body: nelinker.body() }
	{ source: nebuild, ...project, path: '/nelua/nebuild/', body: nebuild.body() }
	{ source: community, path: '/nelua/community/', body: community.body(), stylesheet: '/nelua/community/styles.css', scripts: ['/nelua/community/app.js', '/nelua/community/account.js'] }
	{ source: notFound, path: '/nelua/404.html', body: notFound.body() }
]

mkdirSync('public' + docsRoot, { recursive: true })
copyFileSync('src/content/learn/LICENSE', 'public' + docsRoot + 'LICENSE.txt')
const searchEntries = learningDocs.flatMap(do(doc) doc.index)
for guide in advancedGuides
	searchEntries.push({ title: guide.title, path: '..' + guide.path.slice('/nelua'.length), text: guide.description })
writeFileSync('public' + docsRoot + 'search-index.json', JSON.stringify(searchEntries) + '\n')

for page in pages
	const output = 'public' + page.path + (page.path.endsWith('/') ? 'index.html' : '')
	if page.path.endsWith('/')
		mkdirSync('public' + page.path, { recursive: true })
	const html = documentFor(page).outerHTML.replace(/^<!DOCTYPE html>/, '<!doctype html>\n')
	writeFileSync(output, html + '\n')

console.log("Rendered {pages.length} Nelua pages")
