global css .life-lab
	raw-align-items: start

global css .life-lab section
	raw-min-width: 0

global css #life-board
	raw-display: block
	raw-width: min(100%, 24rem)
	raw-height: auto
	raw-image-rendering: pixelated

global css .life-lab summary
	raw-cursor: pointer
	raw-padding-block: .4rem

global css .life-lab pre
	raw-max-height: 28rem

global css .life-readout
	raw-display: flex
	raw-gap: 1rem
	raw-font-variant-numeric: tabular-nums

global css .life-settings
	raw-display: flex
	raw-flex-wrap: wrap
	raw-align-items: end
	raw-gap: .75rem
	raw-margin-top: 1rem

global css #life-reroll[hidden]
	raw-display: none

global css .life-settings label
	raw-display: block
	raw-margin: 0 0 .25rem
	raw-font-weight: 600

global css .life-settings select
	raw-max-width: 100%
	raw-padding: .35rem
	raw-font: inherit

global css .life-rule
	raw-padding: clamp(16px, 3vw, 28px)
	raw-border-radius: 20px
	raw-background: #edf4ff
	raw-color: #142d53
	raw-margin-bottom: 2rem

global css .life-rule h2
	raw-margin-top: .5rem

global css #life-answer
	raw-display: block
	raw-margin-top: 1rem
	raw-padding: .9rem 1rem
	raw-background: #172339
	raw-color: #a5e2cc
	raw-border-radius: .6rem
	raw-font: 600 1rem/1.5 monospace
	raw-overflow-wrap: anywhere

global css .life-check
	raw-border-top: 1px solid #ccd8eb
	raw-margin-top: 2rem

global css #life-verdict
	raw-font-variant-numeric: tabular-nums
	raw-overflow-wrap: anywhere

global css .life-pick
	raw-display: grid
	raw-gap: .4rem
	raw-margin-bottom: 1rem
	raw-font-weight: 600
	raw-max-width: 24rem

global css .life-pick select
	raw-font: inherit
	raw-min-width: 0
	raw-border: 1px solid #9fb5d6
	raw-padding: .65rem
	raw-border-radius: .6rem
	raw-background: white
	raw-color: #17365f

global css #life-table
	raw-display: grid
	raw-grid-template-columns: 3.5rem repeat(9, minmax(0,1fr))
	raw-align-items: center
	raw-gap: clamp(2px, .4vw, 6px)
	raw-margin: 1.25rem 0
	raw-font-size: .9rem

global css #life-table button
	raw-background: white
	raw-color: #213c60
	raw-border-radius: .4rem
	raw-border: 1px solid #adbed9
	raw-font: inherit
	raw-padding: .55rem 0
	raw-cursor: pointer

global css #life-table button[data-output="1"]
	raw-background: #08634f
	raw-border-color: #08634f
	raw-color: white
	raw-font-weight: bold

global css #life-table button[aria-pressed="true"]
	raw-outline: 2px solid #244bea
	raw-outline-offset: 1px

global css #life-table button@focus-visible
	raw-outline: 3px solid #893f09
	raw-outline-offset: 1px

global css #life-table@media(max-width:30rem)
	raw-grid-template-columns: repeat(9, minmax(0,1fr))

global css #life-table strong@media(max-width:30rem)
	raw-grid-column: 1 / -1
	raw-margin-top: .4rem

global css .life-check
	raw-padding-top: 1rem
