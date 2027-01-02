# Loaded only on project and guide pages. Match the Nelibc page and
# the shared navigation without changing the editor or its embedded labs.
global css @root
	--body: "DM Sans", system-ui, sans-serif
	--paper: #fafbfe
	--text: #101d38
	--muted: #50617b
	--accent: #204be0
	--blue: #2c59f5
	--quiet: #f1f5fc
	--line: #dae1ee
	--ok: #08715f
	--bad: #ac4126
	--gutter: clamp(20px, 6vw, 96px)
	--inset: clamp(20px, 3vw, 36px)

global css body
	raw-background: radial-gradient(ellipse 55% 720px at 77% 100px, #e8efff, transparent 87%), linear-gradient(white, var(--paper) 960px)
	raw-letter-spacing: -.012em

global css .wrap
	raw-width: min(1180px, 100% - 2 * var(--gutter))
	raw-padding: 0

global css h1,h2,h3
	raw-font-weight: 650

global css a
	raw-text-decoration-color: #b1c2fc

global css a@hover
	raw-text-decoration-color: currentColor

global css .project-hero,.project-chapter
	raw-display: grid
	raw-grid-template-columns: minmax(0, 53fr) minmax(0, 47fr)
	raw-align-items: center
	raw-padding-block: clamp(32px, 3.4vw, 52px) clamp(34px, 3.5vw, 54px)

global css .project-copy
	raw-min-width: 0

global css .project-art
	raw-display: block
	raw-width: 100%
	raw-height: auto
	raw-margin-block: -14px

global css .project-kicker
	raw-display: flex
	raw-align-items: center
	raw-gap: 10px
	raw-color: var(--accent)
	raw-margin: 0 0 15px
	raw-font: 650 .76rem / 1.4 var(--mono)
	raw-letter-spacing: .09em
	raw-text-transform: uppercase

global css .project-kicker span
	raw-width: 8px
	raw-height: 8px
	raw-border-radius: 50%
	raw-margin-inline: 4px
	raw-background: var(--blue)
	raw-box-shadow: 0 0 0 4px #e2ebff

global css .project-copy h1
	raw-font-size: clamp(2.35rem, 5.65vw, 4.88rem)
	raw-line-height: 1.025
	raw-letter-spacing: -.07em

global css .project-copy h1 span
	raw-display: block
	raw-color: var(--blue)

global css .project-copy .project-summary
	raw-color: #465770
	raw-font-size: clamp(1.06rem, 1.52vw, 1.25rem)
	raw-line-height: 1.55
	raw-max-width: 27em
	raw-text-wrap: pretty
	raw-margin-block: 20px 28px

global css .project-actions,.project-actions a
	raw-display: flex
	raw-align-items: center
	raw-gap: 14px

global css .project-actions
	raw-flex-wrap: wrap

global css .project-actions a
	raw-justify-content: center
	raw-gap: 10px
	raw-padding: 12px 22px
	raw-font-size: 1rem
	raw-font-weight: 650
	raw-line-height: 1.625
	raw-color: var(--text)
	raw-background: white
	raw-border: 1px solid #cad4e6
	raw-border-radius: 10px
	raw-text-decoration: none
	raw-box-shadow: 0 2px 4px #152d6409

global css .project-actions a@hover
	raw-color: var(--accent)
	raw-border-color: #93aeff

global css .project-actions .project-start
	raw-background: var(--blue)
	raw-color: white
	raw-border-color: #234eed
	raw-box-shadow: 0 4px 10px #2857f52b

global css .project-actions .project-start@hover
	raw-color: white
	raw-background: #1845db
	raw-border-color: #1845db

# The workload selector uses the adjacent radio for selection and focus.
global css .project-panel
	raw-padding: 26px var(--inset) 20px
	raw-background: white
	raw-border: 1px solid #d0ddfa
	raw-border-radius: 20px
	raw-box-shadow: 0 10px 40px #152d6408

global css .project-switch,.project-panel-heading,.project-method
	raw-display: flex
	raw-align-items: center
	raw-flex-wrap: wrap

global css .project-switch
	raw-gap: 6px 4px

global css .project-panel-heading
	raw-gap: 6px 16px
	raw-margin-right: auto

global css .project-panel-heading h2
	raw-margin: 0
	raw-font-size: 1.5rem
	raw-line-height: 1.3

global css .project-panel-heading span
	raw-color: var(--muted)
	raw-font-size: .9rem
	raw-padding-left: 16px
	raw-border-left: 1px solid var(--line)

global css .project-radio
	raw-position: absolute
	raw-width: 1px
	raw-height: 1px
	raw-clip-path: inset(50%)
	raw-overflow: hidden
	raw-white-space: nowrap

global css .project-switch label
	raw-color: var(--muted)
	raw-font-size: .91rem
	raw-font-weight: 600
	raw-cursor: pointer
	raw-padding: 6px 13px
	raw-border: 1px solid transparent
	raw-border-radius: 8px

global css .project-switch label@hover
	raw-color: var(--accent)
	raw-background: var(--quiet)

global css .project-radio@focus-visible + label
	raw-outline: 2px solid var(--accent)
	raw-outline-offset: 3px

global css .project-radio@checked + label
	raw-background: #eaf0ff
	raw-color: #1745de
	raw-border-color: #c4d6ff

global css .project-result
	raw-display: none
	raw-order: 1
	raw-flex: 0 0 100%
	raw-min-width: 0

global css .project-radio@checked + label + .project-result
	raw-display: block

global css .project-reading
	raw-display: grid
	raw-grid-template-columns: minmax(0, 1fr) minmax(0, 2.15fr)
	raw-align-items: center
	raw-gap: clamp(24px, 3vw, 44px)
	raw-padding-block: 24px 26px

global css .project-reading .project-measure
	raw-margin: 0
	raw-font-size: clamp(3.3rem, 5.65vw, 4.88rem)
	raw-letter-spacing: -.075em
	raw-line-height: 1.02
	raw-font-weight: 650
	raw-color: var(--text)
	raw-white-space: nowrap

global css .project-measure span
	raw-font-size: .55em
	raw-letter-spacing: -.055em
	raw-color: var(--blue)

global css .project-reading .project-caption
	raw-font-size: 1rem
	raw-color: #3b4e70
	raw-margin: 11px 0 0
	raw-max-width: 34ch
	raw-line-height: 1.45
	raw-text-wrap: pretty

global css .project-plot
	raw-width: 100%
	raw-font-variant-numeric: tabular-nums

global css .project-plot th,.project-plot td
	raw-border: 0
	raw-padding: 8px 0
	raw-vertical-align: middle
	raw-color: #334567
	raw-line-height: 1.35
	raw-font-size: .94rem

global css .project-plot th
	raw-font-family: var(--body)
	raw-font-weight: 580
	raw-text-transform: none
	raw-letter-spacing: -.01em
	raw-white-space: nowrap

global css .project-plot td[aria-hidden]
	raw-width: 100%
	raw-padding-inline: clamp(12px, 2vw, 26px)

global css .project-plot svg
	raw-display: block
	raw-width: 100%
	raw-min-width: 36px

global css .project-plot td@last-child
	raw-text-align: right
	raw-font-weight: 640
	raw-white-space: nowrap

global css .project-plot tr@first-child th,.project-plot tr@first-child td
	raw-color: var(--accent)

global css .project-cells svg
	raw-display: block
	raw-width: 100%
	raw-height: auto

global css .project-cells p
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 4px 20px
	raw-margin: 10px 0 0
	raw-font-size: .88rem
	raw-font-weight: 550

global css .project-cells span::before
	raw-content: ""
	raw-display: inline-block
	raw-width: 11px
	raw-height: 11px
	raw-margin-right: 8px
	raw-border-radius: 3px
	raw-background: #315efa

global css .project-cells span@last-child::before
	raw-background: #d5e0f3

global css .project-method
	raw-gap: 8px 20px
	raw-padding-top: 16px
	raw-border-top: 1px solid var(--line)
	raw-font-size: .905rem

global css .project-method p
	raw-flex: 1 1 450px
	raw-color: var(--muted)
	raw-margin: 0

global css .project-method a,.project-back
	raw-text-decoration: none
	raw-font-weight: 630

global css .project-method a@hover,.project-back@hover
	raw-text-decoration: underline

# Guide pages keep the section anchors, tables and code samples below
# the short overview. Cap line lengths without constraining data tables.
global css .project-choices
	raw-margin-block: clamp(44px, 6vw, 78px)

global css .project-choices h2
	raw-font-size: clamp(1.9rem, 3.5vw, 3rem)
	raw-letter-spacing: -.055em
	raw-margin: 0 0 24px

global css .project-paths
	raw-display: grid
	raw-grid-template-columns: repeat(3, minmax(0, 1fr))
	raw-gap: 20px

global css .project-paths a
	raw-padding: clamp(20px, 2vw, 28px)
	raw-color: var(--text)
	raw-background: white
	raw-border: 1px solid var(--line)
	raw-border-radius: 16px
	raw-font-weight: 400
	raw-text-decoration: none

global css .project-paths a@hover
	raw-border-color: #94b1ff
	raw-box-shadow: 0 6px 16px #172d600a

global css .project-paths h3
	raw-display: flex
	raw-justify-content: space-between
	raw-align-items: baseline
	raw-gap: 12px
	raw-font-size: 1.28rem
	raw-line-height: 1.22

global css .project-paths svg
	raw-flex: none
	raw-align-self: flex-start
	raw-margin-top: 3px
	raw-color: var(--blue)

global css .project-paths p
	raw-margin: 10px 0 0
	raw-color: var(--muted)
	raw-line-height: 1.58
	raw-text-wrap: pretty

global css .project-chapter
	raw-grid-template-columns: minmax(0, 62fr) minmax(0, 38fr)
	raw-padding-block: 42px 28px

global css .project-chapter h1
	raw-margin-top: 18px
	raw-font-size: clamp(2.3rem, 5vw, 4.35rem)

global css .project-chapter .project-summary
	raw-max-width: 32em
	raw-margin-bottom: 0

global css .chapter-links
	raw-border-top: 1px solid var(--line)
	raw-border-bottom: 1px solid var(--line)
	raw-padding-block: 12px
	raw-margin-bottom: 36px

global css .chapter-links .meta
	raw-display: flex
	raw-gap: 8px 22px
	raw-flex-wrap: wrap

global css main p,main li,main dd
	raw-overflow-wrap: anywhere

global css .page-content > p,.page-details > p,.boot-lab > p,.guide-article p
	raw-font-size: 1.055rem
	raw-max-width: 81ch
	raw-color: #354664
	raw-line-height: 1.73

global css .page-details > .stats,.page-details > .upstream-links,.boot-lab > .upstream-links,.page-content > .upstream-links
	raw-font-size: .93rem
	raw-max-width: none
	raw-gap: 10px 22px

global css .page-details > .stats
	raw-font-family: var(--body)
	raw-padding-block: 12px
	raw-border-block: 1px solid var(--line)

global css .page-content > .section,.page-details > .section,.boot-lab > .section
	raw-margin: clamp(42px, 5vw, 68px) 0 16px
	raw-padding-top: clamp(28px, 3vw, 36px)
	raw-border-top: 1px solid var(--line)
	raw-font-size: clamp(1.8rem, 3.25vw, 2.7rem)
	raw-letter-spacing: -.055em

global css .page-content > h3,.page-details > h3
	raw-font-size: 1.45rem
	raw-margin-block: 28px 8px

global css .page-content .grid
	raw-grid-template-columns: repeat(2, minmax(0, 1fr))
	raw-gap: 22px
	raw-margin-top: 28px

global css .page-content .card
	raw-padding: clamp(17px, 2vw, 26px)
	raw-background: white
	raw-border: 1px solid var(--line)
	raw-border-radius: 16px
	raw-color: #354664
	raw-gap: 12px

global css .page-content .card h3
	raw-color: var(--text)
	raw-font-size: 1.4rem

global css .page-content .card .meta
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 8px 14px
	raw-margin-top: auto

global css main code
	raw-border-radius: 4px
	raw-color: var(--text)
	raw-overflow-wrap: anywhere

global css .page-content pre,.boot-lab pre,.ng-section pre
	raw-padding: clamp(16px, 2vw, 24px)
	raw-border: 1px solid #24365a
	raw-border-radius: 13px
	raw-background: #111e39
	raw-color: #e4efff
	raw-line-height: 1.7
	raw-max-width: 100%
	raw-font-size: .88rem
	raw-tab-size: 4

global css main pre code
	raw-color: inherit
	raw-background: transparent
	raw-font-size: inherit

global css .page-content .card pre
	raw-font-size: .825rem
	raw-padding: 15px 17px
	raw-margin-block: 4px

global css .project-snippet
	raw-min-width: 0
	raw-max-width: 100%
	raw-margin-block: 18px
	raw-border-radius: 13px
	raw-background: #111e39
	raw-color: #e4efff

global css .card .project-snippet
	raw-margin-block: 4px 8px

global css .snippet-bar
	raw-display: flex
	raw-justify-content: space-between
	raw-gap: 10px
	raw-align-items: center
	raw-min-height: 46px
	raw-padding: 7px 16px
	raw-border-bottom: 1px solid #354664
	raw-color: #b7cafa
	raw-font: 600 .82rem / 1.5 var(--mono)

global css .snippet-copy
	raw-background: #233458
	raw-border: 1px solid #647a9f
	raw-color: white
	raw-padding: 4px 12px
	raw-border-radius: 6px
	raw-font: 600 .83rem / 1.45 var(--body)
	raw-cursor: pointer

global css .snippet-copy@hover,.shell-example button@hover
	raw-background: #345281

global css .snippet-copy@focus-visible
	raw-outline-color: white

global css main .project-snippet pre
	raw-margin: 0
	raw-border: none
	raw-border-radius: 0 0 13px 13px
	raw-padding: 16px 18px 19px

global css main pre code#agent-instructions
	raw-white-space: pre-wrap
	raw-overflow-wrap: anywhere

global css main pre@focus-visible
	raw-outline-offset: -3px
	raw-outline-color: #a7c6ff

global css main .table-wrap
	raw-background: white
	raw-border: 1px solid var(--line)
	raw-border-radius: 14px
	raw-margin-block: 22px

global css .table-wrap th,.table-wrap td
	raw-font: 400 .94rem / 1.55 var(--body)
	raw-letter-spacing: -.01em
	raw-padding: 12px 16px
	raw-text-transform: none
	raw-font-variant-numeric: tabular-nums

global css .table-wrap th
	raw-color: var(--text)
	raw-font-weight: 600

global css .table-wrap thead th,.table-wrap caption
	raw-color: #34496c
	raw-background: var(--quiet)
	raw-font-size: .9rem

global css .table-wrap td.num
	raw-white-space: nowrap

global css .table-wrap tbody tr@last-child > *
	raw-border: 0

global css .table-wrap tbody tr@hover
	raw-background: #f6f9ff

global css main details
	raw-padding: 16px 20px
	raw-background: white
	raw-border-radius: 12px
	raw-overflow-wrap: anywhere

global css main summary@hover
	raw-color: var(--accent)

global css main .button
	raw-border-radius: 9px

global css .shell-example
	raw-margin: 20px 0
	raw-max-width: 760px
	raw-color: #e4efff
	raw-background: #111e39
	raw-border-radius: 14px
	raw-overflow: hidden

global css .shell-example figcaption
	raw-display: flex
	raw-justify-content: space-between
	raw-align-items: center
	raw-padding: 12px 20px
	raw-border-bottom: 1px solid #38496c
	raw-font-size: .9rem

global css .shell-example button
	raw-border: 1px solid #7588af
	raw-border-radius: 6px
	raw-padding: 5px 12px
	raw-background: #243a67
	raw-font: inherit
	raw-color: white
	raw-cursor: pointer

global css .shell-example button@focus-visible
	raw-outline-color: white

global css #screen
	raw-min-height: 13rem
	raw-padding: 18px 20px
	raw-font: .96rem / 2.2 var(--mono)

global css #screen p
	raw-margin: 0

global css #screen span
	raw-color: #a6c6ff

global css #screen kbd
	raw-margin-right: .7em
	raw-padding: .2em .5em
	raw-background: #2a4271
	raw-border: 1px solid #57698b
	raw-border-radius: 5px
	raw-font-size: .8em

global css #screen kbd@last-child
	raw-margin-inline: .5em .7em

global css .keys
	raw-display: grid
	raw-grid-template-columns: minmax(175px, 1fr) minmax(0, 2fr)
	raw-background: white
	raw-border: 1px solid var(--line)
	raw-border-radius: 14px

global css .keys dt,.keys dd
	raw-margin: 0
	raw-padding: 12px 18px
	raw-border-bottom: 1px solid var(--line)

global css .keys dt
	raw-font: 600 .88rem / 1.6 var(--mono)
	raw-color: var(--accent)

# Narrow viewports keep the diagram alongside the text until both need a row.
global css .project-copy h1@media(max-width:1000px)
	raw-font-size: 5.5vw

global css .project-panel-heading@media(max-width:1030px)
	raw-flex-basis: 100%
	raw-margin-bottom: 8px

global css .project-actions@media(max-width:1050px)
	raw-gap: 9px

global css .project-actions a@media(max-width:1050px)
	raw-padding-inline: 14px
	raw-font-size: .93rem

global css .project-reading@media(max-width:1000px)
	raw-grid-template-columns: minmax(0, 1fr) minmax(0, 1.8fr)

global css .project-reading .project-measure@media(max-width:1000px)
	raw-font-size: 5.5vw

global css .project-hero@media(max-width:800px)
	raw-grid-template-columns: 1fr
	raw-gap: 26px
	raw-padding-block: 36px 26px

global css .project-chapter@media(max-width:800px)
	raw-display: block
	raw-padding: 32px 0

global css .project-copy h1@media(max-width:800px)
	raw-font-size: clamp(2.25rem, 10.75vw, 4rem)

global css .art-label@media(max-width:1150px)
	raw-font-size: 19.5px

global css .project-art@media(max-width:800px)
	raw-max-width: 440px
	raw-margin: -4px auto

global css .project-chapter svg@media(max-width:800px)
	raw-display: none

global css .project-copy .project-summary@media(max-width:800px)
	raw-max-width: 36em
	raw-margin-block: 15px 22px

global css .project-choices .project-paths@media(max-width:800px)
	raw-grid-template-columns: 1fr
	raw-gap: 12px

global css .project-reading@media(max-width:800px)
	raw-grid-template-columns: minmax(0, 1fr)
	raw-gap: 18px
	raw-padding-block: 18px 20px

global css .project-reading .project-measure@media(max-width:800px)
	raw-font-size: clamp(3rem, 11.5vw, 4rem)

global css .project-caption@media(max-width:800px)
	raw-max-width: none

global css .page-content .grid@media(max-width:800px)
	raw-grid-template-columns: minmax(0, 1fr)

global css .project-panel@media(max-width:560px)
	raw-padding: 20px 16px 16px
	raw-border-radius: 16px

global css .project-panel-heading@media(max-width:560px)
	raw-display: block

global css .project-panel-heading span@media(max-width:560px)
	raw-display: block
	raw-font-size: .86rem
	raw-border: 0
	raw-padding: 0
	raw-margin-top: 5px

global css .project-switch label@media(max-width:560px)
	raw-padding-inline: 9px
	raw-font-size: .85rem

global css #applet-coverage .project-switch label@media(max-width:560px)
	raw-flex: 1 1 40%
	raw-text-align: center

global css .project-plot th@media(max-width:560px)
	raw-font-size: .84rem
	raw-white-space: normal
	raw-width: 39%

global css .project-plot td[aria-hidden]@media(max-width:560px)
	raw-width: auto
	raw-padding-inline: 8px

global css .project-plot td@media(max-width:560px)
	raw-font-size: .83rem

global css .project-plot svg@media(max-width:560px)
	raw-min-width: 22px

global css .keys@media(max-width:560px)
	raw-grid-template-columns: minmax(0, 1fr)

global css .keys dt@media(max-width:560px)
	raw-border: 0
	raw-padding-bottom: 0

global css .keys dd@media(max-width:560px)
	raw-padding-top: 6px

global css .project-actions a@media(max-width:450px)
	raw-font-size: .88rem
	raw-padding: 10px 12px
	raw-gap: 7px

global css .project-actions a@media(max-width:380px)
	raw-padding-inline: 9px
	raw-font-size: .825rem

global css .project-actions svg@media(max-width:380px)
	raw-display: none

global css .project-kicker@media(max-width:400px)
	raw-font-size: .7rem

global css .project-chapter h1@media(max-width:420px)
	raw-font-size: 9.6vw
