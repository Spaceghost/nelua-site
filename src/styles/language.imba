global css .language-hero
	raw-display: grid
	raw-grid-template-columns: .9fr 1.15fr
	raw-align-items: center
	raw-gap: clamp(1.5rem, 5vw, 4rem)
	raw-padding-block: clamp(2.5rem, 6vw, 5rem)

global css .language-hero h1
	raw-font-size: clamp(4rem, 8vw, 7rem)
	raw-line-height: 1
	raw-color: var(--accent)

global css .language-lead
	raw-margin: .45em 0
	raw-font-size: clamp(1.7rem, 3.1vw, 2.8rem)
	raw-line-height: 1.12
	raw-letter-spacing: -.045em
	raw-font-weight: 560

global css .language-hero .actions
	raw-align-items: center

global css .language-example
	raw-margin: 0
	raw-background: #172339
	raw-color: #eff4ff
	raw-border-radius: .6rem
	raw-overflow: hidden

global css .language-example figcaption,.example-output
	raw-padding: .65rem 1rem
	raw-font: .9rem / 1.55 var(--mono)

global css .language-example figcaption
	raw-border-bottom: 1px solid #405070

global css .language-example a
	raw-color: #b4cbff

global css .language-example pre
	raw-margin: 0
	raw-padding: 1rem
	raw-color: inherit
	raw-border: 0
	raw-background: transparent

global css .language-example pre code
	raw-font-size: .9rem

global css .example-output
	raw-background: #22324d
	raw-display: flex
	raw-gap: 1rem

global css .example-output span
	raw-color: #c1cde0

global css .example-output samp
	raw-white-space: pre

global css .run-example
	raw-color: var(--muted)
	raw-font-size: .92rem

global css .language-tour
	raw-display: grid
	raw-grid-template-columns: repeat(2,minmax(0,1fr))
	raw-gap: 2rem

global css .language-tour article,.language-hero > div
	raw-min-width: 0

global css .language-tour article
	raw-display: flex
	raw-flex-direction: column

global css .language-tour figure
	raw-margin-top: auto

global css .language-hero@media(max-width:52rem)
	raw-grid-template-columns: minmax(0,1fr)

global css .language-tour@media(max-width:52rem)
	raw-grid-template-columns: minmax(0,1fr)

global css .language-example .code-keyword
	raw-color: #a8c4ff

global css .language-example .code-literal
	raw-color: #a5e2cc

global css .language-example pre@media(max-width:32rem)
	raw-white-space: pre-wrap
	raw-overflow-wrap: anywhere

global css .language-hero .example-output
	raw-flex-wrap: wrap
	raw-gap: .25rem 1rem

global css .language-hero .example-output samp
	raw-white-space: normal

global css .source-browser
	raw-min-width: 0
	raw-color: #eff4ff
	raw-background: #172339
	raw-border-radius: .65rem
	raw-overflow: hidden

global css .source-tabs
	raw-display: flex
	raw-flex-wrap: nowrap
	raw-overflow-x: auto
	raw-background: #101b2d
	raw-border-bottom: 1px solid #405070

global css .source-tabs button
	raw-flex: 0 0 auto
	raw-white-space: nowrap
	raw-appearance: none
	raw-padding: .7rem .65rem
	raw-color: #c1cde0
	raw-background: transparent
	raw-border: 0
	raw-border-top: 3px solid transparent
	raw-cursor: pointer
	raw-font: .875rem / 1.4 var(--mono)

global css .source-tabs button[aria-selected="true"]
	raw-background: #263854
	raw-color: white
	raw-border-top-color: #9ebcff

global css .source-browser *@focus-visible
	raw-outline: 2px solid #b4cbff
	raw-outline-offset: -3px

global css .source-file
	raw-border-radius: 0

global css .source-file header
	raw-padding: 1.1rem 1rem .3rem

global css .source-file header span
	raw-color: #b4cbff
	raw-font: .88rem var(--mono)

global css .source-file h2
	raw-margin: .4rem 0 0
	raw-font-size: 1.4rem

global css .source-file pre
	raw-background: #101b2d
	raw-margin: .8rem 0

global css .source-file p
	raw-margin: .8rem 1rem
	raw-color: #e4ebf5

global css .file-origin
	raw-display: inline-block
	raw-margin: .65rem 1rem 1rem
	raw-font-size: .9rem

global css .opcode-inspector,.generated-c
	raw-background: #22324d
	raw-margin: 1rem 0 0
	raw-padding: .85rem 1rem

global css .opcode-inspector select
	raw-margin-left: .7rem
	raw-font: inherit

global css .opcode-inspector output
	raw-display: block
	raw-margin-top: .5rem
	raw-color: #a5e2cc
	raw-font: .9rem / 1.5 var(--mono)
	raw-overflow-wrap: anywhere

global css .generated-c summary
	raw-cursor: pointer

global css .source-file .generated-c p
	raw-margin: .6rem 0

global css .generated-c pre
	raw-margin-bottom: 0
