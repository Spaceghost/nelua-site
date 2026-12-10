global css .shootouts-page
	raw-padding-bottom: 5rem

global css .shootout-hero
	raw-position: relative
	raw-overflow: hidden
	raw-padding: clamp(2rem, 5vw, 4rem)
	raw-margin: 1rem 0 4rem
	raw-background: #101e40
	raw-color: #f7f9ff
	raw-border-radius: 1.4rem

global css .shootout-hero::after
	raw-content: ""
	raw-position: absolute
	raw-width: 35rem
	raw-height: 35rem
	raw-right: -12rem
	raw-top: -20rem
	raw-border: 5rem solid #365bc9
	raw-border-radius: 50%
	raw-opacity: .32
	raw-pointer-events: none

global css .shootout-hero .eyebrow
	raw-color: #a9c3ff

global css .shootout-hero h1
	raw-font-size: clamp(3.2rem, 8vw, 6rem)
	raw-letter-spacing: -.065em
	raw-max-width: 10ch

global css .shootout-lead
	raw-font-size: clamp(1.15rem, 2.4vw, 1.55rem)
	raw-max-width: 35ch
	raw-color: #e1e9ff

global css .shootout-stats
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 1.5rem 3.5rem
	raw-margin-top: 3rem
	raw-padding-top: 1.6rem
	raw-border-top: 1px solid #5670a8

global css .shootout-stats > div
	raw-display: flex
	raw-flex-direction: column

global css .shootout-stats strong
	raw-font-size: clamp(1.7rem, 3vw, 2.4rem)
	raw-line-height: 1.1
	raw-font-weight: 650
	raw-font-variant-numeric: tabular-nums

global css .shootout-stats strong span
	raw-color: #a9c3ff
	raw-font-size: .6em

global css .shootout-stats small,.shootout-hero-note
	raw-color: #c4d2f0

global css .shootout-hero-note
	raw-max-width: 72ch
	raw-margin-top: 2rem
	raw-font-size: .9rem

global css .shootout-section
	raw-margin-block: 4rem

global css .shootout-heading
	raw-display: flex
	raw-justify-content: space-between
	raw-align-items: end
	raw-gap: 1rem
	raw-border-bottom: 1px solid var(--line)
	raw-padding-bottom: 1rem

global css .shootout-heading h2,.shootout-method h2
	raw-font-size: clamp(2rem, 4vw, 3rem)

global css .shootout-heading p
	raw-max-width: 35rem
	raw-color: var(--muted)

global css .shootout-cards
	raw-display: grid
	raw-grid-template-columns: repeat(2, minmax(0, 1fr))
	raw-gap: 1.25rem
	raw-margin-top: 1.4rem

global css .shootout-card
	raw-padding: clamp(1.3rem, 3vw, 2rem)
	raw-border: 1px solid var(--line)
	raw-border-radius: 1rem
	raw-box-shadow: 0 14px 40px #172c5a0b

global css .shootout-card .eyebrow
	raw-color: var(--accent)

global css .shootout-card h3
	raw-font-size: clamp(1.4rem, 2.2vw, 1.9rem)
	raw-min-height: 2.3em

global css .shootout-verdict
	raw-color: var(--ok)
	raw-font-size: 1.1rem
	raw-margin-top: 1.3rem

global css .shootout-verdict strong
	raw-font-weight: 700

global css .shootout-verdict span
	raw-font-weight: 500

global css .shootout-bars
	raw-margin-top: 1.4rem

global css .shootout-bar
	raw-margin-block: 1.1rem

global css .shootout-bar-label
	raw-display: flex
	raw-justify-content: space-between
	raw-gap: .5rem
	raw-font-size: .95rem

global css .shootout-bar-label strong
	raw-font-family: var(--mono)
	raw-white-space: nowrap

global css .shootout-bar meter
	raw-display: block
	raw-width: 100%
	raw-height: 1.1rem
	raw-margin-top: .35rem
	raw-appearance: none
	raw-background: transparent

global css .shootout-bar meter::-webkit-meter-bar
	raw-background: #e7ecf5
	raw-border: 0
	raw-border-radius: .3rem

global css .shootout-bar meter::-webkit-meter-optimum-value
	raw-background: #315ad0
	raw-border-radius: .3rem

global css .shootout-bar.outside meter::-webkit-meter-optimum-value
	raw-background: #d9813b

global css .shootout-bar meter::-moz-meter-bar
	raw-background: #315ad0
	raw-border-radius: .3rem

global css .shootout-bar.outside meter::-moz-meter-bar
	raw-background: #d9813b

global css .shootout-range
	raw-font-size: .83rem
	raw-color: var(--muted)
	raw-min-height: 3em

global css .shootout-files
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: .5rem 1rem
	raw-margin-top: 1.3rem
	raw-padding-top: 1rem
	raw-border-top: 1px solid var(--line)
	raw-font-size: .88rem

global css .shootout-queue
	raw-display: grid
	raw-grid-template-columns: repeat(3, minmax(0, 1fr))
	raw-gap: .8rem
	raw-margin-top: 1.4rem

global css .shootout-queue article
	raw-display: flex
	raw-flex-direction: column
	raw-justify-content: space-between
	raw-padding: 1.2rem
	raw-background: var(--quiet)
	raw-border-radius: .7rem

global css .shootout-queue-project
	raw-color: var(--accent)
	raw-font-size: .78rem
	raw-font-weight: 700
	raw-text-transform: uppercase
	raw-letter-spacing: .08em

global css .shootout-queue-scope
	raw-color: var(--muted)
	raw-font-weight: 450

global css .shootout-queue h3
	raw-font-size: 1.15rem
	raw-margin-top: .65rem

global css .shootout-queue p
	raw-color: var(--muted)
	raw-font-size: .9rem

global css .shootout-pending
	raw-align-self: start
	raw-color: var(--warn)
	raw-background: #fff5e1
	raw-border-radius: 1rem
	raw-padding: .2rem .7rem
	raw-font-size: .78rem

global css .shootout-method
	raw-padding: clamp(1.5rem, 4vw, 3rem)
	raw-background: var(--accent-light)
	raw-border-radius: 1rem

global css .shootout-method p
	raw-max-width: 75ch

global css .shootout-cards@media(max-width:48rem)
	raw-grid-template-columns: 1fr

global css .shootout-queue@media(max-width:48rem)
	raw-grid-template-columns: 1fr

global css .shootout-card h3@media(max-width:48rem)
	raw-min-height: 0
