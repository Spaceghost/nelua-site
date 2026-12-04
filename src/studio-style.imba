global css .studio .studio-hero
	d:grid; gap:24px
	grid-template-columns:repeat(auto-fit,minmax(min(100%,320px),1fr))
	align-items:end
	padding-block:clamp(22px,4vw,58px)

global css .studio .studio-hero h1
	m:0

global css .studio .studio-hero p
	max-width:60ch

global css .studio .studio-credit
	bdl:2px solid var(--accent); pl:16px; c:var(--muted)

global css .studio #studio-app
	bg:#f7f9fc; bd:1px solid var(--line); rd:12px; p:clamp(12px,2.3vw,24px)

global css .studio .studio-toolbar,.studio .studio-actions,.studio .studio-panel-top,.studio .studio-example-picker
	d:flex; flex-wrap:wrap; gap:8px; align-items:center

global css .studio .studio-toolbar,.studio .studio-panel-top
	justify-content:space-between

global css .studio .studio-example-picker label,.studio .studio-panel-top label
	fw:700

global css .studio select,.studio button
	font:inherit; rd:5px; p:7px 9px; bd:1px solid #bac7d8

global css .studio button
	cursor:pointer

global css .studio button[disabled]
	opacity:.55; cursor:default

global css .studio button.button
	c:white; bg:#2446aa; border-color:#2446aa

global css .studio .studio-flow
	d:grid; gap:6px; mb:14px
	grid-template-columns:repeat(auto-fit,minmax(min(100%,124px),1fr))

global css .studio .studio-flow span
	p:7px 8px; c:#394860; bg:#e9eef6; rd:5px; fs:13px

global css .studio .studio-flow span[data-state=ready]
	c:#164532; bg:#dbefe3

global css .studio .studio-flow span[data-state=active]
	c:#183b98; bg:#dce7ff

global css .studio .studio-flow span[data-state=error]
	c:#7d2535; bg:#f7dde2

global css .studio .studio-panes
	d:grid; gap:12px
	grid-template-columns:repeat(auto-fit,minmax(min(100%,360px),1fr))

global css .studio .studio-editor,.studio .studio-results
	min-width:0; bd:1px solid #bac7d8; rd:6px; overflow:hidden

global css .studio .studio-panel-top
	p:8px; bg:white; min-height:48px

global css .studio textarea,.studio #studio-result
	d:block; w:100%; h:clamp(290px,46vh,480px); m:0; p:12px
	overflow:auto; bg:#101827; c:#edf2ff; bd:0; rd:0
	font:14px / 1.55 var(--mono); white-space:pre; tab-size:2

global css .studio textarea
	resize:vertical

global css .studio #studio-result
	overflow-wrap:normal

global css .studio #studio-status
	m:12px 0 0

global css .studio .studio-next
	mt:36px
