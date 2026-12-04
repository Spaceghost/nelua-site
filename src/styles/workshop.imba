global css .workbench > section@not(.hero)
	raw-border-top: 1px solid var(--line)
	raw-padding: clamp(1.5rem,4vw,3rem) 0

global css .workbench h2
	raw-font-size: clamp(1.6rem,3vw,2.4rem)

global css .workbench p
	raw-max-width: 70ch

global css .workbench fieldset
	raw-border: 0
	raw-background: var(--quiet)
	raw-margin: 1.25rem 0
	raw-padding: 1rem
	raw-display: flex
	raw-flex-wrap: wrap
	raw-align-items: center
	raw-gap: .8rem

global css .workbench legend
	raw-padding: 0 .25rem
	raw-font-weight: 600

global css .workbench *@is(select,input,button)
	raw-font: inherit
	raw-padding: .35rem .65rem

global css .workbench input
	raw-max-width: 9rem

global css .workbench button,.workbench summary
	raw-cursor: pointer

global css .workbench .readout,.workbench .console
	raw-background: #172339
	raw-color: #a5e2cc
	raw-padding: 1rem

global css .workbench .readout span
	raw-display: block
	raw-color: #c1cde0
	raw-font-size: .9rem

global css .workbench .readout output
	raw-font: 1.6rem / 1.6 var(--mono)

global css .workbench progress
	raw-width: min(100%,32rem)
	raw-accent-color: var(--accent)

global css .workbench article
	raw-min-width: 0

global css .workbench .hero
	raw-display: grid
	raw-justify-items: start
	raw-gap: .75rem

global css .workbench .hero .tagline
	raw-margin-block: 0

global css .workshop-jump
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: .5rem

global css .workshop-jump a
	raw-border: 1px solid var(--line)
	raw-border-radius: 2rem
	raw-padding: .3rem .9rem
	raw-text-decoration: none

global css .workshop-jump a@is(@hover,@focus-visible)
	raw-background: var(--accent-light)

global css .workbench fieldset
	raw-border-radius: .65rem

global css .workbench .readout,.workbench .console
	raw-border-radius: .5rem

global css .workbench select,.workbench input
	raw-background: white
	raw-color: var(--text)
	raw-border: 1px solid #8292aa
	raw-border-radius: .3rem

global css .workbench fieldset label
	raw-display: inline-flex
	raw-align-items: center
	raw-gap: .4rem

global css .workbench #usage
	raw-font: .95rem var(--mono)

global css .workbench .source-pair
	raw-display: grid
	raw-grid-template-columns: repeat(auto-fit, minmax(min(100%, 24rem), 1fr))
	raw-gap: 1rem

global css .workbench .source-pair > div
	raw-min-width: 0

global css .workbench .source-pair pre
	raw-overflow-x: auto
