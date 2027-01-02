global css #benchmark-results > p
	raw-max-width: 76ch

global css .standalone-timings tbody th
	raw-text-transform: none
	raw-letter-spacing: normal
	raw-font-weight: 500
	raw-font-size: .875rem
	raw-color: var(--text)
	raw-overflow-wrap: anywhere

global css .standalone-timings table@media(max-width:40rem)
	raw-min-width: 0
	raw-font-size: 13px

global css .standalone-timings tr > *@media(max-width:40rem)
	raw-padding: 9px 5px

global css .standalone-timings tbody th@media(max-width:40rem)
	raw-font-size: 12px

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

global css .explorer .source-help
	raw-margin: 0 0 12px
	raw-color: var(--muted)
	raw-font-size: .92rem
	raw-line-height: 1.5

global css #symbol-results .symbol-link, #symbol-results .variants summary
	raw-display: inline-flex
	raw-align-items: baseline
	raw-gap: 6px
	raw-flex-wrap: wrap
	raw-color: var(--accent)
	raw-font-weight: 500
	raw-line-height: 1.55

global css #symbol-results .symbol-link code, #symbol-results .variants summary code
	raw-color: inherit
	raw-text-decoration: underline
	raw-text-underline-offset: 3px
	raw-text-decoration-color: #a1b5ee
	raw-overflow-wrap: anywhere

global css #symbol-results .symbol-link span, #symbol-results .variants summary span
	raw-font: 500 .8rem / 1.25 var(--body)

global css #symbol-results .variants
	raw-border: none
	raw-padding: 0
	raw-margin: 0

global css #symbol-results .variants summary
	raw-padding: 0

global css #symbol-results .variants summary::after
	raw-margin: 0
	raw-font-size: 1rem

global css #symbol-results .variants a
	raw-display: block
	raw-width: fit-content
	raw-max-width: 100%
	raw-padding: 6px 0
	raw-font: 500 .81rem / 1.5 var(--mono)
	raw-color: var(--accent)
	raw-overflow-wrap: anywhere
	raw-text-decoration: underline
	raw-text-underline-offset: 3px

global css #symbol-results tbody tr@hover
	raw-background: #f0f4fb

global css #symbol-results a@focus-visible
	raw-outline: 2px solid var(--accent)
	raw-outline-offset: 3px

global css #symbol-results table
	raw-min-width: 0
	raw-table-layout: fixed

global css #symbol-results :is(th,td,code)
	raw-overflow-wrap: anywhere

global css #symbol-results table@media(max-width:40rem)
	raw-font-size: .82rem

global css #symbol-results :is(th,td)@media(max-width:40rem)
	raw-padding: 10px 5px
	raw-overflow-wrap: anywhere

global css #symbol-results th@first-child@media(max-width:40rem)
	raw-width: 40%

global css #symbol-results .also-runtime@media(max-width:40rem)
	raw-display: block
	raw-margin: 3px 0 0

global css #symbol-results :is(table,tbody,caption)@media(max-width:36rem)
	raw-display: block

global css #symbol-results thead@media(max-width:36rem)
	raw-position: absolute
	raw-clip-path: inset(50%)
	raw-width: 1px
	raw-height: 1px
	raw-overflow: hidden

global css #symbol-results tbody tr@media(max-width:36rem)
	raw-display: grid
	raw-grid-template-columns: minmax(0, 1fr) auto
	raw-border-top: 1px solid var(--line)
	raw-padding: 9px 14px
	raw-gap: 4px 8px

global css #symbol-results tbody tr td@media(max-width:36rem)
	raw-border: none
	raw-padding: 0
	raw-min-width: 0

global css #symbol-results tbody td@first-child@media(max-width:36rem)
	raw-grid-column: 1 / -1

global css #symbol-results tbody td@nth-child(2)@media(max-width:36rem)
	raw-color: var(--muted)

global css #symbol-results tbody td@last-child@media(max-width:36rem)
	raw-max-width: 120px
	raw-text-align: right

global css #symbol-results .variants a@media(max-width:36rem)
	raw-padding: 9px 0

global css .explorer input,.explorer select
	raw-width: 100%

global css #explorer .controls@media(max-width:40rem)
	raw-display: grid
	raw-grid-template-columns: repeat(2, minmax(0, 1fr))
	raw-gap: 10px

global css #explorer .search-field@media(max-width:40rem)
	raw-grid-column: 1 / -1

global css #explorer .field@media(max-width:40rem)
	raw-font-size: clamp(.77rem, 3.5vw, .89rem)

global css #explorer select@media(max-width:40rem)
	raw-font-size: .82rem
	raw-padding-inline: 6px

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

global css #census-mode-4@checked ~ #census-mode-4-view
	raw-display: block

global css .lib-guide .census-mode@media(max-width:68rem)
	raw-margin-top: 12px
	raw-justify-content: start

global css .lib-guide .census-mode label@media(max-width:40rem)
	raw-padding: 7px 9px

global css .lib-guide .test-changes
	raw-columns: 2 17rem
	raw-padding-left: 1.25rem
	raw-overflow-wrap: anywhere

global css .lib-guide .timing-group .ratio.overlap
	raw-color: var(--muted)

global css .lib-guide .outcome-profiles
	raw-grid-template-columns: repeat(4,minmax(0,1fr))
	raw-background: white
	raw-border: 1px solid var(--line)
	raw-border-radius: 16px
	raw-margin-top: 1rem

global css .lib-guide .outcome-profiles .key
	raw-gap: .3rem 1rem
	raw-flex-direction: column
	raw-align-items: start

global css .lib-guide .outcome-profiles@media(max-width:62rem)
	raw-grid-template-columns: repeat(2,minmax(0,1fr))
	raw-row-gap: 1.5rem

global css .lib-guide .outcome-profiles .test-pair@media(max-width:62rem)
	raw-padding: 0 18px
	raw-border-top: 0

global css .lib-guide .outcome-profiles .test-pair@nth-child(odd)@media(max-width:62rem)
	raw-border-left: 0

global css .lib-guide .outcome-profiles@media(max-width:28rem)
	raw-grid-template-columns: minmax(0,1fr)
	raw-padding-block: 20px

global css .lib-guide .outcome-profiles .key@media(max-width:28rem)
	raw-flex-direction: row

global css .lib-guide .outcome-profiles .test-pair@media(max-width:28rem)
	raw-border-left: 0

global css .lib-guide .change-grid
	raw-display: grid
	raw-grid-template-columns: minmax(0, .95fr) minmax(0, 1.05fr)
	raw-gap: clamp(32px, 6vw, 88px)
	raw-align-items: start

global css .lib-guide .change-list
	raw-padding: 0
	raw-margin: 14px 0 24px
	raw-list-style: none

global css .lib-guide .change-list li
	raw-margin-block: 12px
	raw-color: var(--muted)

global css .lib-guide .change-list a
	raw-font-weight: 600

global css .lib-guide .receipt-picker label
	raw-flex: 1 1 auto
	raw-padding: 9px 5px

global css .lib-guide .receipt-stage
	raw-margin-top: 12px
	raw-display: grid
	raw-place-items: center
	raw-background: radial-gradient(#c6d6ff 1px, transparent 1px) 0 0 / 14px 14px #eef3ff
	raw-padding: clamp(16px, 2.6vw, 30px)
	raw-border-radius: 16px

global css .lib-guide .receipt-slip
	raw-width: min(100%, 23rem)
	raw-border: 1px solid #dce3f3
	raw-padding: clamp(14px, 2vw, 24px)
	raw-border-radius: 6px
	raw-background: white
	raw-box-shadow: 0 2px 4px #14296b0a, 0 10px 24px #14296b12

global css .lib-guide .receipt-slip dl
	raw-margin: 0
	raw-display: flex
	raw-gap: 8px
	raw-justify-content: space-between
	raw-border-bottom: 1px dashed #b8c5dc
	raw-padding-bottom: 15px

global css .lib-guide .receipt-slip dt
	raw-font-size: .84rem
	raw-color: var(--muted)
	raw-letter-spacing: normal

global css .lib-guide .receipt-slip dd
	raw-margin: 0
	raw-color: var(--text)
	raw-font-family: ui-monospace, monospace
	raw-font-weight: 500
	raw-font-size: clamp(.76rem, 1.15vw, .9rem)
	raw-line-height: 1.5

global css .lib-guide .receipt-slip samp
	raw-display: block
	raw-text-align: center
	raw-padding-top: 15px
	raw-color: var(--ok)
	raw-letter-spacing: -.045em
	raw-font-family: ui-monospace, monospace
	raw-font-weight: 650
	raw-font-size: clamp(1.32rem, 2.3vw, 1.9rem)
	raw-line-height: 1.25

global css .lib-guide .receipt-note
	raw-color: var(--muted)
	raw-font-size: .96rem
	raw-margin: 16px 0 0
	raw-min-height: 3.25em

global css .lib-guide #receipt details
	raw-margin-top: 12px

global css .lib-guide #money
	raw-margin-top: 44px

global css .lib-guide .money-picker
	raw-background: white
	raw-border-radius: 18px
	raw-border: 1px solid var(--line)
	raw-padding: var(--inset)

global css .lib-guide .money-stats
	raw-table-layout: fixed
	raw-width: 100%
	raw-min-width: 0
	raw-margin: 0 0 16px

global css .lib-guide .money-stats caption
	raw-padding: 16px 0

global css .lib-guide .money-stats td, .lib-guide .money-stats th
	raw-text-align: right
	raw-vertical-align: middle
	raw-padding: 12px clamp(6px, 1.2vw, 18px)

global css .lib-guide .money-stats th@first-child
	raw-text-align: left
	raw-width: 18%

global css .lib-guide .money-stats .meter
	raw-height: 7px
	raw-margin-top: 6px

global css .lib-guide .money-picker@media(max-width:36rem)
	raw-padding: 11px

global css .lib-guide .money-stats td@media(max-width:36rem)
	raw-font-size: clamp(.76rem, 3.5vw, .9rem)
	raw-padding: 10px 3px

global css .lib-guide .money-stats th@media(max-width:36rem)
	raw-font-size: clamp(.76rem, 3.5vw, .9rem)
	raw-padding: 10px 3px

global css .lib-guide .money-stats caption@media(max-width:36rem)
	raw-font-size: .84rem

global css .lib-guide .money-stats th@first-child@media(max-width:36rem)
	raw-width: 21%

global css .lib-guide .change-trend
	raw-padding: 20px 24px
	raw-background: white
	raw-margin: 0
	raw-border: 1px solid var(--line)
	raw-border-radius: 16px

global css .lib-guide .change-trend figcaption
	raw-font-size: 1rem
	raw-font-weight: 650
	raw-color: var(--text)
	raw-margin: 0 0 12px

global css .lib-guide .change-trend > div
	raw-display: grid
	raw-grid-template-columns: 3.6rem minmax(0,1fr) 2rem
	raw-gap: 14px
	raw-align-items: center
	raw-font-variant-numeric: tabular-nums
	raw-font-size: .94rem
	raw-margin-block: 6px

global css .lib-guide .change-trend b
	raw-text-align: end

global css .lib-guide .change-trend p
	raw-margin: 12px 0 0

global css .lib-guide .change-grid@media(max-width:54rem)
	raw-grid-template-columns: minmax(0,1fr)
	raw-gap: 32px

global css .lib-guide .change-trend@media(max-width:28rem)
	raw-padding: 14px 16px

global css .lib-guide #standalone-tests .sa-count
	raw-color: var(--text)
	raw-font-size: clamp(1.9rem, 3vw, 2.6rem)
	raw-font-weight: 650
	raw-line-height: 1.1
	raw-letter-spacing: -.05em
	raw-margin: 0 0 12px

global css .lib-guide #standalone-tests .sa-probe
	raw-grid-template-columns: 2.4rem minmax(0,1fr) auto
	raw-line-height: 1.85

global css .lib-guide #standalone-tests details
	raw-margin-top: 18px

# Compare source composition at two revisions independently of API coverage.
global css .mix-figure
	raw-display: grid
	raw-grid-template-columns: minmax(12rem, .76fr) minmax(0, 1.55fr)
	raw-gap: 1.5rem clamp(1.3rem, 4vw, 4rem)
	raw-padding: clamp(1.15rem, 3vw, 2.25rem)
	raw-margin: 0 0 1.75rem
	raw-align-items: center

global css .mix-summary strong
	raw-display: block
	raw-font-size: clamp(3.4rem, 6.5vw, 5.6rem)
	raw-letter-spacing: -.07em
	raw-line-height: 1.05
	raw-color: var(--accent)
	raw-font-variant-numeric: tabular-nums

global css .mix-summary span
	raw-display: block
	raw-font-weight: 650
	raw-margin: .45rem 0

global css .mix-summary p, .mix-figure figcaption
	raw-font-size: .93rem
	raw-color: var(--muted)
	raw-margin: 0

global css .mix-figure figcaption
	raw-grid-column: 1 / -1
	raw-padding-top: 1rem
	raw-border-top: 1px solid var(--line)
	raw-line-height: 1.6

global css .mix-line
	raw-display: flex
	raw-flex-wrap: wrap
	raw-align-items: baseline
	raw-justify-content: space-between
	raw-gap: .25rem .6rem
	raw-color: var(--muted)
	raw-font: 500 .85rem / 1.5 var(--mono)

global css .mix-bar
	raw-display: block
	raw-width: 100%
	raw-height: 1.5rem
	raw-margin: .4rem 0 1.1rem
	raw-border-radius: 5px

global css .mix-figure .mix-0
	raw-background-color: #315ef2
	raw-fill: #315ef2

global css .mix-figure .mix-1
	raw-background-color: #0a9c92
	raw-fill: #0a9c92

global css .mix-figure .mix-2
	raw-background-color: #e0993a
	raw-fill: #e0993a

global css .mix-figure .key
	raw-row-gap: .45rem
	raw-column-gap: 1rem

global css .caller-counts
	raw-display: grid
	raw-grid-template-columns: minmax(0, .9fr) minmax(0, 1.4fr)
	raw-gap: 1.5rem clamp(1.4rem, 4vw, 4rem)
	raw-align-items: start
	raw-margin: 1.5rem 0

global css .caller-counts h3
	raw-margin: 0 0 1rem
	raw-font-size: .95rem
	raw-font-weight: 650

global css .caller-counts a
	raw-font-size: .9rem

global css .caller-bar
	raw-display: block
	raw-width: 100%
	raw-height: .95rem
	raw-background: var(--line)
	raw-border-radius: .25rem
	raw-margin: .4rem 0 1.05rem
	raw-fill: #e0993a

global css .caller-counts@media(max-width:46rem)
	raw-grid-template-columns: minmax(0, 1fr)

global css #implementation .caller-counts :is(th,td)@media(max-width:35rem)
	raw-white-space: normal
	raw-line-height: 1.35

global css .caller-counts th a@media(max-width:35rem)
	raw-font-size: .82rem

global css .mix-bench
	raw-display: grid
	raw-grid-template-columns: repeat(auto-fit, minmax(min(100%, 24rem), 1fr))
	raw-gap: 2rem
	raw-margin: 1.25rem 0

global css .mix-bench a
	raw-font-size: .9rem

global css #implementation table
	raw-width: 100%
	raw-min-width: 0
	raw-font-variant-numeric: tabular-nums
	raw-text-align: right
	raw-margin: 0 0 .75rem

global css #implementation caption
	raw-font-size: .95rem
	raw-text-align: left
	raw-font-weight: 650
	raw-padding-bottom: .7rem

global css #implementation :is(td,th)
	raw-text-align: right
	raw-font-size: .94rem
	raw-padding: .65rem .4rem
	raw-letter-spacing: normal
	raw-text-transform: none

global css #implementation th:first-child
	raw-text-align: left
	raw-font-weight: 550

global css .mix-counts
	raw-max-width: 43rem

global css .mix-figure@media(max-width:46rem)
	raw-grid-template-columns: minmax(0, 1fr)

global css #implementation :is(td,th)@media(max-width:32rem)
	raw-font-size: .82rem
	raw-padding: .5rem .16rem

global css #implementation #nelua-examples :is(td,th)
	raw-text-align: left
	raw-padding: .85rem 1rem
	raw-vertical-align: middle

global css #nelua-examples :is(td,th) code
	raw-display: block
	raw-white-space: pre-wrap
	raw-overflow-wrap: break-word
	raw-word-break: normal
	raw-font-size: .86rem
	raw-padding: .45rem .6rem
	raw-line-height: 1.55

global css #nelua-examples :is(table,tbody,caption)@media(max-width:58rem)
	raw-display: block
	raw-margin: 0

global css #nelua-examples thead@media(max-width:58rem)
	raw-position: absolute
	raw-clip-path: inset(50%)
	raw-width: 1px
	raw-height: 1px
	raw-overflow: hidden

global css #nelua-examples tbody tr@media(max-width:58rem)
	raw-display: grid
	raw-grid-template-columns: minmax(0, 1fr)
	raw-border-top: 1px solid var(--line)
	raw-padding: .9rem 1rem
	raw-gap: .4rem

global css #implementation #nelua-examples tbody tr :is(td,th)@media(max-width:58rem)
	raw-display: block
	raw-text-align: left
	raw-padding: 0
	raw-font-size: .95rem
	raw-border: none
	raw-white-space: normal
