# Browser Life

Imba paints the board. Play advances the board every 240 ms by default. Pause to inspect a generation,
or use Step once. Choose a seed pattern and playback speed beside the playback buttons.
Random creates a new board. Restart pattern replays the same seed, and
New random seed draws another one.
Each generation calls the Nelua WebAssembly export
`next_row` for each row. Each call invokes Bend’s JavaScript export
`decide` once for each of the row’s 16 cells.

## Try the two bridges

Change the cell state and neighbor count to call Bend directly from Imba.
The result updates without running Wasm or changing the board. For example,
a live cell with two neighbors survives, while an empty one stays empty.

Choose Conway, HighLife, Seeds or Day & Night. Imba evaluates the
selected rule over 18 inputs to populate the inspector. On HTTPS or
localhost, Run on WebGPU sends those answers to the shader. Each dispatch
updates 256 cells in four 8 × 8 workgroups. Two buffers alternate as input
and output. Imba reads all generations back in one map and verifies every
cell against Wasm before advancing the board. Playback still works without
WebGPU. The check includes setup and readback.

The build also exports native.nelua from the same rule block. With a fork
that supports your Bend version, run `nelua --cc clang native.nelua`
to exercise the four rules through the native C backend.

## Build

Use the Spaceghost Nelua fork at 3c6ac0956149655597f67ecad17348a1ae6a1618
(with nelua.bend2lower), Bend 2.0.41, Zig 0.17.0, Node.js and Imba
2.0.0-alpha.253. The fork requires repository access. Build on Linux with
the tools on PATH, or set NELUA and NELUA_BEND to absolute executable paths.
From the site root, install the locked dependencies with npm ci and run:

    examples/browser-life/build.sh
    npm run render

For the standalone starter, extract starter.tar.gz into an empty directory
and run these commands there:

    npm install --save-exact imba@2.0.0-alpha.253
    examples/browser-life/build.sh
    python3 -m http.server --directory public/nelua/examples/life 8000

Open http://localhost:8000/. The standalone build uses the included index.html
and the same compiler inputs as the live board.

## Use the bridge in another project

Load the file-local syntax module with `#syntax 'syntax.bendjs'` and add its
parent directory to the compiler search path with -L. In one bendjs block,
list the functions the Wasm guest calls. Their bodies use the existing
Bend2 Nelua subset (pure uint32 functions). Calls become C imports;
Bend compiles the lowered functions into an ES module. Unsigned 32-bit values
cross the Wasm JavaScript boundary as i32 bit patterns. Normalize incoming JS
arguments with >>> 0 before calling Bend for values above 0x7fffffff.

The script sets NELUA_BENDJS_SOURCE to a fresh staging file, checks the
generated module’s import list and tests every three-by-three neighborhood
before copying the browser artifacts. See board.imba for instantiation and
the outputs life.c, rule.bend and rule.mjs for each compiler stage.

To reuse the compiler pipeline for another application, give compile-web.sh
a source file, a fresh empty staging directory and the Wasm entry points to
export. For example, from this directory:

    mkdir stage
    ./compile-web.sh life.nelua stage next_row

This emits the generated C, Wasm, lowered Bend and JavaScript module. The
instruction encoder in the example workbench uses the same build command
with opcode.nelua and the encode export.
