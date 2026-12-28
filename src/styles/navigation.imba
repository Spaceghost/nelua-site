# Shared by the document pages and the dark Wayland lab.
global css @font-face
	raw-font-family: "DM Sans"
	raw-src: url("../nelibc/dm-sans.woff2") format("woff2")
	raw-font-weight: 100 900
	raw-font-display: swap

global css @root
	--nav-height: 76px
	--nav-gutter: clamp(20px, 6vw, 96px)
	raw-scroll-padding-top: calc(var(--nav-height) + 20px)

global css .skip-link
	raw-position: fixed
	raw-left: 16px
	raw-top: -100px
	raw-padding: 10px 14px
	raw-z-index: 11
	raw-background: white
	raw-color: #101d38
	raw-border-radius: 8px

global css .skip-link@focus
	raw-top: 8px
	raw-outline: 2px solid #204be0

global css .site-header,.site-brand,.wordmark,.local-nav,.repo-button,.site-menu summary
	raw-display: flex
	raw-align-items: center

global css .site-header
	raw-position: sticky
	raw-top: 0
	raw-z-index: 10
	raw-margin: 0
	raw-height: var(--nav-height)
	raw-padding-inline: max(var(--nav-gutter), (100% - 1180px) / 2)
	raw-justify-content: space-between
	raw-background: rgba(255, 255, 255, .93)
	raw-border-bottom: 1px solid #dae1ee
	raw-backdrop-filter: blur(14px)
	raw-color-scheme: light
	raw-color: #101d38
	raw-font: 1rem / 1.65 "DM Sans", system-ui, sans-serif
	raw-letter-spacing: -.012em

global css .site-header a
	raw-text-decoration: none
	raw-color: inherit

global css .site-header a@focus-visible,.site-menu summary@focus-visible
	raw-outline: 2px solid #204be0
	raw-outline-offset: 3px

global css .wordmark
	raw-gap: 10px
	raw-font-size: 1.57rem
	raw-font-weight: 780
	raw-letter-spacing: -.055em

global css .mark
	raw-position: relative
	raw-width: 31px
	raw-height: 30px

global css .mark::before,.mark::after,.mark span
	raw-content: ""
	raw-position: absolute
	raw-inset: 0 0 auto
	raw-height: 16px
	raw-background: #2c59f5
	raw-clip-path: polygon(0 50%, 50% 0, 100% 50%, 50% 100%)

global css .mark::before
	raw-top: 14px
	raw-background: #192b57

global css .mark span
	raw-top: 7px
	raw-background: #8daaff

global css .site-menu
	raw-position: relative
	raw-margin: 0 0 0 16px
	raw-padding: 0
	raw-background: transparent
	raw-border: 0

global css .site-menu summary
	raw-list-style: none
	raw-gap: 9px
	raw-cursor: pointer
	raw-font-size: .925rem
	raw-font-weight: 550
	raw-color: #50617b
	raw-padding-block: 10px

global css .site-menu[open] > summary
	raw-margin: 0

global css .site-menu summary::-webkit-details-marker
	raw-display: none

global css .site-menu summary::before
	raw-content: ""
	raw-background: #dae1ee
	raw-width: 1px
	raw-height: 20px
	raw-transform: skewX(-16deg)
	raw-margin-right: 7px

global css .site-menu summary::after
	raw-content: ""
	raw-width: 6px
	raw-height: 6px
	raw-border: solid currentColor
	raw-border-width: 0 1.5px 1.5px 0
	raw-transform: translateY(-2px) rotate(45deg)

global css .site-menu[open] summary::after
	raw-transform: translateY(2px) rotate(225deg)

global css .site-menu nav
	raw-position: absolute
	raw-z-index: 1
	raw-width: min(90vw, 370px)
	raw-max-height: min(75dvh, 100dvh - 78px)
	raw-overflow: auto
	raw-overscroll-behavior: contain
	raw-inset: 100% auto auto -3rem
	raw-display: grid
	raw-grid-template-columns: 1.25fr 1fr
	raw-padding: 18px
	raw-gap: 18px
	raw-font-size: .93rem
	raw-border: 1px solid #dae1ee
	raw-border-radius: 15px
	raw-background: white
	raw-box-shadow: 0 12px 38px #152d641a

global css .site-menu nav a,.site-menu nav strong
	raw-display: block
	raw-padding: 6px
	raw-border-radius: 6px

global css .site-menu nav strong
	raw-color: #50617b
	raw-font-size: .8rem
	raw-font-weight: 650

global css .site-menu nav a + strong
	raw-margin-top: 7px

global css .site-menu nav a@hover,.site-menu nav a[aria-current]
	raw-color: #204be0
	raw-background: #f1f5fc

global css .local-nav
	raw-gap: clamp(20px, 2.7vw, 38px)

global css .local-nav a,.repo-button
	raw-padding-block: 9px
	raw-font-weight: 580
	raw-font-size: .93rem
	raw-white-space: nowrap

global css .local-nav a
	raw-color: #3b4a64

global css .local-nav a@hover,.local-nav a[aria-current],.site-menu summary@hover
	raw-color: #204be0

global css .repo-button
	raw-justify-content: center
	raw-background: white
	raw-border: 1px solid #cad4e6
	raw-border-radius: 10px
	raw-box-shadow: 0 2px 4px #152d6409
	raw-padding: 5px 14px
	raw-gap: 7px

global css .repo-button span
	raw-font-size: 1.08rem

global css .repo-button@hover
	raw-border-color: #93aeff
	raw-color: #204be0

global css .repo-button@media(prefers-reduced-motion:no-preference)
	raw-transition: color .18s, background-color .18s, border-color .18s

global css @root@media(max-width:880px)
	--nav-height: 100px
	--nav-gutter: 5vw

global css .site-header@media(max-width:880px)
	raw-flex-wrap: wrap
	raw-align-content: center
	raw-padding-block: 5px

global css .local-nav@media(max-width:880px)
	raw-order: 1
	raw-flex-basis: 100%
	raw-justify-content: space-between
	raw-gap: 0

global css .local-nav a@media(max-width:880px)
	raw-padding-block: 8px

global css .site-menu@media(max-width:880px)
	raw-position: static

global css .site-menu nav@media(max-width:880px)
	raw-top: 54px
	raw-left: var(--nav-gutter)

global css .local-nav a@media(max-width:540px)
	raw-font-size: clamp(.69rem, 3.18vw, .92rem)

global css .repo-button@media(max-width:540px)
	raw-font-size: .85rem
	raw-padding: 4px 10px

global css .wordmark@media(max-width:375px)
	raw-font-size: 1.4rem
	raw-gap: 7px

global css .site-menu@media(max-width:375px)
	raw-margin-left: 12px

global css .site-menu summary@media(max-width:375px)
	raw-gap: 6px

global css .site-menu nav@media(max-width:375px)
	raw-padding: 12px
	raw-gap: 8px

global css .wordmark@media(max-width:350px)
	raw-font-size: 1.2rem
	raw-gap: 6px

global css .site-menu@media(max-width:350px)
	raw-margin-left: 9px

global css .site-menu summary@media(max-width:350px)
	raw-font-size: .86rem

global css .site-menu summary::before@media(max-width:350px)
	raw-margin-right: 3px

global css .repo-button@media(max-width:350px)
	raw-padding-inline: 8px

global css @root@media(max-height:475px)
	--nav-height: 0px

global css .site-header@media(max-height:475px)
	raw-position: relative
	raw-height: auto
	raw-min-height: 76px
