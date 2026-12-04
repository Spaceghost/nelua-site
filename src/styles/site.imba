global css @root
	raw-color-scheme: light
	--paper: #fff
	--text: #111b2b
	--muted: #526073
	--line: #dce2ec
	--quiet: #f3f5f9
	--accent: #254bc5
	--accent-light: #eef2ff
	--ok: #216743
	--warn: #80550e
	--bad: #9f352b
	--body: system-ui, -apple-system, "Segoe UI", sans-serif
	--mono: ui-monospace, "Cascadia Mono", Menlo, Consolas, monospace

global css *,*::before,*::after
	raw-box-sizing: border-box

global css html
	raw-background: var(--paper)
	raw-color: var(--text)
	raw-scroll-padding-top: 24px

global css body
	raw-margin: 0
	raw-font: 1rem / 1.65 var(--body)

global css ::selection
	raw-background: #dae3ff
	raw-color: var(--text)

global css a
	raw-color: var(--accent)
	raw-text-underline-offset: .22em

global css a@hover
	raw-text-decoration-thickness: 2px

global css @focus-visible
	raw-outline: 2px solid var(--accent)
	raw-outline-offset: 4px

global css main@focus
	raw-outline: none

global css [hidden]
	raw-display@important: none

global css h1,h2,h3
	raw-margin: 0
	raw-font-weight: 550
	raw-line-height: 1.15
	raw-letter-spacing: -.04em
	raw-text-wrap: balance

global css p
	raw-margin-block: .8em

global css code,pre,kbd
	raw-font-family: var(--mono)
	raw-font-size: .9em

global css code
	raw-background: var(--quiet)
	raw-padding: .1em .28em

global css pre
	raw-background: var(--quiet)
	raw-border: 1px solid var(--line)
	raw-padding: 16px
	raw-overflow-x: auto
	raw-margin: 12px 0
	raw-line-height: 1.65

global css pre code
	raw-background: none
	raw-padding: 0
	raw-font-size: .84rem

global css .wrap
	raw-width: min(100%, 75rem)
	raw-margin-inline: auto
	raw-padding-inline: clamp(20px, 5vw, 64px)

global css .muted,.lead
	raw-color: var(--muted)

global css .small
	raw-font-size: .875rem

global css .top
	raw-min-height: 104px
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 12px 28px
	raw-align-items: center
	raw-justify-content: space-between
	raw-padding-block: 24px

global css .top a
	raw-color: var(--text)
	raw-text-decoration: none

global css .home
	raw-display: inline-flex
	raw-align-items: center
	raw-gap: 10px
	raw-font-weight: 650

global css .top nav
	raw-display: flex
	raw-flex-wrap: wrap
	raw-align-items: center
	raw-gap: 6px clamp(12px, 1.3vw, 18px)
	raw-font-size: .875rem

global css .nav-group
	raw-display: flex
	raw-flex-wrap: wrap
	raw-align-items: center
	raw-gap: inherit

global css .nav-group + .nav-group
	raw-border-inline-start: 1px solid var(--line)
	raw-padding-inline-start: 1rem

global css .top nav a
	raw-color: var(--muted)
	raw-padding-block: 4px
	raw-white-space: nowrap

global css .top nav a@hover,.top nav a[aria-current]
	raw-color: var(--accent)
	raw-text-decoration: underline

global css .hero
	raw-padding: clamp(32px, 6vw, 76px) 0 clamp(28px, 4vw, 48px)
	raw-border-bottom: 1px solid var(--line)
	raw-margin-bottom: 32px

global css .eyebrow
	raw-margin: 0 0 16px
	raw-font: 500 .8125rem / 1.45 var(--mono)
	raw-letter-spacing: .075em
	raw-text-transform: uppercase
	raw-color: var(--muted)

global css .hero h1
	raw-font-size: clamp(2.7rem, 7vw, 5.5rem)
	raw-color: var(--accent)
	raw-line-height: 1.02
	raw-letter-spacing: -.06em

global css .tagline
	raw-max-width: 50ch
	raw-font-size: clamp(1.16rem, 2.4vw, 1.5rem)
	raw-margin: 16px 0 12px
	raw-line-height: 1.5

global css .blurb
	raw-max-width: 72ch
	raw-margin: 0
	raw-color: var(--muted)

global css .stats
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 8px 22px
	raw-margin: 20px 0 0
	raw-font: .8125rem / 1.55 var(--mono)
	raw-color: var(--muted)

global css .stats strong
	raw-color: var(--text)

global css .section
	raw-font-size: clamp(1.6rem, 3.2vw, 2.2rem)
	raw-margin: 40px 0 12px

global css .lead
	raw-max-width: 72ch
	raw-margin: 0 0 22px

global css .grid
	raw-display: grid
	raw-grid-template-columns: repeat(auto-fit, minmax(min(315px, 100%), 1fr))
	raw-gap: 24px 32px

global css .grid-3
	raw-grid-template-columns: repeat(3, minmax(0, 1fr))

global css .card
	raw-border-top: 1px solid var(--line)
	raw-padding-block: 20px
	raw-display: flex
	raw-flex-direction: column
	raw-gap: 10px
	raw-min-width: 0

global css .card h3
	raw-font-size: 1.35rem

global css .card p
	raw-margin: 0

global css .card .meta
	raw-font: .8125rem / 1.55 var(--mono)
	raw-color: var(--muted)
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 6px 12px
	raw-margin-top: auto

global css .card-dim
	raw-border-top-style: dashed

global css .badge
	raw-display: inline-block
	raw-font: 500 .8125rem / 1.2 var(--mono)
	raw-padding: 4px 7px
	raw-background: var(--accent-light)
	raw-color: var(--accent)

global css .overview-hero
	raw-padding: clamp(42px, 7vw, 88px) 0 clamp(48px, 7vw, 84px)

global css .overview-hero h1
	raw-font-size: clamp(3.25rem, 8.6vw, 7rem)
	raw-letter-spacing: -.075em
	raw-line-height: 1.02

global css .overview-hero h1 span
	raw-display: block

global css .overview-hero h1 span@last-child
	raw-color: var(--accent)

global css .hero-details
	raw-margin-top: clamp(22px, 4vw, 36px)
	raw-display: grid
	raw-grid-template-columns: 1.45fr 1fr
	raw-align-items: start
	raw-gap: 24px 60px

global css .hero-details p
	raw-max-width: 45ch
	raw-margin: 0
	raw-font-size: clamp(1.05rem, 2vw, 1.25rem)
	raw-color: var(--muted)

global css .hero-details .actions
	raw-margin: 4px 0 0
	raw-gap: 16px 22px
	raw-align-items: center

global css .text-link
	raw-color: var(--text)
	raw-font-size: .875rem

global css .overview-section
	raw-border-top: 1px solid var(--line)
	raw-padding-block: clamp(32px, 5vw, 62px)

global css .overview-section h2
	raw-font-size: clamp(1.6rem, 3.2vw, 2.25rem)
	raw-margin: 0 0 22px

global css .core-grid
	raw-display: grid
	raw-grid-template-columns: repeat(3, minmax(0, 1fr))
	raw-gap: 18px 38px

global css .core-grid > article
	raw-border-top: 1px solid var(--line)
	raw-padding-top: 19px

global css .core-grid .eyebrow
	raw-color: var(--accent)
	raw-margin-bottom: 9px

global css .core-grid h3
	raw-font-size: 1.5rem

global css .core-grid h3 a
	raw-color: var(--text)
	raw-text-decoration: none

global css .core-grid h3 a@hover
	raw-text-decoration: underline

global css .core-grid article > p@last-child,.build-panel p
	raw-margin-bottom: 0
	raw-color: var(--muted)

global css .core-guides,.upstream-links
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 10px 24px
	raw-margin-top: 24px
	raw-font-size: .875rem

global css .build-panel
	raw-display: grid
	raw-grid-template-columns: 1fr 1.5fr
	raw-gap: 24px 44px
	raw-align-items: start
	raw-background: var(--quiet)
	raw-padding: clamp(20px, 4vw, 36px)

global css .build-panel pre
	raw-min-width: 0
	raw-margin: 0
	raw-background: var(--paper)

global css .build-panel p
	raw-margin: 0 0 12px

global css .outer-rings
	raw-display: grid
	raw-grid-template-columns: repeat(2, minmax(0, 1fr))
	raw-gap: 36px 56px

global css .project-list
	raw-list-style: none
	raw-margin: 0
	raw-padding: 0

global css .project-list li
	raw-border-top: 1px solid var(--line)
	raw-padding-block: 14px

global css .project-list a
	raw-font-weight: 600

global css .project-list p
	raw-color: var(--muted)
	raw-margin: 4px 0 0

global css footer
	raw-margin-top: 40px
	raw-padding-block: 22px 32px
	raw-border-top: 1px solid var(--line)
	raw-font-size: .875rem
	raw-color: var(--muted)
	raw-display: flex
	raw-flex-wrap: wrap
	raw-justify-content: space-between
	raw-gap: 12px 24px

global css .creator-credit
	raw-flex-basis: 100%
	raw-margin: 0
	raw-color: var(--text)
	raw-font-size: 1rem

global css .footer-links
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 8px 24px

global css .footer-home
	raw-color: var(--text)
	raw-font-weight: 600
	raw-text-decoration: none

global css .top@media(max-width:720px)
	raw-min-height: 0
	raw-row-gap: 10px
	raw-padding-block: 18px

global css .top nav@media(max-width:720px)
	raw-width: 100%

global css .nav-group@media(max-width:720px)
	raw-width: 100%

global css .nav-group + .nav-group@media(max-width:720px)
	raw-border-inline-start: 0
	raw-padding-inline-start: 0
	raw-border-top: 1px solid var(--line)
	raw-padding-top: .4rem

global css .hero-details@media(max-width:720px)
	raw-grid-template-columns: 1fr

global css .build-panel@media(max-width:720px)
	raw-grid-template-columns: 1fr

global css .outer-rings@media(max-width:720px)
	raw-grid-template-columns: 1fr

global css .grid-3@media(max-width:720px)
	raw-grid-template-columns: 1fr

global css .core-grid@media(max-width:720px)
	raw-grid-template-columns: 1fr

global css .core-grid > article@media(max-width:720px)
	raw-padding-top: 16px

# tables
global css table
	raw-border-collapse: collapse
	raw-width: 100%
	raw-font-size: 14.5px

global css th,td
	raw-text-align: left
	raw-padding: 8px 10px
	raw-border-bottom: 1px solid var(--line)
	raw-vertical-align: top

global css th
	raw-font: 600 12px / 1.4 var(--mono)
	raw-letter-spacing: 0.06em
	raw-text-transform: uppercase
	raw-color: var(--muted)

global css td.num,th.num
	raw-text-align: right
	raw-font-variant-numeric: tabular-nums

global css .table-wrap
	raw-overflow-x: auto
	raw-border: 1px solid var(--line)
	raw-border-radius: 0
	raw-background: var(--quiet)

# key/value rows
global css .kv
	raw-display: grid
	raw-grid-template-columns: max-content 1fr
	raw-gap: 6px 18px
	raw-margin: 12px 0
	raw-font-size: 15px

global css .kv dt
	raw-font: 600 12px / 1.6 var(--mono)
	raw-letter-spacing: 0.06em
	raw-text-transform: uppercase
	raw-color: var(--muted)

global css .kv dd
	raw-margin: 0

# status colours
global css .st-implemented
	raw-color: var(--ok)

global css .st-host-delegated
	raw-color: var(--warn)

global css .st-not-declared
	raw-color: var(--bad)

# coverage explorer
global css .explorer
	raw-margin-top: 12px

global css .explorer .controls
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 10px
	raw-align-items: center
	raw-margin-bottom: 12px

global css .explorer input,.explorer select
	raw-font: 15px var(--body)
	raw-color: var(--text)
	raw-background: var(--quiet)
	raw-border: 1px solid var(--line)
	raw-border-radius: 3px
	raw-padding: 8px 10px
	raw-min-width: 0

global css .explorer input
	raw-flex: 1 1 220px

global css .explorer .chips
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 6px

global css .explorer .chip
	raw-font: 600 12px / 1 var(--mono)
	raw-padding: 7px 10px
	raw-border-radius: 999px
	raw-border: 1px solid var(--line)
	raw-background: var(--quiet)
	raw-color: var(--muted)
	raw-cursor: pointer

global css .explorer .chip[aria-pressed="true"]
	raw-border-color: var(--accent)
	raw-color: var(--text)

global css .explorer .count
	raw-font: 13px / 1.4 var(--mono)
	raw-color: var(--muted)
	raw-margin: 6px 0 10px

global css .explorer .more
	raw-margin-top: 10px

global css .bars
	raw-display: grid
	raw-grid-template-columns: max-content 1fr max-content
	raw-gap: 6px 12px
	raw-align-items: center
	raw-margin: 14px 0
	raw-font-size: 14px

global css .bars .bar
	raw-height: 10px
	raw-border-radius: 999px
	raw-background: var(--line)
	raw-overflow: hidden

global css .bars .bar i
	raw-display: block
	raw-height: 100%

global css .bars .n
	raw-font: 13px var(--mono)
	raw-color: var(--muted)
	raw-text-align: right

global css .fill-implemented
	raw-background: var(--ok)

global css .fill-host-delegated
	raw-background: var(--warn)

global css .fill-not-declared
	raw-background: var(--bad)

global css .w-impl
	raw-width: 55.3%

global css .w-host
	raw-width: 15.2%

global css .w-nd
	raw-width: 29.6%

# applet grid
global css .applets
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 6px
	raw-margin: 10px 0 0
	raw-padding: 0
	raw-list-style: none

global css .applets li
	raw-font: 14px var(--mono)
	raw-padding: 5px 9px
	raw-border-radius: 3px
	raw-border: 1px solid var(--line)
	raw-background: var(--quiet)

global css .button
	raw-display: inline-block
	raw-padding: 10px 14px
	raw-border-radius: 0
	raw-background: var(--accent)
	raw-color: var(--on-accent)
	raw-font-weight: 600

global css .actions
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 10px
	raw-margin: 16px 0 0

global css .note
	raw-border-left: 3px solid var(--accent)
	raw-padding: 6px 14px
	raw-margin: 14px 0
	raw-color: var(--muted)

global css html@media(prefers-reduced-motion:reduce)
	raw-scroll-behavior: auto

global css coverage-explorer
	raw-display: block

# Long-form compiler guides. Code and tables scroll within the text column.
global css .skip-link
	raw-position: absolute
	raw-left: 16px
	raw-top: -80px
	raw-padding: 10px 14px
	raw-z-index: 2

global css .skip-link@focus
	raw-top: 8px

global css .guide-layout
	raw-display: grid
	raw-grid-template-columns: 215px minmax(0, 1fr)
	raw-gap: 36px
	raw-align-items: start

global css .guide-toc
	raw-position: sticky
	raw-top: 20px
	raw-max-height: calc(100vh - 40px)
	raw-overflow-y: auto
	raw-padding: 8px 14px 12px 0
	raw-border-right: 1px solid var(--line)

global css .guide-toc ol
	raw-padding: 0
	raw-margin: 14px 0 0
	raw-list-style: none
	raw-display: grid
	raw-gap: 8px
	raw-font-size: 13px

global css .guide-toc a
	raw-display: block
	raw-color: var(--muted)

global css .guide-toc a@hover,.guide-toc a@focus-visible
	raw-color: var(--accent)

global css .guide-article
	raw-min-width: 0
	raw-overflow-wrap: anywhere

global css .guide-article p,.guide-article li
	raw-max-width: 76ch

global css .guide-article .section
	raw-scroll-margin-top: 24px

global css .guide-article > .section@first-of-type
	raw-margin-top: 24px

global css .guide-article .table-wrap
	raw-margin: 18px 0

global css .guide-article table
	raw-min-width: 580px

global css .guide-article pre
	raw-overflow-wrap: normal

global css .guide-layout@media(max-width:760px)
	raw-grid-template-columns: minmax(0, 1fr)
	raw-gap: 20px

global css .guide-toc@media(max-width:760px)
	raw-position: static
	raw-max-height: none
	raw-padding: 0 0 18px
	raw-border-right: 0
	raw-border-bottom: 1px solid var(--line)

global css .guide-toc ol@media(max-width:760px)
	raw-grid-template-columns: repeat(2, minmax(0, 1fr))
	raw-gap: 6px 16px

# Recorded libc comparison: readable tables and keyboard-native disclosures.
global css caption
	raw-text-align: left
	raw-padding: 12px 10px
	raw-color: var(--text)
	raw-font-weight: 600

global css .table-wrap table
	raw-min-width: 600px

global css .table-wrap small
	raw-display: block

global css details
	raw-margin: 16px 0
	raw-padding: 12px 14px
	raw-border: 1px solid var(--line)
	raw-border-radius: 0
	raw-background: var(--quiet)

global css summary
	raw-cursor: pointer
	raw-color: var(--text)
	raw-font-weight: 600

global css summary@focus-visible
	raw-outline: 2px solid var(--accent)
	raw-outline-offset: 4px

global css details[open] > summary
	raw-margin-bottom: 12px

global css details .table-wrap
	raw-margin-bottom: 16px

global css details code
	raw-overflow-wrap: anywhere

global css main > ol
	raw-padding-left: 24px

global css main > ol li
	raw-margin-block: 10px

global css .kv@media(max-width:640px)
	raw-grid-template-columns: 1fr
	raw-gap: 4px

global css .kv dt@media(max-width:640px)
	raw-margin-top: 12px

global css .kv dd@media(max-width:640px)
	raw-min-width: 0
	raw-overflow-wrap: anywhere

global css .button,.account-button
	raw-display: inline-flex
	raw-align-items: center
	raw-padding: 11px 16px
	raw-border: 1px solid var(--text)
	raw-border-radius: 2px
	raw-background: var(--text)
	raw-color: white
	raw-font: 600 .875rem / 1.5 var(--body)
	raw-text-decoration: none
	raw-cursor: pointer

global css .button@hover,.account-button@hover
	raw-background: var(--accent)
	raw-border-color: var(--accent)

global css .button-ghost
	raw-background: white
	raw-border-color: var(--line)
	raw-color: var(--text)

global css .button-ghost@hover
	raw-background: var(--accent-light)
	raw-color: var(--accent)

global css .skip-link
	raw-background: var(--text)
	raw-color: white
