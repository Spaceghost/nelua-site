global css .coverage-page
	raw-padding-block: clamp(1.5rem, 5vw, 4rem)

global css .coverage-heading
	raw-border-bottom: 1px solid var(--line)
	raw-padding-bottom: 1.5rem

global css .coverage-heading > a
	raw-font-size: .9rem
	raw-font-weight: 600

global css .coverage-heading h1
	raw-margin-top: .9rem
	raw-font-size: clamp(2.7rem, 7vw, 5rem)

global css .coverage-heading > p
	raw-max-width: 62ch
	raw-color: var(--muted)

global css .coverage-totals
	raw-display: flex
	raw-gap: 1px
	raw-background: var(--line)
	raw-border: 1px solid var(--line)
	raw-width: fit-content
	raw-max-width: 100%
	raw-margin: 1.7rem 0 1rem

global css .coverage-totals > div
	raw-display: flex
	raw-flex-direction: column-reverse
	raw-padding: .7rem clamp(.7rem, 3vw, 2rem)
	raw-background: var(--quiet)

global css .coverage-totals dt
	raw-font-size: .82rem
	raw-color: var(--muted)

global css .coverage-totals dd
	raw-margin: 0
	raw-font: 600 clamp(1.55rem, 4vw, 2.35rem) / 1.25 var(--mono)
	raw-letter-spacing: -.055em

global css .coverage-totals > @nth-child(2) dd
	raw-color: var(--accent)

global css .coverage-evidence
	raw-font-size: .85rem
	raw-margin-bottom: 0

global css .coverage-page section
	raw-margin-top: 2rem

global css .coverage-page h2
	raw-font-size: clamp(1.5rem, 3vw, 2.1rem)

global css .coverage-key,.coverage-extras p
	raw-max-width: 74ch
	raw-color: var(--muted)

global css .coverage-controls
	raw-display: flex
	raw-gap: .7rem 1rem
	raw-flex-wrap: wrap
	raw-align-items: end
	raw-margin-top: 1.25rem

global css .coverage-field
	raw-display: grid
	raw-gap: .25rem
	raw-font-size: .85rem
	raw-font-weight: 600

global css .coverage-field@first-child
	raw-flex: 1 1 13rem

global css .coverage-controls input,.coverage-controls select,.coverage-controls button
	raw-min-width: 0
	raw-height: 2.55rem
	raw-padding: .45rem .65rem
	raw-font: 400 .95rem var(--body)
	raw-color: var(--text)
	raw-background: var(--paper)
	raw-border: 1px solid #959fb0
	raw-border-radius: 3px

global css .coverage-controls input
	raw-width: 100%

global css .coverage-controls button
	raw-color: var(--accent)
	raw-cursor: pointer

global css #coverage-results
	raw-font: .82rem var(--mono)
	raw-margin: 1.4rem 0 .6rem
	raw-color: var(--muted)

global css .coverage-scroll
	raw-overflow-x: auto
	raw-border-block: 1px solid var(--line)

global css .coverage-scroll table
	raw-min-width: 30rem

global css .coverage-scroll thead
	raw-background: var(--quiet)

global css .coverage-scroll tbody th
	raw-font: 500 .95rem var(--mono)
	raw-color: var(--text)
	raw-text-transform: none
	raw-letter-spacing: 0

global css .coverage-scroll code
	raw-padding: 0
	raw-background: transparent

global css .coverage-scroll td span
	raw-display: inline-block

global css .coverage-scroll tbody tr@hover
	raw-background: var(--quiet)

global css .coverage-scroll .present
	raw-color: var(--ok)
	raw-font-weight: 600

global css .coverage-scroll .missing
	raw-color: var(--warn)

global css .coverage-scroll .unused
	raw-color: var(--muted)

global css .coverage-field@media(max-width:42rem)
	raw-flex: 1 1 auto

global css .coverage-field@first-child@media(max-width:42rem)
	raw-flex-basis: 100%

global css .coverage-scroll table@media(max-width:42rem)
	raw-min-width: 17.5rem
	raw-table-layout: fixed
	raw-font-size: .82rem

global css .coverage-scroll th@media(max-width:42rem)
	raw-padding: .5rem .22rem
	raw-overflow-wrap: anywhere

global css .coverage-scroll td@media(max-width:42rem)
	raw-padding: .5rem .22rem
	raw-overflow-wrap: anywhere

global css .coverage-scroll thead th@media(max-width:42rem)
	raw-font-size: .65rem
	raw-letter-spacing: .02em

global css .coverage-scroll th@nth-child(1)@media(max-width:42rem)
	raw-width: 28%

global css .coverage-scroll th@nth-child(2)@media(max-width:42rem)
	raw-width: 26%

global css .coverage-scroll th@nth-child(3)@media(max-width:42rem)
	raw-width: 25%

global css .coverage-scroll th@nth-child(4)@media(max-width:42rem)
	raw-width: 21%

global css .coverage-owner@media(max-width:42rem)
	raw-position: absolute
	raw-width: 1px
	raw-height: 1px
	raw-overflow: hidden
	raw-clip-path: inset(50%)
