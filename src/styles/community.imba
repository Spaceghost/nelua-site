global css .community .hero
	raw-margin-bottom: 0

global css .community .stats
	raw-display: grid
	raw-grid-template-columns: repeat(3, minmax(0, 1fr))
	raw-gap: 14px
	raw-margin: 0 0 54px
	raw-padding-block: 22px
	raw-border-bottom: 1px solid var(--line)

global css .community .stat
	raw-display: flex
	raw-flex-direction: column

global css .stat-label,.snapshot
	raw-color: var(--muted)
	raw-font: .8125rem / 1.45 var(--mono)

global css .community .stat strong
	raw-font: 550 clamp(1.25rem, 3vw, 2rem) / 1.25 var(--body)
	raw-margin-top: 4px
	raw-font-variant-numeric: tabular-nums

global css .community h2
	raw-font-size: clamp(1.6rem, 3.4vw, 2.2rem)

global css .section-heading
	raw-display: flex
	raw-align-items: baseline
	raw-flex-wrap: wrap
	raw-gap: 10px 20px
	raw-justify-content: space-between
	raw-margin-bottom: 16px

global css .toolbar,.filters,.table-footer,.account-actions
	raw-display: flex
	raw-flex-wrap: wrap
	raw-align-items: center
	raw-gap: 8px

global css .toolbar
	raw-margin: 0 0 12px

global css .search
	raw-display: flex
	raw-align-items: center
	raw-gap: 8px
	raw-margin-left: auto

global css .search,.sort select,.filter,.more-button,.project-button
	raw-background: white
	raw-border: 1px solid var(--line)
	raw-border-radius: 2px
	raw-font: .875rem / 1.5 var(--body)
	raw-color: var(--text)
	raw-padding: 7px 10px

global css .search input
	raw-min-width: 0
	raw-width: min(24vw, 210px)
	raw-color: inherit
	raw-border: 0
	raw-font: inherit

global css .search@focus-within
	raw-outline: 2px solid var(--accent)
	raw-outline-offset: 3px

global css .filter,.more-button,.project-button
	raw-cursor: pointer

global css .filter.active,.project-button@hover,.more-button@hover
	raw-background: var(--accent-light)
	raw-color: var(--accent)
	raw-border-color: var(--accent)

global css .community .table-wrap
	raw-background: white

global css .community .table-wrap table
	raw-min-width: 0
	raw-table-layout: fixed

global css .community thead
	raw-background: var(--quiet)

global css .community th,.community td
	raw-padding: 12px 10px
	raw-vertical-align: middle

global css .community th@first-child
	raw-width: 6ch

global css .community th@nth-child(3),.community th@nth-child(4),.community th@last-child
	raw-width: 15%

global css .number
	raw-text-align: right
	raw-font-variant-numeric: tabular-nums

global css .rank,.builder-handle
	raw-color: var(--muted)
	raw-font: .8125rem var(--mono)

global css .builder
	raw-display: flex
	raw-align-items: center
	raw-gap: 10px
	raw-min-width: 0

global css .avatar
	raw-position: relative
	raw-display: grid
	raw-place-items: center
	raw-width: 36px
	raw-height: 36px
	raw-flex: none
	raw-background: var(--accent-light)
	raw-color: var(--accent)
	raw-border-radius: 50%
	raw-overflow: hidden

global css .avatar img
	raw-position: absolute
	raw-inset: 0
	raw-width: 100%
	raw-height: 100%
	raw-object-fit: cover

global css .builder-toggle
	raw-border: 0
	raw-background: none
	raw-font: inherit
	raw-color: inherit
	raw-text-align: left
	raw-padding: 0
	raw-min-width: 0
	raw-cursor: pointer

global css .builder-name
	raw-display: block
	raw-font-weight: 650
	raw-overflow-wrap: anywhere

global css .builder-toggle@hover .builder-name
	raw-text-decoration: underline

global css .builder-handle
	raw-display: block
	raw-overflow-wrap: anywhere

global css .team-badge,.private-badge
	raw-display: inline-block
	raw-margin-left: 6px
	raw-color: var(--accent)
	raw-font: .75rem var(--mono)

global css .score-track
	raw-display: block
	raw-width: 100%
	raw-max-width: 7rem
	raw-height: 6px
	raw-margin: 4px 0 0 auto
	raw-border-radius: 2px
	raw-background: var(--quiet)

global css .community
	--private-line-color: #663399

global css .score-public
	raw-fill: var(--accent)

global css .score-private
	raw-fill: var(--private-line-color)

global css .private-count
	raw-color: var(--private-line-color)
	raw-white-space: nowrap

global css .score-key
	raw-display: flex
	raw-justify-content: flex-end
	raw-gap: 12px
	raw-margin-bottom: 6px
	raw-font-size: .8125rem

global css .score-key span::before
	raw-content: ""
	raw-display: inline-block
	raw-width: .8em
	raw-height: .45em
	raw-margin-right: .3em
	raw-background: var(--accent)

global css .score-key .private-key::before
	raw-background: var(--private-line-color)

global css .project-button
	raw-white-space: nowrap

global css .project-button span
	raw-margin-left: 5px

global css .repo-detail
	raw-background: var(--quiet)

global css .repo-line
	raw-display: flex
	raw-flex-wrap: wrap
	raw-gap: 2px 12px
	raw-justify-content: space-between

global css .repo-line a
	raw-overflow-wrap: anywhere

global css .repo-meta,.repo-count,.private-summary,.ranking-note,.coverage-note
	raw-font-size: .875rem
	raw-color: var(--muted)

global css .empty
	raw-text-align: center
	raw-color: var(--muted)

global css .table-footer
	raw-justify-content: space-between
	raw-margin-block: 14px 4px
	raw-font-size: .875rem

global css .private-panel,.methodology
	raw-border-top: 1px solid var(--line)
	raw-margin-top: 45px
	raw-padding-block: 32px 0

global css .private-panel
	raw-display: grid
	raw-gap: 14px

global css .private-panel p,.methodology p
	raw-max-width: 72ch
	raw-color: var(--muted)

global css .refresh-notice
	raw-border-left: 3px solid var(--accent)
	raw-background: var(--quiet)
	raw-padding: 14px 18px

global css .refresh-notice p,.account-status
	raw-margin: 0

global css .account-button@disabled
	raw-opacity: .55
	raw-cursor: wait

global css .account-actions
	raw-margin-top: 14px
	raw-gap: 10px 18px

global css .account-secondary
	raw-border: 0
	raw-padding: 0
	raw-background: none
	raw-color: var(--accent)
	raw-font: inherit
	raw-text-decoration: underline
	raw-cursor: pointer

global css .private-panel fieldset
	raw-border: 1px solid var(--line)
	raw-padding: 12px
	raw-margin: 14px 0
	raw-min-width: 0

global css .repository-choice,.consent-choice
	raw-display: flex
	raw-align-items: flex-start
	raw-gap: 10px
	raw-padding-block: 4px
	raw-overflow-wrap: anywhere

global css .repository-choice input,.consent-choice input
	raw-margin-top: 6px
	raw-accent-color: var(--accent)

global css #private-repositories
	raw-max-height: 300px
	raw-overflow: auto

global css .methodology
	raw-display: grid
	raw-grid-template-columns: minmax(0, 1fr) minmax(0, 1.25fr)
	raw-gap: 24px 48px

global css .method-rules article
	raw-padding-bottom: 12px

global css .method-rules h3
	raw-font-size: 1.2rem

global css .sr-only
	raw-position: absolute
	raw-width: 1px
	raw-height: 1px
	raw-overflow: hidden
	raw-clip-path: inset(50%)
	raw-white-space: nowrap

global css .methodology@media(max-width:700px)
	raw-grid-template-columns: minmax(0, 1fr)

global css .search@media(max-width:700px)
	raw-order: 3
	raw-margin: 0
	raw-width: 100%

global css .search input@media(max-width:700px)
	raw-width: 100%

global css .community .secondary-col@media(max-width:700px)
	raw-display: none

global css .community th@media(max-width:700px)
	raw-padding-inline: 5px

global css .community td@media(max-width:700px)
	raw-padding-inline: 5px

global css .community th@first-child@media(max-width:700px)
	raw-width: 3ch

global css .community th@nth-child(3)@media(max-width:700px)
	raw-width: max(23%, 10ch)

global css .community th@last-child@media(max-width:700px)
	raw-width: 8ch

global css .avatar@media(max-width:700px)
	raw-display: none

global css .project-button@media(max-width:700px)
	raw-padding-inline: 5px
