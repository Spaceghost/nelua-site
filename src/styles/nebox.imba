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
