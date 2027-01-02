// These strings are rendered as plain, copyable source on the compiler page.
const call = `local result = twice(21)
assert(result == 42)
print(result)`;

export const firstCall = [
  ['bend2 nelua', `#syntax 'syntax.bend2'

bend2 nelua (twice) do
  local function twice(x: uint32): uint32
    return x * 2_u32
  end
end

${call}`],
  ['bend2', `#syntax 'syntax.bend2'

bend2 (twice(uint32): uint32) [=[
import Base

def twice(x: U32) -> U32:
  (x * 2 : U32)
]=]

${call}`],
];

function imports(source, version, hash) {
  return [
    ['Version', source],
    ['Content hash', source.replaceAll(version, hash)],
  ];
}

export const sha = imports(`#syntax 'syntax.bend2'

bend2 nelua (sha256_hex) do
  local Sha = require 'bend-collections@1.0.0.0/src/crypto/sha/sha256.bend'

  local function sha256_hex(data: bytes): string
    return Sha.hex(Sha.sha256(data))
  end
end

local digest = sha256_hex('abc')
assert(digest == 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad')
print(digest)`,
  'bend-collections@1.0.0.0', '0xd9a2fae439ac7ff9e21e0853948f94fe');

export const p256 = imports(`#syntax 'syntax.literals'
#syntax 'syntax.bend2'

bend2 nelua (verify_p256) do
  local Ecdsa = require 'element-crypto@0.1.0.1/ecdsa.bend'
  local Hash = require 'element-crypto@0.1.0.1/hash.bend'

  local function verify_p256(x: bytes, y: bytes, r: bytes, s: bytes, msg: bytes): boolean
    return Ecdsa.verify(Ecdsa.p256(), Hash.HSha256{}, x, y, r, s, msg)
  end
end

local x = hex"60FED4BA255A9D31C961EB74C6356D68C049B8923B61FA6CE669622E60F29FB6"
local y = hex"7903FE1008B8BC99A41AE9E95628BC64F2F1B20C2D7E9F5177A3C294D4462299"
local r = hex"EFD48B2AACB6A8FD1140DD9CD45E81D69D2C877B56AAF991C34D0EA84EAF3716"
local s = hex"F7CB1C942D657C41D436C7A1B6E29F65F3E900DBB9AFF4064DC4AB2F843ACDA8"

assert(verify_p256(x, y, r, s, 'sample'))
assert(not verify_p256(x, y, r, s, 'Sample'))
print('P-256 checks passed')`,
  'element-crypto@0.1.0.1', '0x621d5d62e9ee32e3bf88ceb5d237dfc4');

export const powers = `import Base

def square(+x: U32) -> U32:
  (x * x : U32)`;

export const squares = `#syntax 'syntax.bend2'

bend2 nelua (sum_squares gpu_at(1, 4096)) do
  local Powers = require './powers.bend'

  local function sum_squares(count: uint32): uint32
    local total: uint32 = 0
    for i: uint32 = 0, < count do
      total = total + Powers.square(i)
    end
    return total
  end
end

assert(sum_squares(4) == 14)
local result = sum_squares(4096)
assert(result == 1423267840)
print(result)`;

export const handwritten = `#syntax 'syntax.bend2'

bend2 (choose(boolean, uint32, uint32):
       uint32) verify [=[
import Base

def choose(flag: Bool, x: U32, y: U32) -> U32:
  match flag:
    case True{}:
      x
    case False{}:
      y

law same_choice:
  for +flag: Bool
  for +x: U32
  {choose(flag, x, x) == x : U32}

def same_choice(flag, x):
  match flag:
    case True{}:
      {==}
    case False{}:
      {==}
]=]

assert(choose(false, 3, 7) == 7)
print(choose(true, 42, 42))`;

export const verified = `#syntax 'syntax.bend2'

bend2 nelua (choose) verify do
  local function choose(flag: boolean,
      x: uint32, y: uint32): uint32
    if flag then
      return x
    else
      return y
    end
  end
end

assert(choose(false, 3, 7) == 7)
print(choose(true, 42, 42))`;

export const laws = `local function same_choice(
    flag: boolean, x: uint32): boolean
  return choose(flag, x, x) == x
end`;

export const proof = `local function same_choice(flag, x)
  if flag then
    return refl()
  else
    return refl()
  end
end`;

export const reportIO = `#syntax 'syntax.bend2'

bend2 (report(string): io void) [=[
import Base

def report(text: String) -> IO(Unit):
  IO.print(text)
]=]

report('Hello from Bend2')`;

export const callbackHost = `#syntax 'syntax.bend2'

local function host_answer(): uint32 <cexport, codename 'host_answer'>
  return 42
end

bend2 (ask_host(): io uint32) [=[
import Base

def ask_host() -> IO(U32):
  import "./effect.c"
]=]

assert(ask_host() == 42)`;

export const callbackEffect = `#include <stdint.h>
extern uint32_t host_answer(void);

static Term call_host(Env e, Term *fields, IoWork *work) {
  (void)e;
  (void)fields;
  (void)work;
  return (Term)host_answer();
}

static void __attribute__((constructor)) register_host(void) {
  io_eff(CID(ask_host), call_host);
}`;

export const browserRule = `#syntax 'syntax.bendjs'

bendjs (survives, highlife) do
  local function survives(alive: uint32, n: uint32): uint32
    if n == 3_u32 then
      return 1_u32
    elseif n == 2_u32 then
      return alive
    else
      return 0_u32
    end
  end

  local function highlife(alive: uint32, n: uint32): uint32
    if n == 6_u32 then
      return 1_u32 - alive
    else
      return survives(alive, n)
    end
  end
end`;

export const loadRules = `const ruleURL = new URL('rule.mjs', document.baseURI).href
const rules = await import(ruleURL)
const decide = do(id, a, n) rules.default.decide(id >>> 0, a >>> 0, n >>> 0)
console.log(decide(0, 0, 6)) # Conway returns 0
console.log(decide(1, 0, 6)) # HighLife returns 1`;

export const wasmRules = `const response = await fetch('life.wasm')
const wasm = await WebAssembly.instantiate(await response.arrayBuffer!, {env: {decide}})
const nextRow = wasm.instance.exports.next_row
console.log(nextRow(0, 7, 0, 0)) # Conway leaves only the center bit, 2`;

export const gpuRules = `const decisions = new Uint32Array(18)
for a in [0...2]
    for n in [0...9]
        decisions[9 * a + n] = decide(1, a, n)`;
