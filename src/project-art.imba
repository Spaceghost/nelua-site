# A common axonometric projection keeps the source files, keys and circuit
# boards on the same grid. SVG is rendered with the rest of the page.
const mono = 'ui-monospace, "Cascadia Mono", Menlo, Consolas, monospace'
const surface = 'M-174 0 Q-174 -5 -165 -9 L-18 -82.5 Q0 -91.5 18 -82.5 L165 -9 Q183 0 165 9 L18 82.5 Q0 91.5 -18 82.5 L-165 9 Q-174 5 -174 0Z'
const lip = 'M-174 0 Q-174 5 -165 9 L-18 82.5 Q0 91.5 18 82.5 L165 9 Q174 5 174 0'
const edge = lip + 'V19 Q174 24 165 28 L18 101.5 Q0 110.5 -18 101.5 L-165 28 Q-174 24 -174 19Z'

def materials
	<defs>
		<linearGradient id="art-ceramic" x1=".1" x2=".85" y2="1">
			<stop stop-color="#fff">
			<stop offset=".48" stop-color="#f4f8ff">
			<stop offset="1" stop-color="#d2e2ff">
		<linearGradient id="art-bevel">
			<stop stop-color="#c0d3fe">
			<stop offset=".48" stop-color="#f0f6ff">
			<stop offset=".53" stop-color="#aac4ff">
			<stop offset="1" stop-color="#d0e0ff">
		<linearGradient id="art-dark" x1=".15" x2=".78" y2="1">
			<stop stop-color="#44567f">
			<stop offset=".7" stop-color="#263354">
			<stop offset="1" stop-color="#172440">
		<linearGradient id="art-night">
			<stop stop-color="#111b32">
			<stop offset=".47" stop-color="#243659">
			<stop offset=".52" stop-color="#0b142e">
			<stop offset="1" stop-color="#182544">
		<linearGradient id="art-blue" x1=".14" x2=".78" y2="1">
			<stop stop-color="#7daaff">
			<stop offset=".5" stop-color="#416fff">
			<stop offset="1" stop-color="#1142ec">
		<linearGradient id="art-edge">
			<stop stop-color="#2347d3">
			<stop offset=".47" stop-color="#386aff">
			<stop offset=".53" stop-color="#113ace">
			<stop offset="1" stop-color="#082894">
		<radialGradient id="art-shadow">
			<stop stop-color="#142e6e" stop-opacity=".36">
			<stop offset="1" stop-color="#365ba6" stop-opacity="0">
		<radialGradient id="art-fade">
			<stop offset=".6" stop-color="white">
			<stop offset="1" stop-color="white" stop-opacity="0">
		<mask id="art-field">
			<ellipse cx="266" cy="222" rx="319" ry="262" fill="url(#art-fade)">
		<pattern id="art-dots" width="16" height="16" patternUnits="userSpaceOnUse">
			<circle cx="8" cy="8" r=".88" fill="#8ca7e3">
		<pattern id="art-grid" width="40" height="20" patternUnits="userSpaceOnUse">
			<path d="M0 0 40 20 M0 20 40 0" stroke="#7092d3" stroke-width=".75">
		<g id="art-stud">
			<ellipse rx="6.5" ry="3.2" fill="#081d60" opacity=".38">
			<ellipse cy="-1" rx="4.5" ry="2.1" fill="currentColor">
		<g id="art-studs">
			<use href="#art-stud" x="-145">
			<use href="#art-stud" x="145">
			<use href="#art-stud" y="-72">
			<use href="#art-stud" y="72">
		<g id="art-traces" stroke="currentColor" stroke-width="1.25">
			<path d="M-135 5H-91L-68 28H-54M-126 16H-92L-67 41H-44M-104 30H-87L-63 54H-43">
			<circle cx="-54" cy="28" r="2.4">
			<circle cx="-44" cy="41" r="2.4">
			<circle cx="-43" cy="54" r="2.4">

def backdrop
	<g>
		<rect width="620" height="464" fill="url(#art-dots)" mask="url(#art-field)" opacity=".42">
		<ellipse cx="250" cy="354" rx="215" ry="113" fill="url(#art-shadow)">
		<g stroke="#bccdf2" stroke-width="1" stroke-linejoin="round">
			<path d="M21 84H44L173 148M11 334H44L136 288M27 354H55L128 317M72 373L151 333M66 400H117L200 358M122 414H154L197 392">
			<path d="M328 382L459 447M355 365L446 410H475L506 426M369 351L463 398H486M359 272L490 206H527M400 125L488 82">
			<circle cx="26" cy="354" r="3">
			<circle cx="65" cy="400" r="3">
			<circle cx="486" cy="398" r="3">
			<circle cx="44" cy="84" r="3">
		<path d="M46 215h8m-4-4v8M117 38h8m-4-4v8M400 52h8m-4-4v8M546 335h8m-4-4v8M135 432h8m-4-4v8" stroke="#7694d9">

# The two sides meet at the front of the package. Vias, contacts and
# indicator lights are separate from the diagram-specific drawing above.
def basePlate
	<g transform="translate(250 330)">
		<path d=edge fill="url(#art-night)" stroke="#142040">
		<g stroke-width="2.9" stroke-linecap="round">
			for i in [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17]
				<path d="M{-150 + 7 * i} {21 + 3.5 * i}v8" stroke="#7589af">
				<path d="M{150 - 7 * i} {21 + 3.5 * i}v8" stroke=(i % 5 == 0 ? '#78b8ff' : '#495e88')>
		<path d=surface stroke="#26345b" stroke-width="1.5" fill="url(#art-dark)">
		<path d=surface transform="scale(.935)" stroke="#69789b" fill="#172442">
		<path d=lip stroke="#a7bcf3" stroke-width="1.6">
		<use href="#art-studs" color="#90a8d9">
		<use href="#art-traces" color="#3d507b">
		<use href="#art-traces" transform="scale(-1 1)" color="#3d507b">

def processor y
	<g transform="translate(250 {y})">
		<path d=edge stroke="#1b40cd" fill="url(#art-edge)">
		<path d=lip transform="translate(0 11)" stroke="#6792ff" stroke-width="1.5">
		<path d="M-146 22l18 9M-118 36l7 3.5M111 39.5l7-3.5M125 32.5l22-11" stroke="#c7d9ff" stroke-width="3.5" stroke-linecap="round">
		<path d=surface fill="url(#art-blue)" stroke="#1f55fd" stroke-width="1.6">
		<path d=surface transform="scale(.935)" stroke="#a1bbff">
		<path d=lip stroke="#cadbff" stroke-width="1.6">
		<use href="#art-traces" color="#8fb3ff">
		<use href="#art-traces" transform="scale(-1 1)" color="#8fb3ff">
		<use href="#art-studs" color="#d9e9ff">

def glass y
	<g transform="translate(250 {y})">
		<path d=edge transform="scale(1 .97)" fill="url(#art-bevel)" stroke="#96b6ff">
		<path d=surface stroke="#8aaeff" stroke-width="1.45" fill="url(#art-ceramic)">
		<path d=surface transform="scale(.94)" stroke="#b7cbf2" fill="url(#art-grid)" opacity=".56">
		<path d=surface transform="scale(.88)" stroke="#b3cbff" stroke-dasharray="3 5">
		<path d=lip stroke="#fff" stroke-width="2">
		<use href="#art-studs" color="white">

def caption x,y,label,highlight
	<g>
		<path d="M{x} {y}L449 {y - 24}H470" stroke="#708abc" stroke-width="1.3">
		<circle cx=x cy=y r="3.4" stroke="#667fbc" fill="white">
		<text html:class="art-label" x="478" y=(y - 18) font-family=mono font-size="16.5" font-weight="600" fill=(highlight ? '#1e4bdd' : '#324563')> label

# File inputs, shell keys and the dependency graph use the same tile.
def key x,y,label,active=false
	<g transform="translate({x} {y})">
		<path d="M-46 0v14q0 3 5 6l32 16q9 5 18 0l32-16q5-3 5-6V0" fill=(active ? 'url(#art-edge)' : 'url(#art-bevel)') stroke=(active ? '#3056e6' : '#96b3f4')>
		<path d=surface transform="scale(.265)" stroke=(active ? '#3262f6' : '#8eacf3') stroke-width="5" fill=(active ? '#2552e9' : 'url(#art-ceramic)')>
		<path d=lip transform="scale(.26)" stroke="white" stroke-width="6" opacity=".8">
		<text transform="matrix(1 .24 -.6 .75 0 5)" text-anchor="middle" font-family=mono font-size="18" font-weight="700" fill=(active ? 'white' : '#204edc')> label

def keyboard
	const keys = ['ls','cp','mv','cat','sh','pwd','wc','id','awk']
	<g>
		for label,i in keys
			const col = i % 3
			const row = Math.floor(i / 3)
			<g> key(250 + 54 * (col - row), 82 + 27 * (col + row), label, i == 4)

def sourceFile x,y,extension
	<g transform="translate({x} {y}) skewY(-16)">
		<path d="M0 10Q0 0 10 0H90L124 34V148Q124 158 114 158H10Q0 158 0 148Z" stroke="#87a5ef" fill="#b7cdff" transform="translate(4 5)">
		<path d="M0 10Q0 0 10 0H90L124 34V148Q124 158 114 158H10Q0 158 0 148Z" stroke="#88a8ef" fill="url(#art-ceramic)" stroke-width="1.6">
		<path d="M90 0V24Q90 34 100 34H124Z" stroke="#7d9deb" fill="#cbddff">
		<g stroke-width="5" stroke-linecap="round">
			<path d="M21 54H42M34 83H68M21 98H51" stroke="#4776f5">
			<path d="M54 54H78M21 68H46M57 68H104M79 83H92" stroke="#b1c9f7">
		<text x="18" y="138" font-family=mono font-size="22" font-weight="700" fill="#214ada"> extension

def terminal shell
	<g transform="translate(91 67) skewY(-6)">
		<rect x="5" y="6" width="318" height="172" rx="15" fill="#94b3fd" stroke="#7198fb">
		<rect width="318" height="172" rx="15" fill="url(#art-dark)" stroke="#6f90e5" stroke-width="1.6">
		<path d="M0 36H318" stroke="#6377a1">
		<g fill="#a1b7e5">
			<circle cx="18" cy="18" r="4">
			<circle cx="32" cy="18" r="4">
			<circle cx="46" cy="18" r="4">
		<g font-size="18" font-family=mono fill="#f6f8ff">
			if shell
				<text x="156" y="24" font-size="15" text-anchor="middle"> 'nsh'
				<text x="22" y="72" fill="#aecaff"> '$'
				<text x="46" y="72"> 'echo $((6 * 7))'
				<text x="22" y="107" fill="#9cf6dd"> '42'
				<text x="22" y="142" fill="#aecaff"> '$'
				<rect x="46" y="125" width="11" height="20" rx="2" fill="#92b9ff">
			else
				<text x="160" y="24" font-size="15" text-anchor="middle"> 'neboot'
				<rect x="12" y="49" width="294" height="36" rx="6" fill="#2452df">
				<path d="M26 60L33 67L26 74" fill="none" stroke="white" stroke-width="2.5">
				<text x="46" y="73"> 'Cascadia'
				<text x="46" y="108" fill="#c2d5fc"> 'OpenRC recovery'
				<text x="46" y="143" fill="#c2d5fc"> 'EFI application'

def branches services
	<g>
		<path d="M147 121V160L250 211L353 160V121M250 211V86" stroke="#b1c6fa" stroke-width="7" stroke-linejoin="round">
		<path d="M147 121V160L250 211L353 160V121M250 211V86" stroke="#3163f4" stroke-width="2.5" stroke-linejoin="round">
		<g fill="white" stroke="#345de4" stroke-width="2">
			<circle cx="250" cy="211" r="5">
			<circle cx="250" cy="163" r="4">
			<circle cx="195" cy="184" r="4">
			<circle cx="305" cy="184" r="4">
		if services
			key(250,69,'DB')
			key(147,119,'API')
			key(353,119,'Web')
		else
			key(250,69,'a.h')
			key(147,119,'a.c')
			key(353,119,'b.c')

def sourceSheet
	<g transform="translate(250 119) matrix(1 .31 -.76 .68 0 0)" stroke-linecap="round" stroke-linejoin="round">
		<path d="M-43-19L-64 1L-43 21M-16-24L-29 26" stroke="#a5bcfb" stroke-width="10">
		<path d="M-43-23L-64-3L-43 17M-16-28L-29 22" stroke="#2857ef" stroke-width="10">
		<path d="M12-28H40M24-14H62M12 0H33M24 14H54M12 28H39" stroke="#386af6" stroke-width="7">
		<path d="M52-28H66M45 0H71" stroke="#8dacf5" stroke-width="7">

def linkSymbol
	<g transform="translate(250 119) matrix(1 -.5 1 .5 0 0)" stroke-width="12" stroke-linecap="round">
		for dy in [5,0]
			<g transform="translate(0 {dy})" stroke=(dy ? '#a6bdf7' : '#2759f5')>
				<path d="M-12-15Q-17-22 -29-22H-42A22 22 0 0 0-42 22H-29Q-17 22-12 15M12-15Q17-22 29-22H42A22 22 0 0 1 42 22H29Q17 22 12 15">
				<path d="M-24 0H24">

const layers = {
	compiler: ['hello.nelua','Compiler','hello.c']
	nebox: ['Commands','nebox','Linux']
	nsh: ['Terminal','nsh','nebox']
	necc: ['Sources','necc','./hello']
	nelinker: ['Objects','nelinker','Executable']
	nebuild: ['Inputs','nebuild','Outputs']
	neboot: ['Boot menu','neboot','UEFI']
	init: ['Services','Theseus','Linux']
}

def device name
	const graph = name == 'init' or name == 'nebuild'
	const screen = name == 'nsh' or name == 'neboot'
	const y = screen ? 250 : 230
	const labels = layers[name]
	<g>
		basePlate()
		<path d="M105 {y}V330M395 {y}V330M250 {y + 89}V402" stroke="#668ce0" stroke-width="1.25" stroke-dasharray="3 5">
		processor(y)
		<g transform="translate(250 {y + 32}) matrix(1 .22 -.6 .66 0 0)" stroke="white" stroke-width="8" stroke-linecap="round" stroke-linejoin="round">
			if name == 'nebox' or name == 'nsh'
				<path d="M-33-23L-11-1L-33 21M1 21H33">
			elif name == 'init'
				<g transform="translate(-5 -8) scale(.9)" stroke="none">
					<rect x="-63" y="-23" width="126" height="46" rx="9" fill="#1946d6" stroke="#749bff" stroke-width="1.5">
					<text font-family=mono font-size="35" font-weight="700" text-anchor="middle" fill="white" y="12"> 'PID 1'
			elif name == 'nebuild'
				<path d="M-38-19L-18 1L-38 21M-8-19L12 1L-8 21M27 21H41">
			elif name == 'neboot'
				<path d="M-26 14L0-12L26 14M0-10V26M-26-26H26">
			elif name == 'nelinker'
				<path d="M-36-18H-21L-3 0H36M-36 18H-21L-3 0M19-17L36 0L19 17">
			elif name == 'necc'
				<path d="M-25-22L23-3L-11 27Z" fill="white">
			else
				<path d="M19-17A26 26 0 1 0 19 17">
		unless graph
			<path d="M105 121V230M395 121V230" stroke="#648bf2" stroke-width="1.25" stroke-dasharray="3 5">
		if name == 'nebox'
			keyboard()
		elif name == 'necc'
			sourceFile(102,77,'.c')
			sourceFile(263,77,'.nelua')
		elif screen
			terminal(name == 'nsh')
		elif graph
			branches(name == 'init')
		else
			glass(119)
			if name == 'compiler'
				sourceSheet()
			else
				linkSymbol()
		caption(graph ? 393 : (name == 'necc' ? 387 : (screen ? 409 : 395)),name == 'nebox' ? 136 : 117,labels[0],false)
		caption(395,y - 2,labels[1],true)
		caption(395,328,labels[2],false)

export def diagram name
	const labels = layers[name]
	<svg html:class="project-art" viewBox="0 0 620 464" width="620" height="464" fill="none" html:role="img" aria-label=labels.join(' · ')>
		materials()
		backdrop()
		device(name)
