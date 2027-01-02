import { intro, results, choices, snippet } from '../project-guide.imba'
import { shellWorkload } from '../project-results.imba'
import { runDate, counter, catalog, reader, launch, benchRoot, revision, source } from '../nebox-results.mjs'
export const title = "nsh · the Nelua shell · spacegho.st/nelua"
export const description = "nsh is nebox's interactive POSIX shell, written in Nelua on nelibc: a line editor with history search and completion, error recovery, and the full POSIX command language checked against dash, in one static binary with no host libc."

export def body
	<div className="page-content">
		intro({
			name: 'nsh'
			kicker: 'Core · Nebox shell'
			title: 'A POSIX shell'
			accent: 'with history.'
			summary: 'Run scripts, search command history and edit a line with vi keys. Nebox includes the shell as nsh and ash, with a separate sh entry for scripts.'
			primary: ['#session','See a session']
			secondary: ['#install','Install nsh','screen']
		})
		results({
			title: 'Shell timings'
			date: "Linux · {runDate}"
			more: ['#shell-loops','All shell results']
			views: [
				shellWorkload('counter','Counter','For nsh to count to 2,000','Four of eleven shells on an i7-9700K. Bars show median time for the same loop. Lower is faster.')
				shellWorkload('catalog','Catalog','For nsh to process the short command catalog','Four of ten shells that printed the expected total on the i7-9700K. Lower is faster.')
			]
		})
		choices('What can I do at the prompt?', [
			['#session','Recall a command','Follow an example that reuses an earlier command and edits it before running it again.']
			['#keys','Edit with shortcuts','Navigate a line, complete a path or search your history without reaching for a mouse.']
			['#install','Set up your shell','Build the static applet, choose your startup file and switch between vi and Emacs editing.']
		])
		<div className="page-details">
			<h2 className="section" id="session"> 'Reuse a command'
			<p> 'Press the Up arrow to recall the previous command. Press Backspace twice, type 24 and press Enter to run the edited line.'
			<figure className="shell-example" aria-labelledby="shell-title">
				<figcaption>
					<span id="shell-title"> 'nsh · Example session'
					<button type="button" id="replay" html:hidden="" aria-controls="screen"> 'Replay'
				<div id="screen">
					<p>
						<span> '$ '
						'echo 42'
						<kbd> 'Enter'
					<p> '42'
					<p>
						<kbd> '↑'
						<kbd> 'Backspace × 2'
						'Type 24'
					<p>
						<span> '$ '
						'echo 24'
						<kbd> 'Enter'
					<p> '24'
			<h2 className="section"> 'How nsh fits into Nebox'
			<p className="blurb">
				<code> "nsh"
				" is the interactive side of "
				<a html:href="/nelua/nebox/"> "nebox"
				"'s "
				<code> "sh"
				": the same POSIX command language, checked against dash case by case, with a line editor, history, completion and a prompt built for everyday use. It is one applet of a static x86-64 binary that links no host libc at all; everything under it, down to "
				<code> "tcgetattr"
				" and "
				<code> "setjmp"
				", is "
				<a html:href="/nelua/nelibc/"> "nelibc"
				"."
			<p className="stats">
				<span>
					<strong> "444"
					" POSIX cases against dash"
				<span>
					<strong> "24"
					" pseudo-terminal sessions"
				<span>
					<strong> "1,788,432 bytes"
					" for all 89 applets in this November build"
				<span>
					<strong> "nm -u"
					" empty"
				<span> "recorded 2026-11-07"
			<h2 className="section"> "What it does"
			<div className="grid">
				<article className="card card-core">
					<h3> "The line editor"
					<p> "Its own editor, in Nelua: lines that wrap past the terminal width redraw correctly, the cursor moves by UTF-8 character, consecutive kills join into one entry as in readline, and pasted text arrives whole through bracketed paste instead of being run line by line."
				<article className="card card-core">
					<h3> "History"
					<p>
						"Every command, multi-line ones included, goes to "
						<code> "~/.local/state/nsh/history"
						" (or "
						<code> "$HISTFILE"
						") as it runs, so a crash loses nothing. Up and Down walk it; Ctrl-R searches it incrementally. A line equal to the one before, or starting with a space, is not kept."
				<article className="card card-core">
					<h3> "Completion"
					<p>
						"Tab completes commands in command position (built-ins, functions, aliases, reserved words and everything on "
						<code> "PATH"
						"), file names elsewhere (with "
						<code> "~"
						", directories ending in "
						<code> "/"
						", special characters escaped) and "
						<code> "$NAME"
						"s. A second Tab lists the candidates in columns."
				<article className="card">
					<h3> "Mistakes don't end the session"
					<p>
						"A syntax error, a failed expansion such as "
						<code> "$\{x?}"
						", or an error in a special built-in returns to the prompt with status 2, as POSIX requires of an interactive shell. Ctrl-C ends what is being typed or run; SIGTERM and SIGQUIT are ignored by the shell, never by its children."
				<article className="card">
					<h3> "Prompts that compute"
					<p>
						<code> "PS1"
						" gets parameter, command and arithmetic expansion before each prompt, then "
						<code> "!"
						" becomes the history number. The default shows the directory's name in colour, "
						<code> "~"
						" at home, and "
						<code> "#"
						" for root. "
						<code> "PS2"
						" marks continuation lines and here-documents."
				<article className="card card-core">
					<h3> "Job control"
					<p>
						"Every pipeline gets its own process group and the foreground one owns the terminal. Ctrl-Z stops it and hands the terminal back with the shell's own modes; "
						<code> "fg"
						" restores the job's modes and continues it, "
						<code> "bg"
						" lets it run behind you, and "
						<code> "jobs"
						", "
						<code> "kill %1"
						" and "
						<code> "wait %vim"
						" name jobs by number, prefix or substring. Finished background jobs are reported before the next prompt, and leaving with stopped jobs warns first."
				<article className="card">
					<h3> "The whole POSIX language"
					<p>
						"Pipelines, lists, subshells, functions, "
						<code> "case"
						" and loops, every redirection and here-document form, aliases, all parameter expansions, command substitution, 64-bit arithmetic, traps, "
						<code> "set -e"
						" and the special and regular built-ins, compared with dash 0.5.12 in 444 cases."
			<h2 className="section" id="keys"> "Keys"
			<p className="lead"> "Redraw accounts for wide characters and combining marks. Cursor motion follows Unicode code points."
			<dl className="keys">
				<dt> "Ctrl-A, Ctrl-E, Home, End"
				<dd> "start and end of the line"
				<dt> "Ctrl-B, Ctrl-F, ←, →"
				<dd> "back and forward a character"
				<dt> "Alt-B, Alt-F, Ctrl-←, Ctrl-→"
				<dd> "back and forward a word"
				<dt> "Ctrl-K, Ctrl-U, Ctrl-W, Alt-D, Alt-Backspace"
				<dd> "kill to the end, to the start, the previous blank-separated word, the next word, the previous word"
				<dt> "Ctrl-Y"
				<dd> "yank the last kill"
				<dt> "Ctrl-T"
				<dd> "transpose characters"
				<dt> "Ctrl-P, Ctrl-N, ↑, ↓"
				<dd> "previous and next history entry"
				<dt> "Ctrl-R"
				<dd> "incremental reverse search; Ctrl-R again for older matches, Enter runs, Ctrl-G cancels"
				<dt> "Tab"
				<dd> "complete; a second Tab lists the candidates"
				<dt> "Ctrl-L"
				<dd> "clear the screen"
				<dt> "Ctrl-C, Ctrl-D"
				<dd> "discard the line; exit on an empty line"
				<dt> "Ctrl-Z"
				<dd>
					"stop the foreground job; "
					<code> "fg"
					" and "
					<code> "bg"
					" continue it"
			<h2 className="section"> "Resource limits"
			<p className="lead">
				"Run "
				<code> "ulimit -Sn"
				" to show the soft open-file limit, "
				<code> "ulimit -Hn"
				" to show the hard limit, or "
				<code> "ulimit -a"
				" to see all limits. Changes apply to the current shell and its children."
			<h2 className="section" id="install"> "Install"
			snippet('Shell', "git clone https://github.com/Spaceghost/nelibc\nmake -C nelibc lib-standalone-zig\ngit clone https://github.com/Spaceghost/nebox\nmake -C nebox NELIBC=../nelibc\nmkdir -p ~/.local/bin\nln -s \"$PWD/nebox/build/nebox\" ~/.local/bin/nsh\nln -s nsh ~/.local/bin/ash\n~/.local/bin/nsh")
			<p>
				<code> "ash"
				" is a compatibility name for "
				<code> "nsh"
				". Both share their startup file and command history. The shell keeps the name you invoked in "
				<code> "$0"
				". Scripts that depend on BusyBox-specific syntax may need changes."
			<p className="note">
				"Configuration goes in "
				<code> "~/.config/nsh/rc"
				" (run at startup as "
				<code> "ENV"
				"; plain shell). "
				<code> "sh -i"
				" is the same shell with POSIX defaults: "
				<code> "PS1='$ '"
				" and "
				<code> "~/.sh_history"
				"."
			<h2 className="section"> "History and vi editing"
			<ul>
				<li>
					<code> "fc -l"
					" lists command history. "
					<code> "fc -s"
					" recalls a command by number or prefix, with optional text substitution. "
					<code> "fc -e"
					" opens selected commands in an editor and runs the edited text."
				<li>
					<code> "set -o vi"
					" enables vi editing. Press Escape for command mode. Move, recall history, delete, change, yank, put or undo. "
					<code> "set -o emacs"
					" restores Emacs keys."
			<h2 className="section" id="shell-loops"> "A 2,000-iteration shell loop"
			<p> "{runDate} · Eleven shells counted to 2,000. The median for nsh was {counter.nsh.toFixed(3)} ms. Dash took {counter.dash.toFixed(3)} ms, BusyBox ash {counter.busybox.toFixed(3)} ms, GNU Bash {counter.bash.toFixed(3)} ms, Toybox sh {counter.toybox.toFixed(3)} ms and RustBox sh {counter.rustbox.toFixed(3)} ms."
			<p> "Ten shells ran a second script using case patterns, variable lengths and arithmetic to reach 336. The median for nsh was {catalog.nsh.toFixed(3)} ms, BusyBox ash {catalog.busybox.toFixed(3)} ms and GNU Bash {catalog.bash.toFixed(3)} ms."
			<p> "Each process started fresh on one i7-9700K core and printed the expected result. Both comparisons used Nebox {revision}, two warmups and 30 measured rounds."
			<p className="upstream-links">
				<a href="/nelua/shootouts/#nsh-counter"> "All eleven counter timings"
				<a href="/nelua/shootouts/#nsh-catalog"> "Catalog timings"
				<a href="{benchRoot}nsh-counter/samples.csv"> 'Counter samples (CSV)'
				<a href="{benchRoot}nsh-catalog/samples.csv"> 'Catalog samples (CSV)'
				<a href="https://github.com/Spaceghost/nebox/commit/{source}"> 'Tested revision'
				<a href="https://github.com/evaitl/rustbox/issues/4"> "RustBox catalog issue"
			<h2 className="section" id="shell-time"> "Shell startup and catalog processing"
			<p> "The November replay runs the sh entry point in the same binary. On {runDate}, printing 42 took {launch.updated.toFixed(3)} ms versus {launch.dash.toFixed(3)} ms with dash. Reading the 439-line BusyBox catalog and counting its five sha-prefixed names took {reader.updated.toFixed(3)} ms versus {reader.dash.toFixed(3)} ms. These are medians from 12 interleaved rounds on the same core."
			<p className="upstream-links">
				<a href="{benchRoot}shell.csv"> "Current samples (CSV)"
				<a href="{benchRoot}legacy.json"> "Fixture hashes and medians"
				<a href="/nelua/assets/core-shootout.zip"> "November samples (ZIP)"
				<a href="/nelua/assets/ecosystem-20261121/shell.py"> "Replay script"
				<a href="/nelua/assets/ecosystem-20261121/summary.csv"> "21 November quartiles and ranges"
			<div className="actions">
				<a className="button" html:href="https://github.com/Spaceghost/nebox/tree/master/src/nebox/sh"> "Shell source"
				" "
				<a className="button button-ghost" html:href="https://github.com/Spaceghost/nebox/blob/master/tests/sh_interactive.py"> "Terminal tests"

export def footerLinks
	<div className="footer-links">
		<a html:href="https://github.com/Spaceghost/nebox"> "Spaceghost/nebox"
