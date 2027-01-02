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
global css #bench-date
	raw-color: var(--muted)
	raw-font-size: .93rem
	raw-padding-block: 10px
	raw-overflow-wrap: anywhere

global css .jump-links
	raw-display: flex
	raw-gap: 10px
	raw-flex-wrap: wrap

global css .jump-links a
	raw-padding: 8px 15px
	raw-border-radius: 24px
	raw-text-decoration: none
	raw-font-weight: 600
	raw-background: white
	raw-border: 1px solid var(--line)
	raw-font-size: .92rem

global css .jump-links a@hover
	raw-background: var(--quiet)

global css .bench-panel
	raw-scroll-margin-top: 120px

global css .bench-method
	raw-scroll-margin-top: 120px

global css .bench-panel h3
	raw-margin: 26px 0 12px
	raw-letter-spacing: -.03em
	raw-font-size: 1.2rem

global css .bench-panel h4
	raw-margin: 16px 0 8px
	raw-font-size: 1rem

global css .bench-scroll
	raw-overflow-x: auto
	raw-max-width: 100%
	raw-border: 1px solid var(--line)
	raw-border-radius: 12px

global css .bench-scroll .heat
	raw-margin: 0
	raw-width: 100%
	raw-min-width: 870px
	raw-table-layout: fixed
	raw-border-collapse: separate
	raw-border-spacing: 0
	raw-background: white
	raw-font-size: .83rem
	raw-line-height: 1.4

global css .heat tr th
	raw-text-align: center
	raw-border: 2px solid white
	raw-padding: 9px 4px
	raw-font-size: .83rem
	raw-letter-spacing: normal
	raw-text-transform: none
	raw-white-space: normal
	raw-border-radius: 6px

global css .heat tr td
	raw-text-align: center
	raw-border: 2px solid white
	raw-padding: 9px 4px
	raw-font-size: .83rem
	raw-letter-spacing: normal
	raw-text-transform: none
	raw-white-space: normal
	raw-border-radius: 6px

global css .heat tr th
	raw-color: var(--text)
	raw-background: var(--quiet)
	raw-font-weight: 650

global css .heat tr th@first-child
	raw-position: sticky
	raw-left: 0
	raw-width: 168px
	raw-z-index: 1
	raw-text-align: left
	raw-overflow-wrap: anywhere
	raw-padding-left: 10px

global css .heat tr td
	raw-background: var(--tint)
	raw-color: var(--tone)

global css .heat td.reference
	raw-background: #e6ecfa
	raw-color: var(--text)
	raw-font-weight: 600

global css .heat td b
	raw-color: inherit

global css .heat td small
	raw-display: block
	raw-font-size: .76rem

global css .bench-drill
	raw-border-top: 1px solid var(--line)
	raw-padding: 14px 0

global css .bench-drill summary
	raw-font-weight: 650
	raw-color: var(--accent)
	raw-cursor: pointer

global css .bench-drill summary small
	raw-margin-left: 1rem
	raw-color: var(--muted)
	raw-font-weight: 400

global css .bench-warning
	raw-color: var(--bad)
	raw-font-size: .92rem

global css .heat tr th@first-child@media(max-width:600px)
	raw-width: 108px
	raw-padding-left: 4px

global css .bench-drill summary small@media(max-width:600px)
	raw-display: block
	raw-margin: 4px 0 0 20px

global css .jump-links a@media(max-width:600px)
	raw-padding: 7px 10px
	raw-font-size: .86rem

global css .bench-scroll
	raw-max-height: 72vh

global css .heat thead th
	raw-position: sticky
	raw-top: 0
	raw-z-index: 2

global css .heat thead tr th@first-child
	raw-z-index: 3
global css #spread-total svg
	raw-display: block
	raw-width: 100%
	raw-border-radius: 6px
	raw-overflow: hidden

global css .spread-row svg
	raw-display: block
	raw-width: 100%
	raw-border-radius: 6px
	raw-overflow: hidden

global css #spread-total svg
	raw-height: 28px

global css #overview .win
	raw---series: #087d66

global css #overview .loss
	raw---series: #d05536

global css #overview .close
	raw---series: #416be0

global css #overview .missing
	raw---series: #bac6da

global css #overview rect
	raw-fill: var(--series)

global css #spread-key
	raw-display: grid
	raw-grid-template-columns: repeat(4,minmax(0,1fr))
	raw-gap: 14px
	raw-margin: 14px 0 20px

global css #spread-key div
	raw-display: flex
	raw-align-items: center
	raw-gap: 10px
	raw-color: var(--tone)
	raw-padding: 8px 12px
	raw-background: var(--tint)
	raw-border-radius: 10px
	raw-font-size: .86rem
	raw-font-weight: 600
	raw-border-left: 5px solid var(--series)

global css #spread-key b
	raw-color: inherit
	raw-font-size: 1.5rem
	raw-letter-spacing: -.035em

global css #spread-explain
	raw-color: var(--muted)
	raw-font-size: .95rem
	raw-line-height: 1.5
	raw-margin: 12px 0 18px
	raw-max-width: 86ch

global css .spread-foot
	raw-color: var(--muted)
	raw-font-size: .95rem
	raw-line-height: 1.5
	raw-margin: 12px 0 18px
	raw-max-width: 86ch

global css #spread-functions
	raw-margin-bottom: 20px

global css .spread-row
	raw-display: grid
	raw-grid-template-columns: 10rem minmax(0,1fr) 15rem
	raw-align-items: center
	raw-gap: 20px
	raw-padding: 9px 0
	raw-border-top: 1px solid #e4ebf7

global css .spread-row strong
	raw-font-size: .94rem
	raw-overflow-wrap: anywhere

global css .spread-row svg
	raw-height: 18px

global css .spread-counts
	raw-display: grid
	raw-grid-template-columns: repeat(4,1fr)
	raw-gap: 5px

global css .spread-counts span
	raw-color: var(--tone)
	raw-background: var(--tint)
	raw-border-radius: 6px
	raw-font-weight: 650
	raw-text-align: center
	raw-font-size: .85rem
	raw-padding: 3px 0

global css #spread-builds h3
	raw-font-size: 1rem
	raw-line-height: 1.5

global css #spread-key@media(max-width:920px)
	raw-grid-template-columns: repeat(2,minmax(0,1fr))
	raw-gap: 8px

global css .spread-row@media(max-width:820px)
	raw-grid-template-columns: 7.5rem minmax(0,1fr) 11rem
	raw-gap: 10px

global css .spread-row@media(max-width:660px)
	raw-grid-template-columns: minmax(0,1fr) 10.5rem
	raw-gap: 6px
	raw-padding: 12px 0

global css .spread-row svg@media(max-width:660px)
	raw-grid-column: span 2
	raw-grid-row: 2
	raw-height: 14px

global css .spread-counts@media(max-width:660px)
	raw-grid-column: 2
	raw-grid-row: 1

global css .spread-counts span@media(max-width:660px)
	raw-font-size: .76rem

global css #spread-key div@media(max-width:540px)
	raw-flex-direction: column
	raw-align-items: start
	raw-gap: 0
	raw-font-size: .77rem
	raw-padding: 6px 8px

global css .spread-row@media(max-width:375px)
	raw-grid-template-columns: minmax(0,1fr) 8.6rem

global css .spread-counts@media(max-width:375px)
	raw-gap: 2px

global css #map-highlights, #size-maps
	raw-display: grid
	raw-grid-template-columns: repeat(2,minmax(0,1fr))
	raw-gap: 20px

global css #map-highlights div
	raw-display: grid
	raw-padding: 18px 22px
	raw-border-radius: 14px
	raw-background: var(--tint)
	raw-gap: 2px

global css #map-highlights small
	raw-text-transform: uppercase
	raw-letter-spacing: .09em
	raw-font-size: .73rem
	raw-font-weight: 700
	raw-color: var(--tone)

global css #map-highlights strong
	raw-font-size: clamp(1.5rem,3vw,2.1rem)
	raw-letter-spacing: -.045em
	raw-line-height: 1.2
	raw-color: var(--tone)
	raw-margin-bottom: 6px

global css #map-highlights span, .map-guide
	raw-font-size: .87rem
	raw-color: var(--muted)

global css .map-guide
	raw-margin: 8px 0 14px

global css .size-map
	raw-table-layout: fixed
	raw-border-spacing: 3px
	raw-border-collapse: separate
	raw-width: 100%
	raw-font-size: .8rem
	raw-line-height: 1.4

global css .size-map caption
	raw-text-align: left
	raw-font-weight: 700
	raw-font-size: 1rem
	raw-padding: 8px 0

global css .size-map th
	raw-padding: 4px 0
	raw-font-weight: 600
	raw-font-size: .75rem

global css .size-map th@first-child
	raw-width: 18%
	raw-text-align: left

global css .size-map td
	raw-text-align: center
	raw-padding: 7px 0
	raw-border-radius: 5px
	raw-background: var(--tint)
	raw-color: var(--tone)
	raw-font-weight: 650

global css .size-map td.strong
	raw-background: var(--tone)
	raw-color: white

global css #size-maps@media(max-width:1020px)
	raw-grid-template-columns: minmax(0,1fr)

global css #map-highlights@media(max-width:740px)
	raw-grid-template-columns: minmax(0,1fr)
	raw-gap: 10px

global css #map-highlights div@media(max-width:480px)
	raw-padding: 14px

global css .size-map@media(max-width:480px)
	raw-border-spacing: 2px
	raw-font-size: clamp(.6rem,2.85vw,.8rem)

global css .size-map th@media(max-width:480px)
	raw-font-size: clamp(.58rem,2.65vw,.75rem)
