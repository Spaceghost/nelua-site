import { chapter } from '../project-guide.imba'
export const title = "Syntax extensions: the full guide · Nelua · spacegho.st"
export const description = "Load Nelua syntax modules for control flow, lambdas, destructuring, scoped resources, comprehensions, literals, pipes and interpolation. Embed Bend2, call back into Nelua and dispatch to CUDA. A complete guide to file-local grammars, templates, precedence and reusable packs."

export def body guide, toc
	<div className="page-content">
		chapter({
			name: 'compiler'
			back: ['/nelua/compiler/','Nelua compiler']
			title: 'Add syntax'
			accent: 'one file at a time.'
			summary: 'Try a syntax module, combine modules into a project pack or write your own grammar rules. Each extension becomes ordinary Nelua before type checking.'
		})
		<div className="chapter-links">
			<div className="actions">
				<a className="button" html:href="#start-here"> "Try the complete pack"
				" "
				<a className="button button-ghost" html:href="#write-an-inline-extension"> "Write an extension"
				<a className="button button-ghost" href="#embed-bend2"> 'Embed Bend2'
			<p>
				<a href="/nelua/compiler/bend2/"> 'Bend2 libraries and CUDA examples'
				' · '
				<a href="/nelua/compiler/bend2/#laws"> 'Compare Bend and Nelua proofs'
				' · '
				<a href="/nelua/examples/life/"> 'Try Bend JS, Imba, Wasm and WebGPU'
		<div className="guide-layout">
			<nav className="guide-toc" html:aria-label="Guide contents">
				<p className="eyebrow"> "In this guide"
				<ol innerHTML=toc>
			<article className="guide-article" html:id="guide" html:tabindex="-1" innerHTML=guide>

export def footerLinks
	<div className="footer-links">
		<a html:href="/nelua/compiler/"> "Compiler"
		<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/syntax-extensions.md"> "Guide source "
		<a html:href="https://github.com/Spaceghost/nelua/blob/master/examples/syntax_tour.nelua"> "Runnable tour "
