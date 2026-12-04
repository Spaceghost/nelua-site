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

global css .ng-hero
	raw-display: grid
	raw-grid-template-columns: 1fr minmax(0, .88fr)
	raw-align-items: center
	raw-gap: clamp(30px, 6vw, 76px)
	raw-padding-block: clamp(28px, 5vw, 64px) clamp(42px, 6vw, 80px)

global css .ng-crumb
	raw-display: flex
	raw-align-items: center
	raw-gap: .65rem
	raw-margin: 0 0 1.25rem
	raw-color: var(--muted)
	raw-font: .875rem / 1.4 var(--mono)

global css .ng-crumb span
	raw-color: var(--line)

global css .ng-crumb a
	raw-color: inherit

global css .ng-hero h1
	raw-color: var(--accent)
	raw-font-size: clamp(4.6rem, 9vw, 8.1rem)
	raw-line-height: .94
	raw-letter-spacing: -.075em
	raw-font-weight: 640

global css .ng-intro
	raw-margin: 1.2rem 0 .5rem
	raw-font-size: clamp(1.35rem, 2.4vw, 1.85rem)
	raw-letter-spacing: -.035em

global css .ng-deck
	raw-color: var(--muted)
	raw-max-width: 49ch
	raw-margin: 0

global css .ng-actions,.ng-links
	raw-display: flex
	raw-align-items: center
	raw-flex-wrap: wrap
	raw-gap: .65rem 1.35rem

global css .ng-actions
	raw-margin-top: 1.65rem

global css .ng-actions a,.ng-links a
	raw-text-underline-offset: .28em

global css .ng-terminal
	raw-min-width: 0
	raw-margin: 0
	raw-color: var(--text)
	raw-background: var(--quiet)
	raw-border: 1px solid var(--line)
	raw-border-radius: .4rem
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

global css .ng-terminal pre
	raw-margin: 0
	raw-border: 0
	raw-background: transparent
	raw-color: inherit
	raw-padding: clamp(24px, 3vw, 40px) clamp(16px, 2.4vw, 29px)
	raw-line-height: 1.65

global css .ng-terminal pre code
	raw-background: transparent
	raw-padding: 0
	raw-color: inherit
	raw-font-size: clamp(.83rem, 1.3vw, 1rem)

global css .ng-command
	raw-color: var(--text)

global css .ng-output
	raw-color: var(--ok)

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

global css .ng-meter-panel
	raw-display: grid
	raw-grid-template-columns: minmax(0, .9fr) minmax(0, 1.1fr)
	raw-align-items: center
	raw-gap: 1.7rem clamp(25px, 5vw, 65px)
	raw-margin-top: 1.6rem
	raw-padding: clamp(22px, 3.8vw, 42px)
	raw-background: var(--accent-light)
	raw-border-block: 1px solid var(--line)

global css .ng-reading p
	raw-margin: .45rem 0 0
	raw-color: var(--muted)

global css .ng-number
	raw-display: flex
	raw-align-items: baseline
	raw-gap: .65rem
	raw-font-variant-numeric: tabular-nums
	raw-line-height: 1

global css .ng-number strong
	raw-color: var(--accent)
	raw-font-size: clamp(3.5rem, 6vw, 5.4rem)
	raw-font-weight: 600
	raw-letter-spacing: -.08em

global css .ng-number span
	raw-color: var(--muted)
	raw-font: 500 clamp(1.4rem, 2.6vw, 2.1rem) / 1.1 var(--mono)
	raw-letter-spacing: -.06em

global css .ng-breakdown meter
	raw-display: block
	raw-width: 100%
	raw-height: .8rem
	raw-border: 0
	raw-border-radius: 0
	raw-appearance: none
	raw-background: var(--line)

global css .ng-breakdown meter::-webkit-meter-bar
	raw-height: .8rem
	raw-border: 0
	raw-border-radius: 0
	raw-background: var(--line)

global css .ng-breakdown meter::-webkit-meter-optimum-value
	raw-background: var(--accent)

global css .ng-breakdown meter::-moz-meter-bar
	raw-background: var(--accent)

global css .ng-breakdown dl
	raw-display: grid
	raw-grid-template-columns: repeat(3, minmax(0, 1fr))
	raw-gap: .8rem
	raw-margin: 1rem 0 0

global css .ng-breakdown dl div
	raw-display: flex
	raw-flex-direction: column-reverse

global css .ng-breakdown dt
	raw-color: var(--muted)
	raw-font-size: .9rem

global css .ng-breakdown dd
	raw-margin: 0
	raw-font: 600 clamp(1.35rem, 2.2vw, 1.75rem) / 1.3 var(--mono)
	raw-letter-spacing: -.035em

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

global css .ng-hero@media(max-width:700px)
	raw-grid-template-columns: minmax(0, 1fr)

global css .ng-meter-panel@media(max-width:700px)
	raw-grid-template-columns: minmax(0, 1fr)

global css .ng-build@media(max-width:700px)
	raw-grid-template-columns: minmax(0, 1fr)

global css .ng-footnotes@media(max-width:700px)
	raw-grid-template-columns: minmax(0, 1fr)

global css .ng-hero@media(max-width:700px)
	raw-gap: 1.8rem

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

global css .ng-meter-panel@media(max-width:400px)
	raw-padding-inline: 16px
