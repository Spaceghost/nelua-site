global css .bench-intro
	raw-max-width: 70ch
	raw-color: var(--muted)

global css .bench-feature
	raw-display: grid
	raw-grid-template-columns: 1.1fr 1fr
	raw-gap: clamp(1.5rem, 5vw, 4rem)
	raw-align-items: center
	raw-margin: 1.5rem 0 2rem
	raw-padding: clamp(1.2rem, 3vw, 2.4rem)
	raw-background: var(--accent-light)
	raw-border-top: 3px solid var(--accent)

global css .bench-feature .eyebrow
	raw-color: var(--accent)

global css .bench-feature h3
	raw-font-size: clamp(1.6rem, 3vw, 2.5rem)

global css .bench-chart,.bench-chart dd,.bench-pair,.bench-pair dd
	raw-margin: 0

global css .bench-chart > div
	raw-position: relative
	raw-padding-bottom: 1.2rem
	raw-margin: .6rem 0

global css .bench-chart strong
	raw-position: absolute
	raw-right: 0
	raw-top: 0

global css .bench-chart meter
	raw-position: absolute
	raw-bottom: .3rem
	raw-width: 100%
	raw-height: .52rem
	raw-appearance: none
	raw-border: 0
	raw-background: #d4ddef
	raw-border-radius: 0

global css .bench-chart meter::-webkit-meter-bar
	raw-background: #d4ddef
	raw-border: 0
	raw-height: 100%
	raw-border-radius: 0

global css .bench-chart meter::-webkit-meter-optimum-value
	raw-background: var(--accent)

global css .bench-chart meter::-moz-meter-bar
	raw-background: var(--accent)

global css .bench-subtitle
	raw-font-size: 1.5rem

global css .bench-list
	raw-margin-top: 1rem
	raw-border-top: 2px solid var(--text)

global css .bench-row
	raw-display: grid
	raw-grid-template-columns: 1.12fr 1fr 1.05fr
	raw-gap: 1.4rem
	raw-padding: 1.15rem 0
	raw-border-bottom: 1px solid var(--line)
	raw-align-items: center

global css .bench-work a,.bench-note a
	raw-font-size: .9rem

global css .bench-work h4
	raw-font-size: 1.05rem
	raw-line-height: 1.35
	raw-margin: .2rem 0 0

global css .bench-pair
	raw-display: grid
	raw-grid-template-columns: 1fr 1fr
	raw-gap: .6rem

global css .bench-pair dt
	raw-color: var(--muted)
	raw-font-size: .875rem

global css .bench-pair dd,.bench-chart strong
	raw-font-family: var(--mono)
	raw-font-variant-numeric: tabular-nums

global css .bench-pair dd
	raw-font-weight: 650
	raw-white-space: nowrap

global css .bench-note p
	raw-margin: 0
	raw-color: var(--muted)
	raw-font-size: .95rem

global css .bench-boot
	raw-max-width: 75ch

global css .bench-sources
	raw-display: flex
	raw-gap: .5rem 2rem
	raw-flex-wrap: wrap
	raw-font-size: .95rem

global css .bench-feature@media(max-width:48rem)
	raw-grid-template-columns: 1fr
	raw-gap: .75rem

global css .bench-row@media(max-width:48rem)
	raw-grid-template-columns: 1fr
	raw-gap: .75rem

global css .bench-pair@media(max-width:48rem)
	raw-max-width: 22rem
