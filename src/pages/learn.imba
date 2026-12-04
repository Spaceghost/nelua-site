import { docsRoot, documents, advancedGuides } from '../learn-docs.mjs'

export const title = 'Learn Nelua · Nelua.tech'
export const description = 'Install Nelua, write your first program, and search the language, standard libraries, and C bindings.'

export def hub
	<div className="page-content learn">
		<section className="hero">
			<h1> 'Learn Nelua'
			<p className="tagline"> 'Go from your first native program to the language and library reference.'
			<div className="actions">
				<a className="button" href=(docsRoot + 'installing/')> 'Install Nelua'
				<a href=(docsRoot + 'tutorial/')> 'Write your first program'
				<a href="/nelua/studio/"> 'Open Compiler Studio'
			<p className="learn-origin">
				'Nelua was created by '
				<a href="https://github.com/edubart" rel="external"> 'Eduardo Bart'
				'. These guides follow the Spaceghost compiler fork. Visit '
				<a href="https://nelua.io/docs/" rel="external"> 'Nelua.io for the original documentation'
				', or '
				<a href="https://github.com/edubart/nelua-lang" rel="external"> 'explore the upstream project'
				'.'
		<section className="learn-search" aria-labelledby="search-docs" html:hidden="">
			<h2 id="search-docs"> 'Search the docs'
			<form role="search">
				<label for="learn-query"> 'Type a topic, module, or function'
				<div>
					<input type="search" id="learn-query" name="q" placeholder="Try optional, cexport, or C.printf" autocomplete="off">
					<button type="submit" className="button"> 'Search'
			<p id="learn-status" role="status">
			<ol id="learn-results">
		<section aria-labelledby="learn-guides">
			<h2 className="section" id="learn-guides"> 'Documentation'
			<div className="grid learn-grid">
				for guide in documents
					<article className="card">
						<h3><a href=guide.path> guide.title
						<p> guide.description
		<section aria-labelledby="more-guides">
			<h2 className="section" id="more-guides"> 'Work through an example'
			<div className="grid learn-grid">
				for guide in advancedGuides
					<article className="card">
						<h3><a href=guide.path> guide.title
						<p> guide.description
		<p className="meta">
			<a href=(docsRoot + 'LICENSE.txt')> 'Documentation license'
			' · '
			<a href="https://github.com/Spaceghost/nelua/tree/master/docs"> 'Fork documentation source'

export def chapter doc
	<div className="page-content learn">
		<nav className="learn-links" aria-label="Documentation">
			<a href=docsRoot> 'Learn & search'
			for guide in documents
				<a href=guide.path aria-current=(guide.key == doc.key ? 'page' : null)> guide.title
		<header className="learn-heading">
			<h1> doc.title
			<p className="tagline"> doc.description
			<p className="meta">
				<a href=doc.upstream rel="external"> 'Read the upstream docs'
				' · '
				<a href=doc.source> 'View this revision’s source'
		<div className="guide-layout">
			<nav className="guide-toc" aria-label="On this page">
				<strong> 'On this page'
				<ol innerHTML=doc.toc>
			<article className="guide-article" aria-label=doc.title innerHTML=doc.html>
