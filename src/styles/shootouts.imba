global css .shootout-atlas
	raw-padding-bottom: 6rem

global css .atlas-hero
	raw-padding: .9rem 0 1.2rem
	raw-border-bottom: 2px solid var(--text)

global css .atlas-hero h1
	raw-font-size: clamp(2.35rem, 4vw, 3.6rem)
	raw-letter-spacing: -.065em
	raw-max-width: none

global css .atlas-hero .eyebrow
	raw-color: var(--accent)

global css .atlas-lead
	raw-max-width: 66ch
	raw-font-size: clamp(1rem, 1.8vw, 1.18rem)
	raw-color: var(--muted)

global css .atlas-hero-meta
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: .8rem 2.2rem
	raw-margin-top: .7rem

global css .atlas-hero-meta span
	raw-display: inline-flex
	raw-align-items: baseline
	raw-gap: .45rem

global css .atlas-hero-meta strong
	raw-font-size: 1.7rem
	raw-font-variant-numeric: tabular-nums

global css .atlas-hero-meta small
	raw-font-size: .88rem
	raw-color: var(--muted)

global css .atlas-map
	raw-padding: 1.25rem 0 2.2rem
	raw-border-bottom: 2px solid var(--text)

global css .atlas-map-head
	raw-display: flex
	raw-justify-content: space-between
	raw-align-items: end
	raw-gap: 2rem

global css .atlas-map-head h2
	raw-font-size: clamp(1.75rem, 3vw, 2.55rem)
	raw-letter-spacing: -.045em

global css .atlas-map-head p
	raw-max-width: 68ch
	raw-color: var(--muted)
	raw-margin-bottom: 0

global css .atlas-map-head .eyebrow
	raw-color: var(--accent)

global css .atlas-map-tally
	raw-display: flex
	raw-gap: .4rem 1rem
	raw-flex-wrap: wrap
	raw-flex: none
	raw-font-family: var(--mono)
	raw-font-size: .78rem
	raw-font-weight: 700

global css .atlas-map-tally .slow
	raw-color: #a64835

global css .atlas-map-tally .equal
	raw-color: #526178

global css .atlas-map-tally .fast
	raw-color: #137d54

global css .atlas-map-controls
	raw-display: flex
	raw-gap: .3rem
	raw-margin: .9rem 0 .65rem

global css .atlas-map-controls button
	raw-border: 1px solid var(--line)
	raw-border-radius: 0
	raw-background: transparent
	raw-color: var(--muted)
	raw-padding: .35rem .8rem
	raw-font: inherit
	raw-font-size: .8rem
	raw-cursor: pointer

global css .atlas-map-controls button[aria-pressed="true"]
	raw-background: var(--text)
	raw-border-color: var(--text)
	raw-color: white

global css .atlas-map-axis
	raw-display: flex
	raw-justify-content: space-between
	raw-gap: 1rem
	raw-margin: 0 0 .35rem
	raw-color: var(--muted)
	raw-font-family: var(--mono)
	raw-font-size: .7rem
	raw-text-transform: uppercase
	raw-letter-spacing: .06em

global css .atlas-map-rows
	raw-border-top: 1px solid var(--line)

global css .atlas-map-row
	raw-display: grid
	raw-grid-template-columns: 7rem minmax(10rem,1.25fr) minmax(12rem,1.5fr) 8.2rem 9.4rem
	raw-align-items: center
	raw-gap: 1rem
	raw-padding: .75rem .25rem
	raw-border-bottom: 1px solid var(--line)
	raw-color: var(--text)
	raw-text-decoration: none

global css .atlas-map-row@hover
	raw-background: var(--quiet)

global css .atlas-map-row[hidden]
	raw-display: none

global css .atlas-map-project
	raw-font-size: 1rem
	raw-font-weight: 800
	raw-text-transform: lowercase

global css .atlas-map-task
	raw-font-size: .8rem
	raw-line-height: 1.3
	raw-color: var(--muted)

global css .atlas-map-plot
	raw-display: grid
	raw-grid-template-columns: minmax(0,1fr) 2px minmax(0,1fr)
	raw-align-items: center
	raw-gap: .2rem
	raw-min-width: 0

global css .atlas-map-zero
	raw-width: 2px
	raw-height: 1.4rem
	raw-background: var(--text)

global css .atlas-map-plot progress
	raw-display: block
	raw-width: 100%
	raw-height: .85rem
	raw-appearance: none
	raw-border: 0
	raw-background: #edf0f3

global css .atlas-map-plot progress.slow
	raw-transform: scaleX(-1)

global css .atlas-map-plot progress::-webkit-progress-bar
	raw-background: #edf0f3

global css .atlas-map-plot progress.slow::-webkit-progress-value
	raw-background: #d25b43

global css .atlas-map-plot progress.fast::-webkit-progress-value
	raw-background: #168c5e

global css .atlas-map-plot progress.slow::-moz-progress-bar
	raw-background: #d25b43

global css .atlas-map-plot progress.fast::-moz-progress-bar
	raw-background: #168c5e

global css .atlas-map-row.equal .atlas-map-zero
	raw-width: .7rem
	raw-height: .7rem
	raw-border-radius: 50%
	raw-transform: translateX(-.3rem)
	raw-background: #526178

global css .atlas-map-factor
	raw-font-family: var(--mono)
	raw-font-size: .83rem
	raw-font-weight: 750
	raw-white-space: nowrap

global css .atlas-map-row.slow .atlas-map-factor
	raw-color: #a64835

global css .atlas-map-row.fast .atlas-map-factor
	raw-color: #137d54

global css .atlas-map-row.equal .atlas-map-factor
	raw-color: #526178

global css .atlas-map-times
	raw-font-family: var(--mono)
	raw-font-size: .72rem
	raw-color: var(--muted)
	raw-white-space: nowrap
	raw-text-align: right

global css .atlas-map-key
	raw-max-width: 90ch
	raw-margin: .9rem 0 0
	raw-font-size: .82rem
	raw-color: var(--muted)

global css .atlas-layout
	raw-display: grid
	raw-grid-template-columns: 12rem minmax(0,1fr)
	raw-gap: clamp(2rem, 5vw, 5rem)
	raw-padding-top: 2.5rem

global css .atlas-index
	raw-align-self: start
	raw-position: sticky
	raw-top: calc(var(--nav-height) + 1.2rem)
	raw-max-height: calc(100vh - var(--nav-height) - 2.4rem)
	raw-overflow-y: auto
	raw-border-left: 1px solid var(--line)
	raw-padding-left: 1rem

global css .atlas-index-title
	raw-margin: 0 0 1rem
	raw-font-size: .75rem
	raw-font-weight: 750
	raw-text-transform: uppercase
	raw-letter-spacing: .1em

global css .atlas-index-group
	raw-margin: .8rem 0 1.2rem

global css .atlas-index a
	raw-display: flex
	raw-justify-content: space-between
	raw-align-items: center
	raw-gap: .4rem
	raw-padding-block: .18rem
	raw-color: var(--muted)
	raw-font-size: .86rem
	raw-text-decoration: none

global css .atlas-index a@hover
	raw-color: var(--accent)
	raw-text-decoration: underline

global css .atlas-index .atlas-index-group-link
	raw-color: var(--text)
	raw-font-weight: 700
	raw-font-size: .92rem

global css .atlas-index-note
	raw-font-size: .76rem
	raw-color: var(--muted)

global css .atlas-dot
	raw-width: .42rem
	raw-height: .42rem
	raw-border: 1px solid #94a0b6
	raw-border-radius: 50%
	raw-flex: none

global css .atlas-dot.measured
	raw-background: var(--ok)
	raw-border-color: var(--ok)

global css .atlas-content
	raw-min-width: 0

global css .atlas-reading
	raw-padding: 0 0 2.5rem
	raw-max-width: 78ch

global css .atlas-reading h2,.atlas-method h2
	raw-font-size: clamp(1.8rem, 3vw, 2.5rem)

global css .atlas-reading p,.atlas-method li
	raw-color: var(--muted)

global css .atlas-group
	raw-margin-block: 1.5rem 4rem
	raw-scroll-margin-top: 1rem

global css .atlas-group-head
	raw-display: flex
	raw-justify-content: space-between
	raw-align-items: end
	raw-gap: 1rem
	raw-padding: 0 0 1rem
	raw-border-bottom: 2px solid var(--text)

global css .atlas-group-head h2
	raw-font-size: clamp(2.2rem, 4vw, 3.5rem)

global css .atlas-group-head p
	raw-margin: .25rem 0
	raw-color: var(--muted)

global css .atlas-group-head > span
	raw-font-family: var(--mono)
	raw-font-size: .85rem
	raw-white-space: nowrap

global css .atlas-project
	raw-margin: 0
	raw-padding: 0
	raw-border: 0
	raw-border-bottom: 1px solid var(--line)
	raw-background: transparent
	raw-scroll-margin-top: 1rem

global css .atlas-project > summary
	raw-display: grid
	raw-grid-template-columns: 7rem minmax(0,1fr) auto 1rem
	raw-gap: .8rem 1rem
	raw-align-items: center
	raw-cursor: pointer
	raw-list-style: none
	raw-padding: 1.05rem 0

global css .atlas-project > summary::-webkit-details-marker
	raw-display: none

global css .atlas-project > summary::after
	raw-content: "+"
	raw-grid-column: 4
	raw-color: var(--accent)
	raw-font-size: 1.3rem
	raw-line-height: 1

global css .atlas-project[open] > summary::after
	raw-content: "−"

global css .atlas-project-name
	raw-font-size: 1rem
	raw-font-weight: 750
	raw-color: var(--text)

global css .atlas-project-task
	raw-font-size: .9rem
	raw-color: var(--muted)

global css .atlas-state
	raw-font-size: .76rem
	raw-color: var(--warn)
	raw-white-space: nowrap

global css .atlas-state.nelua-win
	raw-color: var(--ok)

global css .atlas-state.outside-win
	raw-color: #9c542b

global css .atlas-state.parity
	raw-color: var(--muted)

global css .atlas-project-body
	raw-padding: .1rem 0 2rem 1rem
	raw-border-left: 2px solid var(--accent-light)

global css .atlas-level
	raw-padding: 1.4rem 0 1.2rem 1.5rem
	raw-border-top: 1px solid var(--line)

global css .atlas-level h3
	raw-font-size: clamp(1.3rem, 2vw, 1.7rem)

global css .atlas-level p
	raw-max-width: 70ch

global css .atlas-level .eyebrow
	raw-color: var(--accent)

global css .atlas-subnote
	raw-color: var(--muted)
	raw-font-size: .85rem

global css .atlas-contract
	raw-display: grid
	raw-grid-template-columns: repeat(3,minmax(0,1fr))
	raw-gap: .6rem
	raw-margin: 1.2rem 0 0

global css .atlas-contract > div
	raw-min-width: 0

global css .atlas-contract dt
	raw-font-size: .74rem
	raw-text-transform: uppercase
	raw-letter-spacing: .08em
	raw-color: var(--muted)

global css .atlas-contract dd
	raw-margin: .2rem 0 0
	raw-overflow-wrap: anywhere

global css .atlas-contract code
	raw-font-size: .78rem

global css .atlas-table-wrap
	raw-overflow-x: auto
	raw-margin-top: 1.2rem

global css .atlas-table-wrap table
	raw-width: 100%
	raw-border-collapse: collapse
	raw-font-size: .84rem

global css .atlas-table-wrap th,.atlas-table-wrap td
	raw-padding: .6rem .7rem
	raw-border-bottom: 1px solid var(--line)
	raw-text-align: left
	raw-white-space: nowrap

global css .atlas-table-wrap thead th
	raw-color: var(--muted)
	raw-font-size: .7rem
	raw-text-transform: uppercase
	raw-letter-spacing: .06em

global css .atlas-comparison tbody tr:first-child
	raw-background: var(--accent-light)

global css .atlas-number
	raw-font-family: var(--mono)
	raw-font-variant-numeric: tabular-nums

global css .atlas-comparison meter
	raw-width: min(7rem, 12vw)
	raw-height: .7rem
	raw-appearance: none
	raw-background: transparent

global css .atlas-comparison meter::-webkit-meter-bar
	raw-background: #e2e7f0
	raw-border: 0

global css .atlas-comparison meter::-webkit-meter-optimum-value
	raw-background: #315ad0

global css .atlas-comparison meter.outside::-webkit-meter-optimum-value
	raw-background: #ce8646

global css .atlas-comparison meter::-moz-meter-bar
	raw-background: #315ad0

global css .atlas-comparison meter.outside::-moz-meter-bar
	raw-background: #ce8646

global css .atlas-downloads
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: .5rem 1.3rem
	raw-font-size: .86rem

global css .atlas-samples
	raw-margin-top: 1.5rem
	raw-padding: .8rem 0
	raw-border: 0
	raw-border-top: 1px solid var(--line)
	raw-background: transparent

global css .atlas-samples > summary
	raw-cursor: pointer
	raw-color: var(--accent)
	raw-font-weight: 650

global css .atlas-pending
	raw-color: var(--muted)

global css .atlas-method
	raw-padding-top: 2rem
	raw-border-top: 2px solid var(--text)

global css .atlas-method ol
	raw-padding-left: 1.3rem

global css .atlas-method li
	raw-padding: .2rem 0

global css .atlas-layout@media(max-width:52rem)
	raw-grid-template-columns: 1fr

global css .atlas-map-head@media(max-width:68rem)
	raw-display: block

global css .atlas-map-tally@media(max-width:68rem)
	raw-margin-top: .85rem

global css .atlas-map-row@media(max-width:68rem)
	raw-grid-template-columns: 7rem minmax(9rem,1fr) minmax(12rem,1.4fr) 8rem

global css .atlas-map-times@media(max-width:68rem)
	raw-display: none

global css .atlas-map-row@media(max-width:52rem)
	raw-grid-template-columns: 6.5rem minmax(0,1fr) 8rem
	raw-gap: .4rem .7rem

global css .atlas-map-project@media(max-width:52rem)
	raw-grid-column: 1
	raw-grid-row: 1

global css .atlas-map-task@media(max-width:52rem)
	raw-grid-column: 2
	raw-grid-row: 1

global css .atlas-map-factor@media(max-width:52rem)
	raw-grid-column: 3
	raw-grid-row: 1
	raw-text-align: right

global css .atlas-map-plot@media(max-width:52rem)
	raw-grid-column: 1 / -1
	raw-grid-row: 2

global css .atlas-map-times@media(max-width:52rem)
	raw-display: block
	raw-grid-column: 1 / -1
	raw-grid-row: 3
	raw-text-align: left

global css .atlas-map-axis@media(max-width:52rem)
	raw-margin-top: .8rem

global css .atlas-index@media(max-width:52rem)
	raw-position: static
	raw-max-height: none
	raw-overflow: visible
	raw-display: grid
	raw-grid-template-columns: repeat(3,minmax(0,1fr))
	raw-gap: .6rem
	raw-border-left: none
	raw-border-bottom: 1px solid var(--line)
	raw-padding: 0 0 1rem

global css .atlas-index-title@media(max-width:52rem)
	raw-grid-column: 1 / -1

global css .atlas-index-note@media(max-width:52rem)
	raw-grid-column: 1 / -1

global css .atlas-project > summary@media(max-width:38rem)
	raw-grid-template-columns: minmax(0,1fr) auto 1rem
	raw-padding: .85rem 0
	raw-gap: .35rem .8rem

global css .atlas-project > summary::after@media(max-width:38rem)
	raw-grid-column: 3

global css .atlas-project-task@media(max-width:38rem)
	raw-grid-column: 1 / -1
	raw-grid-row: 2

global css .atlas-contract@media(max-width:38rem)
	raw-grid-template-columns: 1fr

global css .atlas-group-head@media(max-width:38rem)
	raw-display: block

global css .atlas-group-head > span@media(max-width:38rem)
	raw-display: block
	raw-margin-top: .5rem

global css .atlas-map-row@media(max-width:38rem)
	raw-grid-template-columns: minmax(0,1fr) auto
	raw-gap: .3rem .4rem

global css .atlas-map-project@media(max-width:38rem)
	raw-grid-column: 1
	raw-grid-row: 1

global css .atlas-map-factor@media(max-width:38rem)
	raw-grid-column: 2
	raw-grid-row: 1

global css .atlas-map-task@media(max-width:38rem)
	raw-grid-column: 1 / -1
	raw-grid-row: 2

global css .atlas-map-plot@media(max-width:38rem)
	raw-grid-row: 3

global css .atlas-map-times@media(max-width:38rem)
	raw-grid-row: 4
