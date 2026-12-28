export const title = 'Theseus Wayland Lab · Nelua'
export const description = 'Boot Theseus and send real keyboard input to a Wayland client inside your browser.'
export const sources = { title: 'Wayland Lab source and licenses · Nelua' }

export def body
	<div>
		<a className="back" href="../"> '← Theseus Init'
		<header>
			<p className="label"> 'NELUA WORKSHOP / LIVE LAB'
			<h1> 'Wayland inside Theseus'
			<p> 'Boot a Linux guest with Theseus as PID 1. Newayland, a compositor written in Nelua, draws a real Wayland test client inside the guest.'
		<section className="screen" aria-label="Live guest output">
			<div className="screen-label">
				'ARM64 GUEST '
				<span> '320 × 240 · SOFTWARE'
			<canvas id="display" width="320" height="240" html:tabindex="0" aria-label="Guest Wayland output. Focus here and press Space to repaint."> 'This demo requires a browser with canvas support.'
			<div className="controls">
				<button id="boot" type="button"> 'Start Theseus'
				<button id="send-space" type="button" html:disabled=""> 'Send Space'
			<p id="state" html:role="status"> 'Not started. Nothing boots until you select Start Theseus.'
		<p className="help"> 'After boot, press Space on the display or select Send Space. Both send a keypress to the guest client. This is software rendering, not a full desktop. The guest has no network connection or persistent disk.'
		<p className="help">
			<a href="./sources/"> 'Source code and licenses'
			' · Runtime by '
			<a href="https://github.com/pithings/unkernel"> 'unkernel'
		<noscript> 'Enable JavaScript to start the guest.'

const archives = [
	['unkernel-source.tgz', 'unkernel 4e58555, including Linux patches, configuration, and build scripts']
	['theseus-newayland-source.tar.gz', 'Theseus and Newayland, guest build recipe and generated sources']
	['busybox-alpine-source.tar.gz', 'BusyBox 1.37.0-r31, Alpine recipe and musl source']
	['glibc-source.tar.gz', 'Debian glibc 2.41-12+deb13u4']
	['libffi-source.tar.gz', 'Debian libffi 3.4.8-2']
	['libxkbcommon-source.tar.gz', 'Debian libxkbcommon 1.7.0-2']
	['wayland-source.tar.gz', 'Debian Wayland 1.23.1-3']
	['wayland-protocols-source.tar.gz', 'Wayland protocols 1.44-1']
	['xkeyboard-config-source.tar.gz', 'Debian xkeyboard-config 2.42-1']
]
const notices = ['libc6', 'libffi8', 'libwayland-client0', 'libwayland-server0', 'libxkbcommon0', 'xkb-data']

export def licenses
	<div>
		<a href="../"> '← Wayland lab'
		<h1> 'Source and licenses'
		<p> 'Source archives match the November 25, 2026 build. The parts keep their own licenses. The Linux kernel is under GPL-2.0. The unkernel SDK and Theseus use MIT. The guest libraries and their notices are included separately.'
		<ul>
			for file in archives
				<li><a href=file[0]> file[1]
		<h2> 'Linux 7.3.4 base source'
		<p> 'Download all eight pieces and concatenate them in order. The unkernel source has the patches and build configuration.'
		<p>
			for part in [0, 1, 2, 3, 4, 5, 6, 7]
				<span>
					(part > 0 ? ' · ' : '')
					<a href="linux/linux-7.3.4.tar.xz.part-0{part}"> (part + 1)
		<p>
			'Full Linux archive SHA-256 '
			<code> 'b11b6df8295e8e991ff040b71aaa4994a8b55caa23b6b092907f195b5840fd1f'
		<p>
			<a href="./SHA256SUMS"> 'Checksums'
			' · '
			<a href="./LICENSE"> 'unkernel GPL text'
			' · '
			<a href="./LICENSE-MIT"> 'unkernel MIT text'
		<p>
			'Package notices for '
			for pkg, index in notices
				<span>
					(index > 0 ? ' · ' : '')
					<a href="notices/{pkg}.txt"> pkg
