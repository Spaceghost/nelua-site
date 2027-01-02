global css .nebox-guide
	raw-color: var(--text)

global css .nebox-guide h1,.nebox-guide h2,.nebox-guide h3
	raw-text-wrap: balance

global css .nebox-guide a
	raw-font-weight: 550

global css .nebox-guide code
	raw-font-size: .91em

global css .nebox-guide p
	raw-line-height: 1.6

global css .ng-links
	raw-display: flex
	raw-align-items: center
	raw-flex-wrap: wrap
	raw-gap: .65rem 1.35rem

global css .ng-links a
	raw-text-underline-offset: .28em

global css .ng-terminal
	raw-min-width: 0
	raw-margin: 0
	raw-align-self: center
	raw-color: var(--text)
	raw-background: white
	raw-border: 1px solid var(--line)
	raw-border-radius: 14px
	raw-overflow: hidden
	raw-font-family: var(--mono)

global css .ng-terminal figcaption
	raw-display: flex
	raw-justify-content: space-between
	raw-gap: 1rem
	raw-padding: .9rem clamp(16px, 2.4vw, 29px)
	raw-border-bottom: 1px solid var(--line)
	raw-color: var(--muted)
	raw-font-size: .875rem

global css .ng-terminal figcaption span@first-child
	raw-color: var(--text)
	raw-font-weight: 650

global css .ng-section .ng-terminal pre
	raw-margin: 0
	raw-border: 0
	raw-background: #111e39
	raw-color: #e4efff
	raw-padding: clamp(24px, 3vw, 40px) clamp(16px, 2.4vw, 29px)
	raw-line-height: 1.65

global css .ng-terminal pre code
	raw-background: transparent
	raw-padding: 0
	raw-color: inherit
	raw-font-size: clamp(.83rem, 1.3vw, 1rem)

global css .ng-command
	raw-color: #e4efff

global css .ng-output
	raw-color: #92ead6

global css .ng-section
	raw-border-top: 1px solid var(--line)
	raw-padding-block: clamp(32px, 5vw, 60px)

global css .ng-section h2
	raw-margin: 0
	raw-font-size: clamp(1.85rem, 3.7vw, 3rem)
	raw-letter-spacing: -.055em

global css .ng-section-head
	raw-display: flex
	raw-align-items: baseline
	raw-justify-content: space-between
	raw-flex-wrap: wrap
	raw-gap: .7rem 1.3rem

global css .ng-revision,.ng-invocation
	raw-margin: 0
	raw-font: .875rem / 1.5 var(--mono)
	raw-color: var(--muted)

global css .ng-revision code,.ng-invocation
	raw-background: transparent
	raw-padding: 0

global css .ng-coverage-note
	raw-display: flex
	raw-flex-wrap: wrap
	raw-align-items: baseline
	raw-justify-content: space-between
	raw-gap: .5rem 2.25rem
	raw-margin-top: 1.2rem

global css .ng-coverage-note p,.ng-copy
	raw-color: var(--muted)
	raw-max-width: 68ch
	raw-margin: 0

global css .ng-coverage-note .ng-links
	raw-gap: .45rem 1rem

global css .ng-copy
	raw-margin-top: .9rem

global css .ng-directory
	raw-margin-top: 1.8rem
	raw-border-top: 2px solid var(--text)

global css .ng-group
	raw-display: grid
	raw-grid-template-columns: 5.5rem minmax(0, 1fr)
	raw-align-items: baseline
	raw-gap: .5rem 1.2rem
	raw-padding-block: 1.05rem
	raw-border-bottom: 1px solid var(--line)

global css .ng-group h3
	raw-font: 550 1rem / 1.6 var(--mono)
	raw-letter-spacing: -.035em
	raw-color: var(--accent)

global css .ng-names
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: .3rem 1.05rem
	raw-margin: 0
	raw-padding: 0
	raw-list-style: none
	raw-font: .95rem / 1.65 var(--mono)

global css .ng-footnotes
	raw-display: grid
	raw-grid-template-columns: repeat(2, minmax(0, 1fr))
	raw-gap: .7rem 3rem
	raw-margin-top: 1rem

global css .ng-footnotes p
	raw-color: var(--muted)
	raw-margin: .25rem 0

global css .ng-footnotes strong
	raw-color: var(--text)

global css .ng-features
	raw-display: grid
	raw-grid-template-columns: repeat(3, minmax(0, 1fr))
	raw-gap: 1.5rem clamp(24px, 4vw, 46px)
	raw-margin: 1.75rem 0

global css .ng-features article
	raw-border-top: 2px solid var(--line)
	raw-padding-top: 1.15rem

global css .ng-features h3
	raw-font-size: 1.3rem

global css .ng-features p,.ng-build p,.ng-details p
	raw-color: var(--muted)
	raw-margin: .6rem 0 0

global css .ng-details
	raw-background: var(--accent-light)
	raw-border: 1px solid var(--line)
	raw-padding: 1rem 1.25rem
	raw-margin: 0

global css .ng-details summary
	raw-color: var(--text)

global css .ng-details[open] > summary
	raw-margin-bottom: 0

global css .ng-details a
	raw-display: inline-block
	raw-margin-top: .6rem

global css .ng-build
	raw-display: grid
	raw-grid-template-columns: .9fr minmax(0, 1.15fr)
	raw-gap: 1.2rem clamp(26px, 4vw, 56px)
	raw-align-items: start
	raw-margin-top: 1.5rem

global css .ng-build p
	raw-margin: 0 0 .8rem

global css .ng-build pre
	raw-margin: 0

global css .ng-build code
	raw-font-size: .86rem

global css .ng-build@media(max-width:700px)
	raw-grid-template-columns: minmax(0, 1fr)

global css .ng-footnotes@media(max-width:700px)
	raw-grid-template-columns: minmax(0, 1fr)

global css .ng-features@media(max-width:700px)
	raw-grid-template-columns: minmax(0, 1fr)

global css .ng-section-head@media(max-width:700px)
	raw-align-items: flex-start

global css .ng-coverage-note .ng-links@media(max-width:700px)
	raw-margin-top: .5rem

global css .ng-group@media(max-width:700px)
	raw-grid-template-columns: 3.4rem minmax(0, 1fr)

global css .ng-group@media(max-width:400px)
	raw-grid-template-columns: minmax(0, 1fr)

global css .ng-example
	raw-display: grid
	raw-grid-template-columns: minmax(0, 1.2fr) minmax(0, 1fr)
	raw-gap: clamp(22px, 4vw, 48px)
	raw-margin-top: 24px
	raw-align-items: center

global css .ng-example@media(max-width:800px)
	raw-grid-template-columns: minmax(0, 1fr)

global css .ng-speeds
	raw-margin: .5rem 0 1rem
	raw-border-bottom: 1px solid var(--line)
	raw-padding-bottom: 1.3rem
	raw-font-variant-numeric: tabular-nums

global css .ng-speed-intro,.ng-key
	raw-display: flex
	raw-align-items: baseline
	raw-flex-wrap: wrap
	raw-gap: .4rem 1.15rem

global css .ng-speed-intro h2
	raw-margin: 0 auto 0 0

global css .ng-speed-intro > span,.ng-key-note,.ng-compare-label,.ng-speed-note
	raw-color: var(--muted)
	raw-font-size: .9rem

global css .ng-speeds p
	raw-margin: .65rem 0 0
	raw-max-width: 88ch

global css .ng-filter-set
	raw-margin-top: 1.1rem

global css .ng-switch
	raw-flex: 0 0 100%
	raw-min-width: 0
	raw-margin-top: .1rem

global css .ng-filter-set .ng-compare-label
	raw-min-width: 7rem

global css #nb-show-slower@checked ~ .ng-switch .ng-faster,#nb-show-slower@checked ~ .ng-switch .ng-equal
	raw-display: none

global css #nb-show-faster@checked ~ .ng-switch .ng-slower,#nb-show-faster@checked ~ .ng-switch .ng-equal
	raw-display: none

global css #nb-show-shell@checked ~ .ng-switch .ng-command-test
	raw-display: none

global css #nb-show-core@checked ~ .ng-switch .ng-added,#nb-show-added@checked ~ .ng-switch .ng-core
	raw-display: none

global css .ng-empty
	raw-display: none

global css #nb-show-slower@checked ~ .ng-switch .ng-no-slow,#nb-show-faster@checked ~ .ng-switch .ng-no-fast
	raw-display: block

global css .ng-compare-label
	raw-padding-right: .35rem
	raw-font-weight: 600

global css .ng-key
	raw-margin-block: .9rem .25rem
	raw-padding: .8rem 0
	raw-border-top: 1px solid var(--line)
	raw-font-weight: 650

global css .ng-key-fast,.ng-faster
	raw-color: #00725f

global css .ng-key-slow,.ng-slower
	raw-color: #b03c13

global css .ng-key-fast@before,.ng-key-slow@before
	raw-content: ''
	raw-display: inline-block
	raw-width: .7em
	raw-height: .7em
	raw-margin-right: .45em
	raw-background: currentColor

global css .ng-key-note
	raw-margin-left: auto
	raw-font-weight: 450

global css .ng-comparisons
	raw-list-style: none
	raw-padding: 0
	raw-margin: 0
	raw-border-bottom: 1px solid var(--line)

global css .ng-comparison
	raw-display: grid
	raw-grid-template-columns: minmax(0, 11rem) minmax(11rem, 1fr) 7.4rem 10.2rem
	raw-gap: 0 clamp(1rem, 2vw, 1.7rem)
	raw-align-items: center
	raw-font-size: .9rem
	raw-line-height: 1.35
	raw-min-width: 0
	raw-margin: 0
	raw-padding: 0

global css .ng-comparisons .ng-comparison
	raw-border-top: 1px solid #e4ebf4

global css .ng-comparisons .ng-comparison@hover
	raw-background: #f5f8ff

global css .ng-axis
	raw-font-size: .815rem
	raw-font-weight: 550
	raw-color: var(--muted)
	raw-padding: 0 0 .5rem

global css .ng-ticks
	raw-display: flex
	raw-justify-content: space-between
	raw-align-items: center
	raw-letter-spacing: -.03em

global css .ng-ticks > span
	raw-display: flex
	raw-width: 0
	raw-justify-content: center

global css .ng-mid
	raw-font-weight: 750
	raw-color: var(--text)

global css .ng-scale
	raw-display: block
	raw-width: 100%
	raw-height: 100%
	raw-min-height: 3.25rem
	raw-overflow: visible
	raw-fill: currentColor

global css .ng-grid
	raw-stroke: #dae1ed

global css .ng-origin
	raw-stroke: #596984
	raw-stroke-width: 1.5px

global css .ng-tip
	raw-stroke: currentColor
	raw-stroke-width: 2px

global css .ng-millis,.ng-heading,.ng-ratio
	raw-text-align: right

global css .ng-workload,.ng-ratio
	raw-display: grid
	raw-gap: .08rem
	raw-padding-block: .42rem

global css .ng-workload strong,.ng-millis strong
	raw-color: var(--text)
	raw-font: 550 .875rem / 1.35 var(--mono)
	raw-letter-spacing: -.025em

global css .ng-workload > span,.ng-millis
	raw-color: var(--muted)

global css .ng-millis
	raw-font: .84rem / 1.35 var(--mono)

global css .ng-workload > span,.ng-ratio > span
	raw-font-size: .79rem

global css .ng-ratio strong
	raw-font-size: 1rem

global css .ng-no-result
	raw-font-size: .9rem

global css .ng-raw
	raw-margin: 1.2rem 0
	raw-padding: .2rem 0

global css .ng-raw summary
	raw-cursor: pointer
	raw-color: var(--accent)
	raw-font-weight: 600

global css .ng-encoding
	raw-margin-block: 1.7rem
	raw-padding-top: 1.15rem
	raw-border-top: 2px solid var(--line)

global css .ng-encoding h3
	raw-margin: 0
	raw-font-size: 1.2rem

global css .ng-encode-row
	raw-display: grid
	raw-grid-template-columns: 4.6rem repeat(2,minmax(0,1fr))
	raw-align-items: center
	raw-column-gap: clamp(1rem, 4vw, 3.8rem)
	raw-padding-block: .48rem
	raw-font-size: .91rem

global css .ng-encode-labels
	raw-color: var(--muted)
	raw-font-weight: 550
	raw-font-size: .84rem

global css .ng-encode-measure
	raw-display: grid
	raw-grid-template-columns: minmax(0,1fr) 6.5rem
	raw-gap: 1rem
	raw-align-items: center
	raw-text-align: right
	raw-font-variant-numeric: tabular-nums

global css .ng-encode-bar
	raw-display: block
	raw-width: 100%
	raw-height: .68rem
	raw-fill: #5571a9

global css .ng-encode-nebox .ng-encode-bar
	raw-fill: #00725f

global css .ng-encode-nebox
	raw-font-weight: 660

global css .ng-encode-measure@media(max-width:700px)
	raw-grid-template-columns: minmax(0,1fr)
	raw-gap: .2rem
	raw-text-align: left

global css .ng-encode-row@media(max-width:530px)
	raw-grid-template-columns: 3.8rem repeat(2,minmax(0,1fr))
	raw-column-gap: .65rem
	raw-font-size: .8rem
	raw-letter-spacing: -.01em

global css .ng-encode-labels@media(max-width:530px)
	raw-align-items: end

global css .ng-counts
	raw-display: grid
	raw-grid-template-columns: repeat(3, minmax(0,1fr))
	raw-gap: clamp(1.2rem, 3vw, 2.5rem)
	raw-margin-block: 1.5rem

global css .ng-count
	raw-border-top: 2px solid var(--line)
	raw-padding-top: 1rem

global css .ng-count h3
	raw-font: 600 1.1rem / 1.4 var(--mono)
	raw-margin: 0

global css .ng-count p
	raw-font-size: .94rem
	raw-margin: .2rem 0 .85rem

global css .ng-count-row
	raw-display: grid
	raw-grid-template-columns: 4.2rem minmax(2.5rem, 1fr) 5.45rem
	raw-gap: .55rem
	raw-font-size: .86rem
	raw-align-items: center
	raw-padding-block: .22rem

global css .ng-count-row strong
	raw-text-align: right
	raw-font-variant-numeric: tabular-nums
	raw-font-weight: 550

global css .ng-count-bar
	raw-width: 100%
	raw-height: .68rem
	raw-display: block
	raw-fill: #00725f

global css .ng-count-bar.ng-old
	raw-fill: #9aaac5

global css .ng-count-bar.ng-gnu
	raw-fill: #3557a6

global css .ng-counts@media(max-width:900px)
	raw-grid-template-columns: minmax(0,1fr)

global css .ng-comparison@media(max-width:850px)
	raw-grid-template-columns: 9.5rem minmax(0, 1fr) 7rem
	raw-column-gap: 1.6rem

global css .ng-millis@media(max-width:850px)
	raw-display: none

global css .ng-heading@last-child@media(max-width:850px)
	raw-display: none

global css .ng-comparison@media(max-width:630px)
	raw-grid-template-columns: minmax(0,1fr) auto
	raw-column-gap: .6rem

global css .ng-comparisons .ng-comparison@media(max-width:630px)
	raw-padding: .35rem .85rem .55rem

global css .ng-scale@media(max-width:630px)
	raw-grid-row: 2
	raw-grid-column: 1 / -1
	raw-height: 1.45rem
	raw-min-height: 0

global css .ng-axis@media(max-width:630px)
	raw-display: block
	raw-padding: .4rem .85rem .65rem

global css .ng-axis > span@media(max-width:630px)
	raw-display: none

global css .ng-key-note@media(max-width:630px)
	raw-margin-left: 0
	raw-width: 100%

global css .ng-compare-label@media(max-width:630px)
	raw-width: 100%

global css .ng-ticks@media(max-width:420px)
	raw-font-size: .71rem
