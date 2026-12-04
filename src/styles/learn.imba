global css .learn .learn-origin
	raw-max-width: 70ch
	raw-color: var(--muted)

global css .learn .learn-grid
	raw-row-gap: 16px

global css .learn .learn-grid h3
	raw-margin-bottom: 6px

global css .learn .learn-grid p
	raw-margin: 0 0 8px

global css .learn-heading
	raw-padding: 24px 0 36px

global css .learn-heading h1
	raw-margin: 0 0 12px

global css .learn-links
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 8px 16px
	raw-padding: 10px 0 14px
	raw-border-bottom: 1px solid var(--line)

global css .learn-links [aria-current="page"]
	raw-font-weight: 700

global css .learn-search
	raw-border: 1px solid var(--line)
	raw-background: var(--quiet)
	raw-padding: clamp(16px, 3vw, 26px)

global css .learn-search h2
	raw-margin: 0 0 12px

global css .learn-search label
	raw-display: block
	raw-margin-bottom: 6px

global css .learn-search form div
	raw-display: flex
	raw-gap: 8px
	raw-align-items: stretch
	raw-max-width: 42rem

global css .learn-search input
	raw-min-width: 0
	raw-flex: 1
	raw-border: 1px solid var(--line)
	raw-padding: 10px 12px
	raw-font: inherit
	raw-color: var(--text)
	raw-background: var(--paper)

global css .learn-search .button
	raw-font: inherit
	raw-cursor: pointer

global css #learn-status@empty,#learn-results@empty
	raw-display: none

global css #learn-results
	raw-padding-left: 1.3rem
	raw-margin: 10px 0 0

global css #learn-results li
	raw-padding: 5px 0

global css #learn-results span
	raw-display: block
	raw-color: var(--muted)
	raw-font-size: .88rem

global css .learn .guide-article h3.section
	raw-margin-top: 24px
	raw-padding: 0
	raw-border: 0

global css .learn .guide-article pre .code-keyword
	raw-color: #2743a7
	raw-font-weight: 600

global css .learn .guide-article pre .code-literal
	raw-color: #215f4a

global css .learn .guide-toc ol@media(max-width:900px)
	raw-max-height: 10rem
	raw-overflow-y: auto
