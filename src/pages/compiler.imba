import { intro, results, choices, snippet } from '../project-guide.imba'
import { readFileSync } from 'node:fs'
export const title = "Nelua compiler fork · spacegho.st/nelua"
export const description = "Spaceghost/nelua: upstream Nelua plus variants, optionals, an exhaustive match statement, owned records with move, closures, structured compile-time evaluation, opt-in native Lua-style table libraries, const pointers, a compiler-enforced freestanding pragma, Bend2 embedding and CUDA dispatch, cross-compilation with --target and nelua-bindgen."

const frontendTimings = [
	["Check syntax · extension tour", "32.50", "32.30", "1.006×"]
	["Emit C · hello world", "41.06", "40.69", "1.009×"]
	["Emit C · matrix multiplication", "175.55", "173.02", "1.015×"]
	["Emit C · standard library test suite", "1,847.48", "1,801.25", "1.026×"]
	["Emit C · 2,048 runtime assertions (synthetic)", "193.97", "193.02", "1.005×"]
]

const compilerPassRows = [
	["Hello world · compile", "68.95", "69.29", "64.44"]
	["Hello world · run", "0.34", "0.35", "0.35"]
	["Matrix multiplication · compile", "766.23", "757.87", "742.55"]
	["Matrix multiplication · run", "29.61", "29.57", "29.50"]
]

def compileView label, caption, row
	return {
		label, caption
		rows: [['Fork · c95493e',row[2]],['Earlier fork',row[1]],['Upstream',row[3]]]
		note: 'Median of 15 rounds on an i5-10400 with GCC 15.2.0. Each build includes generating C, compiling and linking. Lower is faster.'
	}

export def body
	<div className="page-content">
		intro({
			name: 'compiler'
			kicker: 'Core · Nelua compiler'
			title: 'Write Nelua.'
			accent: 'Generate C.'
			summary: 'Write typed code with Lua syntax and compile it to C. This fork adds optionals, pattern matching, Bend2 integration and checks for programs that run without a standard library.'
			primary: ['#install','Install Nelua']
			secondary: ['/nelua/studio/','Try in Studio','screen']
		})
		results({
			title: 'Release build time'
			date: 'Linux · 22 Nov 2026'
			more: ['#release-timing','Build and run times']
			views: [
				compileView('Hello world','To build the hello world executable with the fork',compilerPassRows[0])
				compileView('Matrix multiply','To build the matrix multiplication executable with the fork',compilerPassRows[2])
			]
		})
		choices('What can you do with the fork?', [
			['#optionals','Handle missing values','Mark a value as optional, then give it a fallback or return early when it is missing.']
			['/nelua/compiler/comptime/','Compute data at build time','Turn a function into a lookup table that ships inside your program.']
			['#freestanding','Build without a runtime','Have the compiler flag heap dependencies before you boot a kernel or firmware image.']
		])
		<div className="page-details">
			<h2 className="section" id="bend2"> 'Call Bend from Nelua'
			<p className="lead">
				'Keep your application in Nelua. Give a Bend function a typed signature, or write a sum in Nelua and let the compiler turn it into a parallel reduction.'
			<div className="grid">
				<article className="card card-core">
					<h3> 'Nelua → Bend'
					<p> 'Call a function by name. Pass a number by value or copy text, bytes or a vector across the boundary.'
					<a href="/nelua/compiler/syntax-extensions/#call-bend-from-nelua"> 'Start with a CPU call →'
				<article className="card card-core">
					<h3> 'Bend → Nelua'
					<p> 'Let Bend ask your application for a value. A short C adapter connects a Bend IO effect to an exported Nelua function.'
					<a href="/nelua/compiler/syntax-extensions/#call-nelua-from-bend"> 'Follow the round trip →'
				<article className="card card-core">
					<h3> 'Bend → CUDA'
					<p> 'Mark a call for an NVIDIA GPU, or use an input threshold to keep small jobs on the CPU.'
					<a href="/nelua/compiler/syntax-extensions/#cuda-execution"> 'See the CUDA kernel →'
			<p className="lead">
				<a href="/nelua/examples/life/"> 'Try Bend in the browser →'
				' Call a Bend rule from Imba and compare the same board in Nelua WebAssembly and WebGPU.'
			<h3> 'One sum, two execution paths'
			<p>
				'This loop adds the squares of the integers from zero up to, but excluding, the input. For 10 the result is 285. The '
				<code> 'gpu_at(1, 4096)'
				' annotation makes CUDA eligible when the first argument reaches 4,096. The cutoff is illustrative.'
			snippet('Nelua · automatic dispatch', "#syntax 'syntax.bend2'\n\nbend2 nelua (sum_squares gpu_at(1, 4096)) do\n  local function sum_squares(n: uint32): uint32\n    local total: uint32 = 0\n    for i: uint32 = 0, < n do\n      total = total + (i * i)\n    end\n    return total\n  end\nend\n\nassert(sum_squares(10) == 285)\nprint(sum_squares(4096))")
			<p className="small muted">
				'Use the fork’s C backend on Linux with the Bend version required by your checkout (2.0.40 at 3c6ac095). For GPU dispatch, build with Clang 19 or newer and CUDA 12 or 13 headers. Automatic mode falls back to CPU when CUDA is unavailable. The sum wraps at 32 bits.'
			<p className="meta">
				<a href="/nelua/compiler/syntax-extensions/#write-nelua-and-run-it-through-bend2"> 'Supported Nelua syntax'
				<a href="/nelua/compiler/syntax-extensions/#automatic-cpu-and-gpu-dispatch"> 'Force CPU or GPU'
				<a href="https://github.com/Spaceghost/nelua/tree/master/examples/bend2"> 'Example programs'
			<h2 className="section" id="compiler-fork"> 'How the fork tracks upstream'
			<p className="blurb">
				<a html:href="https://github.com/Spaceghost/nelua"> "Spaceghost/nelua"
				" is a fork of "
				<a html:href="https://github.com/edubart/nelua-lang"> "edubart/nelua-lang"
				" at commit "
				<code> "a584505"
				" (2025-06-24). Each addition lands with specs in "
				<code> "spec/"
				" and a section in the docs, and compiles to ordinary C. Under "
				<code> "pragmas.nogc"
				", generated string and container operations use normal allocator rules; "
				<code> "pragmas.freestanding"
				" continues to reject heap-dependent operations. The guide "
				<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/fork.md"> "What this fork adds"
				" walks through each one with examples."
			<p className="stats">
				<span>
					<strong> "Upstream base"
					" a584505 · 2025-06-24"
				<span>
					<strong> "610 specs passed"
					" · 2026-11-22"
				<span>
					<strong> "Fork revision "
					<code> "c95493e"
			<p>
				<a href="/nelua/necc/"> 'necc'
				' packages this frontend with a standalone Linux toolchain.'
			<h2 className="section" id="features"> "What the fork adds"
			<p className="lead">
				"Everything below is opt-in syntax, libraries or tooling. Code written for upstream Nelua compiles unchanged. The first five are language features that fit together: variants and optionals carry \"one of these\" data, "
				<code> "match"
				" takes it apart safely, ownership keeps resources from being released twice, and closures let the standard algorithms take a function."
			<div className="grid">
				<article className="card card-core" html:id="variants">
					<h3> "Variants"
					<p>
						"One value out of a fixed list of types, with a tag that remembers which. Written "
						<code> "variant(A, B)"
						" or "
						<code> "A|B"
						" through "
						<code> "require 'variant'"
						". A variant is a plain record (a "
						<code> "uint8"
						" tag and a C union), so it lives in arrays and other records and costs no allocation."
					snippet('Nelua', "require 'variant'\nlocal Token = @variant(integer, string, boolean)\nlocal t: Token = 42\nprint(t == 42, t:is(integer))   -- true  true\nt = 'end'\nprint(t:get(string))            -- end")
					<p className="meta">
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/fork.md#variants"> "guide "
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/overview.md#variant"> "overview "
				<article className="card card-core" html:id="optionals">
					<h3> "Optionals"
					<p>
						"A value or nothing: "
						<code> "T?"
						" or "
						<code> "optional(T)"
						" through "
						<code> "require 'optional'"
						". "
						<code> "orelse"
						" unwraps with a lazily evaluated default, "
						<code> "if local x = e then"
						" tests and binds in one step, and the postfix "
						<code> "?"
						" turns an empty optional, a null pointer or a stdlib "
						<code> "(value, errmsg)"
						" failure into an early return. "
						<code> "*T?"
						" stays the size of a pointer."
					snippet('Nelua', "require 'optional'\nrequire 'io'\nlocal function find(k: integer): integer?\n  if k == 1 then return 10 end\n  return nil\nend\nlocal a = find(1) orelse 0          -- 10\nif local x = find(2) then print(x) end\nlocal function open_all(p: string): integer?\n  local f = io.open(p)?             -- returns empty on failure\n  return 1\nend")
					<p className="meta">
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/fork.md#optionals"> "guide "
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/overview.md#optional"> "overview "
				<article className="card card-core" html:id="match">
					<h3>
						<code> "match"
					<p>
						"Dispatch on the held type of a variant or an optional. Without "
						<code> "else"
						" every member and "
						<code> "nil"
						" must be covered, so adding a member to a variant turns every unfinished "
						<code> "match"
						" into a compile error that lists what is missing. "
						<code> "case local x: T"
						" binds a copy, "
						<code> "case local x: *T"
						" a reference into the subject, which is matched in place. The whole statement is lowered at compile time to one C "
						<code> "switch"
						" on the tag: no runtime code, no call, no allocation."
					snippet('Nelua', "local Shape = @variant(integer, string)\nlocal shapes: [2]Shape = \{7, 'square'}\nmatch shapes[0] do\ncase local r: *integer then $r = $r * 2   -- writes into shapes[0]\ncase local name: string then print(name)\ncase nil then print('empty')\nend")
					<p className="meta">
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/fork.md#match"> "guide "
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/overview.md#variant"> "overview "
				<article className="card card-core" html:id="ownership">
					<h3>
						"Owned records and "
						<code> "move"
					<p>
						"A record that releases something in "
						<code> "__close"
						" can be marked "
						<code> "<owned>"
						". Its values are then affine: copying an lvalue needs the "
						<code> "move"
						" builtin (which zeroes the source), a moved variable cannot be read until it is assigned again, and the check follows the control flow through branches, loops and early exits. Records with owned fields and arrays of owned values are owned implicitly; pointers never move. "
						<code> "vector"
						", "
						<code> "sequence"
						" and "
						<code> "hashmap"
						" of owned values own their elements: values move in and out, and whatever the container drops ("
						<code> "clear"
						", "
						<code> "remove"
						"/"
						<code> "erase"
						", a shrinking "
						<code> "resize"
						", "
						<code> "destroy"
						") is closed. Everything is checked at compile time and costs nothing at run time."
					snippet('Nelua', "local Buf <owned> = @record\{data: pointer, size: usize}\nlocal a = Buf.create(16)\nlocal c = move(a)   -- `a` is zeroed; reading it now is an error\na = Buf.create(8)   -- live again\ninspect(&amp;a)         -- lending a pointer is not a move")
					<p className="meta">
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/fork.md#ownership-and-move"> "guide "
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/overview.md#ownership"> "overview "
				<article className="card card-core" html:id="closures">
					<h3> "Closures"
					<p>
						"Anonymous and nested functions can capture the enclosing locals. The compiler turns the function into a "
						<em> "closure record"
						" holding a copy of each captured variable and a "
						<code> "__call"
						" metamethod, so the value is a plain record that works without the GC and can be returned or stored. Annotate it "
						<code> "<byref>"
						" to capture pointers instead and mutate the enclosing variables; such a closure must not outlive its frame."
					snippet('Nelua', "local function make_adder(n: integer)\n  return function(x: integer): integer return x + n end\nend\nprint(make_adder(2)(1))   -- 3\n\nlocal total = 0\nlocal function add(v: integer) <byref> total = total + v end\nadd(4) add(6)             -- total == 10")
					<p className="meta">
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/fork.md#closures"> "guide "
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/overview.md#closures"> "overview "
				<article className="card card-core" html:id="tables">
					<h3> "Native Lua-style tables"
					<p> "Two opt-in libraries for different jobs. Both compile to native code without a Lua VM or new table syntax."
					<h4> "Known types: use the existing hashmap"
					<p>
						<code> "require 'typedluatable'"
						" gives you a table with one key type, one value type and an explicit allocator. "
						<code> "get"
						" returns an optional: present "
						<code> "false"
						" is not missing. "
						<code> "peek"
						" reads without inserting; setting "
						<code> "nil"
						" deletes. Growth can fail without changing existing entries."
					snippet('Nelua', "require 'typedluatable'\nrequire 'allocators.general'\n\nlocal Flags = @TypedLuaTable(int64, boolean, GeneralAllocator)\nlocal flags <close> = Flags.make(general_allocator)\nassert(flags:set(92, false))\nassert(flags:get(92):has() and not flags:get(92):get())\nassert(flags:set(92, nil) and flags:peek(92) == nil)")
					<p> "The typed facade mixes integer keys up to 64 bits by default so IDs that share low bits spread across buckets. You can supply your own hash; raw hashmap defaults are unchanged. Strings are borrowed, so keep their bytes alive and indexed keys unchanged."
					<h4> "Mixed or bounded: use the tagged table"
					<p>
						<code> "require 'luatable'"
						" supports integer and string keys in the same table, with tagged scalar values. "
						<code> "LuaTable(Allocator)"
						" owns copies of string keys and values; strings returned by reads are borrowed. The integer key "
						<code> "1"
						" and string key "
						<code> "'1'"
						" stay distinct."
					snippet('Nelua', "require 'luatable'\nrequire 'allocators.general'\n\nlocal Mixed = @LuaTable(GeneralAllocator)\nlocal row <close> = Mixed.make(general_allocator)\nassert(row:set(LuaKey.integer(1), LuaValue.boolean(false)))\nassert(row:set(LuaKey.string('1'), LuaValue.integer(42)))\nassert(row:get(LuaKey.string('1')).data.i == 42)\nassert(not row:get(LuaKey.integer(1)):truthy())")
					<p>
						"Use "
						<code> "FixedLuaTable(N)"
						" for a small bounded table: slots are inline, no allocator is needed, and strings are borrowed. A tested local fixed-key lookup optimized down to its scalar input. A separate growable typed table used bounded arena allocations in a Linux x86-64 executable with no C runtime; that is not a bare-metal test."
					<p className="meta">
						<a html:href="https://github.com/Spaceghost/nelua/blob/50dd2e3359164c280651a58126e6de3a3a0c6470/docs/design/typed-lua-tables.md"> "typed table guide"
						<a html:href="https://github.com/Spaceghost/nelua/blob/50dd2e3359164c280651a58126e6de3a3a0c6470/docs/design/native-lua-tables.md"> "mixed and fixed table guide"
						<a html:href="https://github.com/Spaceghost/nelua/blob/50dd2e3359164c280651a58126e6de3a3a0c6470/tests/typedluatable/check_freestanding.sh"> "freestanding proof"
				<article className="card card-core" html:id="comptime">
					<h3> "Compile-time evaluation"
					<p>
						<code> "comptime(f(args))"
						" runs an ordinary Nelua function inside the compiler and folds its result into the program: scalars, strings, and arrays or records as C static initializers. Named "
						<code> "<comptime>"
						" record configs can be reused across calls, including nested records and arrays. A function marked "
						<code> "<comptime>"
						" is evaluated at every call and never emitted to C. The sandbox keeps C semantics (integer widths, unsigned division, "
						<code> "float32"
						" rounding) and is bounded in steps and depth; it does not execute target memory or perform I/O."
					snippet('Nelua', "local function crc32_table(): [256]uint32\n  local t: [256]uint32\n  for i: uint32 = 0, 255 do\n    local c: uint32 = i\n    for _ = 1, 8 do\n      if c &amp; 1 == 1 then c = 0xEDB88320 ~ (c >> 1) else c = c >> 1 end\n    end\n    t[i] = c\n  end\n  return t\nend\nlocal CRC = comptime(crc32_table())   -- a static table in the C output\nprint(CRC[1])                         -- 1996959894")
					<p className="meta">
						<a html:href="/nelua/compiler/comptime/"> "full guide "
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/comptime.md"> "compiler docs "
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/overview.md#compile-time-function-evaluation"> "overview "
				<article className="card card-core" html:id="syntax">
					<h3> "Syntax extensions"
					<p>
						"A top-level "
						<code> "#syntax"
						" directive extends the grammar for the rest of its file. Builders turn each form into ordinary Nelua before type checking. The opt-in library now includes control flow, lazy conditional expressions, concise functions and closures, destructuring, scoped resources, typed vector comprehensions, grouped numbers, byte strings and alternative operators, alongside compound assignment, pipes and interpolation. Load individual modules or the complete "
						<code> "syntax.all"
						" pack; use "
						<code> "syntax.use"
						" to compose your own reusable packs."
					snippet('Nelua', "#syntax 'syntax.all'\nrequire 'string'\nrequire 'vector'\n\nlocal double = fn(x: integer) => x * 2\nlet [first, _, third] = (@[3]integer)\{10, 20, 30}\nlocal total = 0\ntimes 3 as i do total += i end\nlocal label = choose total == 6 then 'ready' else 'waiting' end\nprint($\"\{label}: \{total |> double}, \{first + third}\") -- ready: 12, 40\n\nusing squares = collect(integer; i = 1, 8 when i % 2 == 0 => i * i) do\n  print(squares[0], squares[3])                      -- 4, 64\nend")
					<p> "Each extension remains file-scoped and keeps normal type, ownership and lifetime checks. The full guide covers every module, evaluation rules, precedence, templates, diagnostics and the builder API, with a runnable tour."
					<p className="meta">
						<a html:href="/nelua/compiler/syntax-extensions/"> "full guide "
						<a html:href="/nelua/compiler/syntax-extensions/#embed-bend2"> "embed Bend2 "
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/syntax-extensions.md"> "compiler docs "
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/examples/syntax_tour.nelua"> "runnable tour "
				<article className="card card-core" html:id="const">
					<h3> "Const pointers"
					<p>
						<code> "*const T"
						" maps to C "
						<code> "const T*"
						". Reads through it are read-only, "
						<code> "*T"
						" converts to it implicitly, and dropping "
						<code> "const"
						" needs an explicit cast. It is what most C APIs take, so nelibc and generated bindings can state their intent and have the compiler check it."
					<p className="meta">
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/fork.md#const-pointers"> "guide "
				<article className="card card-core" html:id="freestanding">
					<h3>
						<code> "pragmas.freestanding"
					<p>
						"A compiler-enforced runtime-free profile. It implies "
						<code> "nogc"
						" and "
						<code> "noentrypoint"
						", traps on abort, and rejects heap, process, stdio and "
						<code> "main"
						" symbols at compile time. nelibc's host profile and Drift's kernel drivers build on it; the guarantee is in the emitted C and the linked symbols, not in a convention."
					<p>
						"The neboot loader uses this profile to export "
						<code> "efi_main"
						" and describe firmware tables as Nelua records. It marks the entry point and the protocol function pointer types with "
						<code> "ms_abi"
						" so the generated C preserves the x86-64 UEFI calling convention."
					<p className="meta">
						<a html:href="/nelua/neboot/"> "neboot walkthrough "
						<a html:href="/nelua/learn/runtime-free/"> "runtime-free guide "
				<article className="card card-core" html:id="target">
					<h3>
						<code> "--target <triple>"
					<p>
						"Cross compile with clang or "
						<code> "zig cc"
						". The triple reaches the type-size probe, the cache hash and the compile, so a build for another architecture never reuses the host's cached sizes."
				<article className="card card-core" html:id="bindgen">
					<h3>
						<code> "tools/nelua-bindgen"
					<p>
						"Generates "
						<code> "<cimport>"
						" bindings from C headers with libclang: integer, pointer, array, struct, union, enum and function types, "
						<code> "const"
						" kept as "
						<code> "*const T"
						", string and numeric macros as constants, opaque and forward-declared structs. "
						<code> "--match"
						"/"
						<code> "--exclude"
						" select symbols, "
						<code> "--opaque"
						" and "
						<code> "--enum-using"
						" shape types, "
						<code> "--nullable-returns REGEX"
						" wraps pointer-returning functions in "
						<code> "*T?"
						", and a JSON "
						<code> "--config"
						" prepends or appends hand-written text."
					<p className="meta">
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/tools/nelua-bindgen/README.md"> "tool README "
				<article className="card card-core" html:id="c-header">
					<h3> "Generate a C header"
					<p>
						<code> "--print-c-header"
						" emits declarations and the types they use for functions and variables marked "
						<code> "<cexport>"
						". Include the header from C or C++ and link the Nelua object into your application."
					snippet('Shell', "nelua --print-c-header component.nelua > component.h\nnelua -B -o component.o component.nelua")
					<p>
						"Use the same target and compile-time options for both commands. Give exports stable C names with "
						<code> "<cexport 'name'>"
						"."
					<p className="meta">
						<a html:href="/nelua/studio/?example=export"> "Generate a header in Compiler Studio "
						<a html:href="/nelua/examples/workshop/#nullable-c-header"> "See it in the workshop "
						<a html:href="/nelua/learn/runtime-free/#generate-the-host-header"> "Read the integration guide "
				<article className="card card-core" html:id="libraries">
					<h3> "Libraries from nelua-batteries"
					<p>
						<code> "algorithm"
						" (introsort, heapsort, "
						<code> "removeif"
						", "
						<code> "packn"
						"/"
						<code> "unpackn"
						"), "
						<code> "heapqueue"
						" (an owned binary-heap priority queue) and "
						<code> "tuple"
						" were brought over from "
						<a html:href="https://github.com/edubart/nelua-batteries"> "edubart/nelua-batteries"
						" and adapted to the fork's rules: no hidden copies of owned values, "
						<code> "*const"
						" where nothing is written."
					<p className="meta">
						<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/libraries.md#algorithm"> "library reference "
				<article className="card">
					<h3> "Toolchain and editor support"
					<p>
						"Tree-sitter and TextMate grammars under "
						<code> "tools/"
						" (the Tree-sitter scanner is itself written in Nelua) know the fork's added syntax: "
						<code> "*const T"
						", "
						<code> "A|B"
						", "
						<code> "T?"
						", "
						<code> "expr?"
						", "
						<code> "orelse"
						", "
						<code> "if local"
						", anonymous "
						<code> "function"
						" expressions and "
						<code> "match"
						". A compact C codegen profile for distributable output, and a binary cache that also hashes imported C sources so a changed header rebuilds."
			<h2 className="section" id="install"> "Install"
			<p className="lead"> "Nelua needs Git, a C compiler and make. The fork builds the same way upstream does."
			snippet('Shell', "git clone https://github.com/Spaceghost/nelua\ncd nelua\nmake\nsudo make install   # or: make install PREFIX=$HOME/.local\nnelua --version")
			<p className="note">
				"Nelibc CI and the Nebox container builds pin the fork at "
				<code> "dabbd9ef"
				". The "
				<a href="/nelua/nelibc/#integration-gate"> "2 January 2027 Nelibc integration run"
				" also used "
				<a href="https://github.com/Spaceghost/nelua/commit/3c6ac0956149655597f67ecad17348a1ae6a1618"> "3c6ac095"
				" and ran the compiler on a Lua interpreter linked against standalone Nelibc."
			<h2 className="section" id="ftlc"> 'Compile with FTLC'
			<p>
				'On Linux x86-64, Nelua can use '
				<a href="https://github.com/rysana-os/ftlc"> 'FTLC'
				' to compile the C it generates and link a static program. With both compilers on your path, try this small example.'
			snippet('Shell', "cat > hello.nelua <<'EOF'\nprint(\"Nelua and FTLC\")\nEOF\nnelua -r --cc ftlc \\\n  -o hello hello.nelua\n./hello")
			<p>
				'To use Nelibc as well, run the following in a '
				<a href="https://github.com/Spaceghost/nelibc"> 'Nelibc checkout'
				'. The program calls the archive’s case-insensitive comparison function. It prints zero because the two strings match when case is ignored.'
			snippet('Shell', "make lib-ftlc\ncat > app.nelua <<'EOF'\nlocal function\n  nelibc_strcasecmp(\n    a: cstring, b: cstring\n  ): cint <cimport> end\n\nprint(nelibc_strcasecmp(\n  'NElibc', 'nelibc'\n))\nEOF\n\nlib=build/libnelibc-ftlc.a\nnelua -r --cc ftlc \\\n  --ldflags=\"$lib\" \\\n  -o app app.nelua\n./app")
			<p className="note">
				'Tested on 27 December 2026 with the fork at '
				<a href="https://github.com/Spaceghost/nelua/commit/3c6ac0956149655597f67ecad17348a1ae6a1618"> '3c6ac095'
				' and FTLC 0.4.26. Its default x86-64 target requires AVX2. See '
				<a href="/nelua/nelibc/#ftlc"> 'FTLC setup and coverage'
				' or '
				<a href="/nelua/nelibc/#compilers"> 'compare six C builds'
				'.'
			<h2 className="section" id="linux-arm64"> 'Linux ARM64'
			<p>
				'Download the prebuilt compiler for 64-bit ARM Linux (AArch64). Extract the archive, open the extracted directory, and run '
				<code> './nelua --version'
				'. Install GCC to compile Nelua programs.'
			<div className="actions">
				<a className="button" href="https://github.com/Spaceghost/nelua/releases/download/latest/nelua-linux-aarch64-latest.tar.xz"> 'Download for Linux ARM64'
			<p> 'To build from source on an ARM64 Linux machine, install Git, Make, and GCC, then run these commands:'
			snippet('Shell', "git clone https://github.com/Spaceghost/nelua.git\ncd nelua\nmake\n./nelua examples/helloworld.nelua")
			<p>
				'For related ARM64 tooling, see the '
				<a href="/nelua/nelibc/#linux-arm64"> 'Nelibc runtime tests'
				', '
				<a href="/nelua/necc/#aarch64"> 'NeCC freestanding builds'
				', '
				<a href="/nelua/nelinker/#aarch64"> 'Nelinker static executables'
				', and '
				<a href="/nelua/neboot/#aarch64"> 'Neboot UEFI support'
				'. Nelgop can capture a frame in AArch64 UEFI and decode the serial stream on Linux.'
			<h2 className="section" id="release-timing"> "Release compilation and generated programs"
			<p> "On 22 November 2026 both fork revisions and upstream used the same interpreter binary, input files and GCC 15.2.0 on logical CPU 3 of an Intel Core i5-10400. Each release build regenerates C, invokes GCC and links a new executable. Each runtime sample starts a fresh process."
			<div className="table-wrap" html:tabindex="0">
				<table>
					<thead>
						<tr>
							<th scope="col"> "Workload"
							<th scope="col"> "Fork before · 0f29b8f (ms)"
							<th scope="col"> "Fork updated · c95493e (ms)"
							<th scope="col"> "Upstream · a584505 (ms)"
					<tbody>
						for row in compilerPassRows
							<tr>
								<th scope="row"> row[0]
								<td className="num"> row[1]
								<td className="num"> row[2]
								<td className="num"> row[3]
			<p> "Fifteen shuffled rounds followed a warm-up. The matrix build improved by 8.36 ms. The fork still took 15.32 ms longer than upstream. Every matrix executable printed the same result."
			<p> "The updated compiler builds ownership diagnostics only on an error and reuses empty ownership snapshots. A vector or hash map whose elements need no cleanup also emits no cleanup helper. The matrix program previously emitted four such empty helpers."
			<details id="release-samples">
				<summary> 'Individual release samples, wall and child CPU time (ms)'
				<p> 'control = 0f29b8f, candidate = c95493e, upstream = a584505. Round zero is the warm-up.'
				<pre html:tabindex="0"> readFileSync('src/content/release-pair.csv', 'utf8').trimEnd()
			<details>
				<summary> 'Isolating ownership analysis · 15 pairs'
				<p> 'With just the ownership analyzer changes enabled, emitting the standard-library test suite fell from 1,847.48 to 1,801.25 ms. The compiler produced byte-identical C for every input in this comparison.'
				<pre html:tabindex="0"> readFileSync('src/content/ownership.csv', 'utf8').trimEnd()
			<details>
				<summary> 'Earlier i7-11700F release study · 7 pairs'
				<p> 'At 0f29b8f the fork built the matrix program in 516.77 ms and upstream took 489.60 ms. Both programs ran in 15.65 ms. This study used GCC 16.2.1 and logical CPU 3.'
				<pre html:tabindex="0"> readFileSync('src/content/compiler-release.csv', 'utf8').trimEnd()
			<h2 className="section" id="performance"> 'Frontend compile times'
			<p> 'On 22 November we isolated the analyzer changes in c95493e. Each compiler used the 0f29b8f standard library. Fifteen alternating pairs used fresh processes on an Intel Core i5-10400, with both revisions taking turns at the same path. The table gives median wall times.'
			<div className="table-wrap" html:role="region" aria-label="Median frontend wall time in milliseconds" html:tabindex="0">
				<table>
					<thead>
						<tr>
							<th scope="col"> 'Workload'
							<th className="num" scope="col"> '0f29b8f (ms)'
							<th className="num" scope="col"> 'Analyzer update (ms)'
							<th className="num" scope="col"> 'Old / new'
					<tbody>
						for row in frontendTimings
							<tr>
								<th scope="row"> row[0]
								<td className="num"> row[1]
								<td className="num"> row[2]
								<td className="num"> row[3]
			<p> 'All four C workloads emitted identical bytes across revisions. The syntax-only control took about the same time. In the separate 21 November study, skipping the backend on syntax checks and indexing line breaks improved different workloads.'
			<p className="upstream-links">
				<a href="/nelua/assets/core-shootout.zip"> '22 November frontend samples (ZIP)'
				<a href="/nelua/assets/frontend-20261121/samples.csv"> '21 November startup and source-location comparison (CSV)'
				<a href="/nelua/assets/frontend-20261121/method.txt"> '21 November method and reproduction'
			<h2 className="section"> "How changes are gated"
			<dl className="kv">
				<dt> "Specs"
				<dd>
					<code> "make test"
					" runs upstream's spec suite plus the fork's specs (const pointers, freestanding, target, bindgen, variant, optional, match, ownership, closures, the batteries libraries, comptime). All 609 specs passed on 21 November 2026 at fork revision "
					<code> "c95493e"
					" using Clang 23 and Bend 2.0.40."
				<dt> "Examples"
				<dd> "Every example in the fork guide was compiled and run with the checkout it documents and prints what its comments say."
				<dt> "Consumers"
				<dd> "nelibc's smoke matrix and nebox's conformance suite are rebuilt against the fresh compiler in a pinned container before the pin moves."
				<dt> "Runtime-free audits"
				<dd> "A standalone GCC and Clang workflow links the freestanding examples and checks the emitted symbols: no allocator, no GC, no entry point."
				<dt> "Upstream"
				<dd> "The fork rebases rather than diverges; language additions are kept small enough to offer upstream."

export def footerLinks
	<div className="footer-links">
		<a html:href="https://github.com/Spaceghost/nelua"> "Spaceghost/nelua"
		<a html:href="https://github.com/Spaceghost/nelua/blob/master/docs/pages/fork.md"> "fork guide "
		<a html:href="https://nelua.io/overview/"> "language overview "
