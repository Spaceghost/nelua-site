global css .page-details p code
	raw-overflow-wrap: anywhere

global css .performance-summary,#benchmark-results > p
	raw-max-width: 76ch

global css .performance-summary .eyebrow
	raw-margin-block: .6rem 1rem

global css .standalone-timings tbody th
	raw-text-transform: none
	raw-letter-spacing: normal
	raw-font-weight: 500
	raw-font-size: .875rem
	raw-color: var(--text)
	raw-overflow-wrap: anywhere

global css .performance-summary td
	raw-font-variant-numeric: tabular-nums

global css .hero .stats@media(max-width:40rem)
	raw-display: grid
	raw-gap: 4px

global css .standalone-timings table@media(max-width:40rem)
	raw-min-width: 0
	raw-font-size: 13px

global css .standalone-timings tr > *@media(max-width:40rem)
	raw-padding: 9px 5px

global css .standalone-timings tbody th@media(max-width:40rem)
	raw-font-size: 12px

global css .performance-summary table@media(max-width:40rem)
	raw-min-width: 0
	raw-font-size: 12px

global css .performance-summary tr > *@media(max-width:40rem)
	raw-letter-spacing: normal
	raw-padding: 9px 4px
	raw-overflow-wrap: anywhere

global css .performance-summary th@media(max-width:40rem)
	raw-font-size: 11px

global css #benchmark-filters
	raw-align-items: end
	raw-gap: .75rem 1rem
	raw-margin: 1.25rem 0

global css #benchmark-filters label
	raw-display: grid
	raw-gap: .25rem
	raw-font-size: .875rem

global css #benchmark-filters input,#benchmark-filters select
	raw-width: 100%
	raw-min-height: 2.75rem
	raw-font-size: 1rem

global css #benchmark-filters input
	raw-flex: none

global css #benchmark-results td@nth-child(n + 2)@nth-child(-n + 6)
	raw-white-space: nowrap
	raw-font-variant-numeric: tabular-nums

global css #benchmark-filters@media(max-width:40rem)
	raw-display: grid
	raw-grid-template-columns: minmax(0, 1fr)

global css #benchmark-clear@media(max-width:40rem)
	raw-justify-self: start

global css .st-nelibc
	raw-color: var(--ok)

global css .st-runtime-only
	raw-color: var(--warn)

global css .st-missing
	raw-color: var(--bad)

global css .explorer .explorer-meta
	raw-margin-bottom: 14px

global css .explorer .explorer-meta p
	raw-max-width: 78ch
	raw-margin: 6px 0

global css .explorer .controls
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 10px
	raw-align-items: end
	raw-margin-bottom: 12px

global css .explorer .field
	raw-display: grid
	raw-gap: 5px
	raw-flex: 0 1 190px
	raw-color: var(--muted)
	raw-font-size: 12px

global css .explorer .field > span
	raw-font-weight: 600

global css .explorer .search-field
	raw-flex: 1 1 220px

global css .explorer input@focus-visible,.explorer select@focus-visible,.explorer button@focus-visible
	raw-outline: 2px solid var(--accent)
	raw-outline-offset: 2px

global css .explorer select@disabled
	raw-opacity: 0.65
	raw-cursor: not-allowed

global css .explorer .inventory-description
	raw-color: var(--muted)
	raw-margin: 8px 0 10px

global css .explorer .explorer-summary
	raw-display: grid
	raw-grid-template-columns: repeat(3, minmax(0, 1fr))
	raw-gap: 8px
	raw-margin: 14px 0

global css .explorer .explorer-summary > div
	raw-display: flex
	raw-align-items: baseline
	raw-justify-content: space-between
	raw-gap: 8px
	raw-padding: 9px 12px
	raw-border: 1px solid var(--line)
	raw-background: var(--quiet)

global css .explorer .explorer-summary dt
	raw-color: var(--muted)
	raw-font-size: 13px

global css .explorer .explorer-summary dd
	raw-margin: 0
	raw-font: 600 16px / 1.2 var(--mono)

global css .explorer .count
	raw-font: 13px / 1.4 var(--mono)
	raw-color: var(--muted)
	raw-margin: 8px 0 10px

global css .explorer .also-runtime
	raw-display: inline-block
	raw-margin-left: 8px
	raw-color: var(--muted)
	raw-font-size: 12px

global css .explorer caption
	raw-text-align: left
	raw-padding: 0 0 8px
	raw-color: var(--muted)

global css .explorer table
	raw-min-width: 540px

global css .explorer input,.explorer select
	raw-width: 100%

global css .explorer .field@media(max-width:40rem)
	raw-flex-basis: 100%

global css .explorer .search-field@media(max-width:40rem)
	raw-flex-basis: 100%

global css .explorer .explorer-summary@media(max-width:40rem)
	raw-grid-template-columns: 1fr

global css .arm64-measurements
	raw-display: grid
	raw-grid-template-columns: repeat(2, minmax(0, 1fr))
	raw-gap: 1px
	raw-margin: 1.5rem 0 1rem
	raw-border: 1px solid var(--line)
	raw-background: var(--line)

global css .arm64-measurements > div
	raw-min-width: 0
	raw-padding: clamp(16px, 3vw, 28px)
	raw-background: var(--quiet)

global css .arm64-measurements dt
	raw-color: var(--muted)
	raw-font: 600 .75rem / 1.5 var(--mono)
	raw-letter-spacing: .06em
	raw-text-transform: uppercase

global css .arm64-measurements dd
	raw-margin: 0

global css .arm64-measurements .arm64-count
	raw-margin-block: .4rem .55rem
	raw-color: var(--accent)
	raw-font-size: clamp(2.15rem, 5vw, 3.6rem)
	raw-font-weight: 550
	raw-line-height: 1
	raw-letter-spacing: -.055em
	raw-font-variant-numeric: tabular-nums

global css .arm64-actions
	raw-align-items: center

global css .arm64-results details .kv
	raw-gap: .6rem 1.1rem
	raw-margin-bottom: 0

global css .arm64-measurements@media(max-width:40rem)
	raw-grid-template-columns: minmax(0, 1fr)

global css .arm64-results details .kv@media(max-width:40rem)
	raw-row-gap: .2rem
