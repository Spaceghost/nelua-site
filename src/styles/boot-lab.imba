# Only the Theseus and neboot pages load the boot lab theme.
global css .boot-lab
	--boot-accent: #9cb7ff
	--boot-line: #35435f

global css .boot-lab-label,.boot-lab-screenhead
	raw-font: 650 .72rem / 1.5 var(--mono)
	raw-letter-spacing: .105em
	raw-text-transform: uppercase

global css .boot-lab-nav,.boot-lab-source-links
	raw-display: flex
	raw-flex-wrap: wrap
	raw-align-items: center
	raw-gap: 12px 20px

global css .boot-lab-nav a,.boot-lab-live button
	raw-min-height: 44px
	raw-display: inline-flex
	raw-align-items: center

global css .boot-lab-figure
	raw-min-width: 0
	raw-margin: 0
	raw-align-self: center
	raw-padding: 10px
	raw-border-radius: 14px
	raw-background: #0e1521
	raw-border: 1px solid var(--boot-line)

global css .boot-lab-screenhead
	raw-color: var(--boot-accent)
	raw-padding: 0 1px 8px

global css .boot-lab-image
	raw-display: grid
	raw-place-items: center
	raw-margin: 0
	raw-background: #0b1119
	raw-border-radius: 6px
	raw-overflow: hidden

global css .boot-lab-image img
	raw-display: block
	raw-width: 100%
	raw-height: auto
	raw-aspect-ratio: auto

global css .boot-lab-pixels img
	raw-image-rendering: pixelated

global css .boot-lab-figure figcaption
	raw-padding: 9px 1px 0
	raw-font-size: .78rem
	raw-color: #c2cde1

global css .boot-lab-nav
	raw-min-height: 57px
	raw-padding-block: 12px
	raw-font-size: .9rem

global css .boot-lab-nav a
	raw-color: var(--text)

global css .boot-lab-live,.boot-lab-proof
	raw-margin-top: clamp(24px, 4vw, 42px)
	raw-padding: clamp(19px, 4vw, 38px)
	raw-border: 1px solid var(--line)
	raw-background: white
	raw-border-radius: 18px

global css .boot-lab-live
	raw-background: #f4f6fb

global css .boot-lab-proof
	raw-display: grid
	raw-grid-template-columns: minmax(0, 1.15fr) minmax(0, .85fr)
	raw-gap: 25px 40px

global css .boot-lab-label
	raw-margin: 0 0 9px
	raw-color: var(--muted)

global css .boot-lab-live .section,.boot-lab-proof .section
	raw-margin: 0
	raw-scroll-margin-top: calc(2rem + clamp(19px, 4vw, 38px))

global css .boot-lab-proof p@last-child,.boot-lab-live p@last-child
	raw-margin-bottom: 0

global css .boot-lab-notes
	raw-margin-top: 18px
	raw-padding-inline-start: 18px
	raw-border-inline-start: 2px solid var(--line)
	raw-color: var(--muted)

global css .boot-lab-notes h3
	raw-color: var(--text)
	raw-font-size: 1.14rem
	raw-letter-spacing: -.02em

global css .boot-lab-source-links
	raw-font-size: .9rem
	raw-gap: 7px 14px

global css .boot-lab-live #theseus-console
	raw-min-width: 0
	raw-max-width: 100%

global css .boot-lab-proof@media(max-width:730px)
	raw-grid-template-columns: minmax(0, 1fr)

global css .boot-lab-figure@media(max-width:730px)
	raw-width: min(100%, 32rem)

global css .boot-lab-nav@media(max-width:400px)
	raw-gap: 0 16px
