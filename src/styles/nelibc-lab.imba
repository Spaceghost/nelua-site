global css .bench-lab
	raw-padding-block: clamp(32px,5vw,68px)
	raw-font-variant-numeric: tabular-nums

global css .bench-intro
	raw-display: grid
	raw-grid-template-columns: 1.6fr 1fr
	raw-align-items: center
	raw-gap: 32px
	raw-margin-bottom: 36px

global css .bench-intro h1
	raw-font-size: clamp(2.35rem,6vw,5rem)
	raw-letter-spacing: -.065em
	raw-line-height: 1.06
	raw-margin: 12px 0 16px

global css .bench-intro p
	raw-font-size: 1.12rem
	raw-line-height: 1.5
	raw-max-width: 48ch
	raw-color: var(--muted)
	raw-margin: 0

global css .bench-intro .bench-eyebrow
	raw-color: var(--accent)
	raw-font-weight: 650
	raw-letter-spacing: .1em
	raw-text-transform: uppercase
	raw-font-size: .8rem

global css .bench-source
	raw-display: flex
	raw-align-items: end
	raw-flex-wrap: wrap
	raw-gap: 8px 20px
	raw-margin-top: 24px

global css .bench-source a
	raw-font-size: .92rem
	raw-font-weight: 600
	raw-padding-block: 10px

global css .bench-score
	raw-background: radial-gradient(circle at 8% 8%,#2c58be,transparent 75%),#0c2047
	raw-color: white
	raw-display: flex
	raw-align-items: center
	raw-gap: 20px
	raw-padding: 36px 24px
	raw-border-radius: 24px
	raw-box-shadow: 0 16px 44px #17357726

global css .bench-dial
	raw-position: relative
	raw-width: 34%
	raw-flex: none

global css .bench-dial svg
	raw-display: block
	raw-width: 100%

global css .bench-dial b
	raw-position: absolute
	raw-inset: 0
	raw-display: grid
	raw-place-items: center
	raw-color: white
	raw-font-size: clamp(1rem,2vw,1.6rem)
	raw-letter-spacing: -.04em

global css .bench-score span
	raw-color: #a9efd9
	raw-font-weight: 600
	raw-font-size: .86rem

global css .bench-score strong
	raw-display: block
	raw-font-size: clamp(1.2rem,2vw,1.7rem)
	raw-letter-spacing: -.035em
	raw-color: white
	raw-line-height: 1.2
	raw-margin: 8px 0

global css .bench-score small
	raw-color: #cfddff
	raw-font-size: .85rem

global css .bench-lab label
	raw-display: grid
	raw-gap: 6px
	raw-color: var(--muted)
	raw-font-size: .8rem
	raw-font-weight: 600
	raw-min-width: 0

global css .bench-lab select
	raw-border: 1px solid #cbd6ec
	raw-background: white
	raw-color: var(--text)
	raw-font: inherit
	raw-font-size: .95rem
	raw-padding: 10px
	raw-border-radius: 10px
	raw-max-width: 100%
	raw-min-width: 0

global css .bench-lab select@disabled
	raw-opacity: .55

global css .bench-controls
	raw-display: grid
	raw-grid-template-columns: repeat(4,minmax(0,1fr))
	raw-gap: 16px
	raw-background: #edf3ff
	raw-border: 1px solid #d8e4fd
	raw-padding: 20px
	raw-border-radius: 18px
	raw-margin-bottom: 18px

global css .bench-panel
	raw-background: white
	raw-border: 1px solid var(--line)
	raw-border-radius: 20px
	raw-padding: clamp(14px,3vw,34px)
	raw-box-shadow: 0 10px 36px #1e3e8209

global css .bench-heading
	raw-display: flex
	raw-align-items: center
	raw-justify-content: space-between
	raw-gap: 8px
	raw-flex-wrap: wrap
	raw-margin-bottom: 22px

global css .bench-heading h2
	raw-font-size: 1.65rem
	raw-letter-spacing: -.045em
	raw-margin: 0
	raw-padding: 0
	raw-border: 0

global css .bench-heading p
	raw-font-size: .86rem
	raw-color: var(--muted)
	raw-margin: 0

global css .bench-heading span
	raw-font-size: .86rem
	raw-color: var(--muted)
	raw-margin: 0

global css .bench-heading span
	raw-background: var(--quiet)
	raw-padding: 6px 12px
	raw-border-radius: 20px

global css #bench-note
	raw-margin: 20px 0 0
	raw-padding: 14px 16px
	raw-color: var(--ok)
	raw-background: #effaf7
	raw-border-radius: 10px
	raw-font-size: .94rem

global css #bench-note.excluded
	raw-background: #fff5ed
	raw-color: var(--bad)

global css .bench-method
	raw-padding: 22px 0

global css .bench-method summary
	raw-cursor: pointer
	raw-font-weight: 650
	raw-color: var(--accent)

global css .bench-method p
	raw-line-height: 1.6
	raw-max-width: 78ch

global css #bench-status@empty
	raw-display: none

global css .bench-intro@media(max-width:960px)
	raw-grid-template-columns: 1fr
	raw-gap: 20px

global css .bench-score@media(max-width:960px)
	raw-padding: 16px
	raw-gap: 16px

global css .bench-dial@media(max-width:960px)
	raw-max-width: 110px

global css .bench-controls@media(max-width:740px)
	raw-grid-template-columns: repeat(2,minmax(0,1fr))
	raw-gap: 12px
	raw-padding: 12px

global css .bench-lab select@media(max-width:480px)
	raw-padding: 9px 4px
	raw-font-size: .86rem

global css .bench-panel
	raw-margin-top: 18px

global css .bench-lab [hidden]
	raw-display: none

global css #bench-summary
	raw-display: grid
	raw-grid-template-columns: repeat(4,minmax(0,1fr))
	raw-gap: 10px

global css #bench-summary div
	raw-display: flex
	raw-align-items: center
	raw-gap: 12px
	raw-padding: 12px 16px
	raw-border-radius: 12px
	raw-background: var(--tint)
	raw-color: var(--tone)
	raw-font-weight: 600

global css #bench-summary b
	raw-color: inherit
	raw-font-size: 1.7rem

global css .win
	raw---tone: #006b53
	raw---tint: #e3f8f1

global css .close
	raw---tone: #214bb7
	raw---tint: #eef3ff

global css .loss
	raw---tone: #ae3626
	raw---tint: #fff0eb

global css .missing
	raw---tone: #4a5770
	raw---tint: #f1f4f9

global css #bench-takeaway
	raw-line-height: 1.55
	raw-font-size: 1.05rem
	raw-max-width: 78ch
	raw-color: var(--text)
	raw-margin: 18px 0

global css #history-text
	raw-line-height: 1.55
	raw-font-size: 1.05rem
	raw-max-width: 78ch
	raw-color: var(--text)
	raw-margin: 18px 0

global css #size-hint
	raw-line-height: 1.55
	raw-font-size: 1.05rem
	raw-max-width: 78ch
	raw-color: var(--text)
	raw-margin: 18px 0

global css .comparison
	raw-display: grid
	raw-align-items: center
	raw-grid-template-columns: minmax(0,1.25fr) 7.5rem 7.5rem minmax(0,1.6fr)
	raw-gap: 18px
	raw-padding: 12px 0
	raw-border-top: 1px solid #e2e9f4

global css .chart-labels
	raw-display: grid
	raw-align-items: center
	raw-grid-template-columns: minmax(0,1.25fr) 7.5rem 7.5rem minmax(0,1.6fr)
	raw-gap: 18px
	raw-padding: 12px 0
	raw-border-top: 1px solid #e2e9f4

global css .chart-labels
	raw-font-size: .84rem
	raw-color: var(--muted)
	raw-font-weight: 600

global css .chart-labels span
	raw-text-align: right

global css .chart-labels span@first-child
	raw-text-align: left

global css .case-name
	raw-font-weight: 650
	raw-font-size: 1rem
	raw-overflow-wrap: anywhere

global css .case-name small
	raw-display: block
	raw-color: var(--muted)
	raw-font-size: .84rem
	raw-font-weight: 400

global css .timing
	raw-text-align: right
	raw-font-size: .96rem

global css .timing small
	raw-display: none

global css .change
	raw-display: flex
	raw-align-items: center
	raw-gap: 10px
	raw-justify-content: end

global css .change svg
	raw-background: linear-gradient(to right,#f1f5fc 49.6%,#8091b1 49.6%,#8091b1 50.4%,#f1f5fc 50.4%)
	raw-width: 100%
	raw-min-width: 0
	raw-height: 15px
	raw-fill: var(--tone)
	raw-border-radius: 4px

global css .change b
	raw-color: var(--tone)
	raw-background: var(--tint)
	raw-border-radius: 7px
	raw-min-width: 7.6rem
	raw-font-size: .9rem
	raw-text-align: center
	raw-padding: 5px 6px

global css #build-rows
	raw-margin-top: 16px

global css .bench-heading label
	raw-width: min(100%,21rem)

global css #bench-summary@media(max-width:920px)
	raw-grid-template-columns: repeat(2,minmax(0,1fr))

global css .comparison@media(max-width:920px)
	raw-grid-template-columns: repeat(2,minmax(0,1fr))
	raw-gap: 8px 12px

global css .chart-labels@media(max-width:920px)
	raw-display: none

global css .case-name@media(max-width:920px)
	raw-grid-column: span 2

global css .timing@media(max-width:920px)
	raw-text-align: left
	raw-font-size: .91rem

global css .timing small@media(max-width:920px)
	raw-display: inline
	raw-color: var(--muted)

global css .change@media(max-width:920px)
	raw-grid-column: span 2

global css #bench-summary div@media(max-width:520px)
	raw-flex-direction: column
	raw-align-items: start
	raw-gap: 0
	raw-font-size: .8rem
	raw-padding: 8px 12px

global css .bench-panel@media(max-width:520px)
	raw-padding: 14px

global css .bench-heading h2@media(max-width:520px)
	raw-font-size: 1.35rem

global css .bench-source@media(max-width:520px)
	raw-max-width: 100%

global css .bench-source label@media(max-width:520px)
	raw-width: 100%
