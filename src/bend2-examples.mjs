// These strings are rendered as plain, copyable source on the compiler page.
export const agentInstructions = [
  '## When using `bend2 nelua`',
  '',
  '- Run `bend guide` and read https://nelua.tech/compiler/bend2/.',
  "- Load `#syntax 'syntax.bend2'`. Keep IO outside pure blocks.",
  '- Add `verify` after the export list. Keep `LAWS.nelua` and',
  '  `PROOF.nelua` beside the file that contains the block.',
  '- State invariants in `LAWS.nelua` and prove them in `PROOF.nelua`.',
  '  Fix failures without weakening the laws.',
  '- Parallelize independent work. Compare results with native Nelua.',
  '- Before committing, run `nelua --cc clang --analyze main.nelua`',
  '  on the file containing `verify`, then run the project tests.',
].join('\n');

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

// Runnable files from the compiler checkout under examples/bend2/.
export const flags = `#syntax 'syntax.bend2'

bend2 nelua (ready, update_flags, left, right) do
  local function ready(flags: uint32, count: uint32, paused: boolean): boolean
    local active: boolean = (flags & 1_u32) ~= 0_u32
    return active and not paused and (count < 8_u32 or count == 16_u32)
  end

  local function update_flags(flags: uint32): uint32
    return ((flags | 1_u32) & ~2_u32) ~ 4_u32
  end

  local function left(x: uint32, n: uint32): uint32
    return x << n
  end

  local function right(x: uint32, n: uint32): uint32
    return x >> n
  end
end

assert(ready(1, 7, false))
assert(ready(1, 16, false))
assert(not ready(1, 8, false))
assert(not ready(1, 7, true))
assert(not ready(2, 7, false))
assert(update_flags(2) == 5)
assert(left(1, 31) == 2147483648_u32)
assert(right(2147483648_u32, 31) == 1)
assert(left(1, 32) == 0)
assert(right(4294967295_u32, 32) == 0)
print('Flags passed')`;

export const rewriteFiles = {
  bend: `#syntax 'syntax.bend2'

bend2 (next_choice(boolean, uint32): uint32) verify [=[
import Base

def choose(+flag: Bool, +x: U32, +y: U32) -> U32:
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

def next_choice(+flag: Bool, +x: U32) -> U32:
  U32.add(choose(flag, x, x), 1)

law next_value:
  for +flag: Bool
  for +x: U32
  {next_choice(flag, x) == U32.add(x, 1) : U32}

def next_value(flag, x):
  %same_choice(flag, x) : {next_choice(flag, x) == U32.add(_, 1) : U32}
  {==}
]=]

assert(next_choice(false, 41) == 42)
assert(next_choice(true, 4294967295_u32) == 0)
print('Rewrite passed')`,
  main: `#syntax 'syntax.bend2'

bend2 nelua (next_choice) verify do
  local function choose(flag: boolean, x: uint32, y: uint32): uint32
    if flag then return x else return y end
  end

  local function next_choice(flag: boolean, x: uint32): uint32
    return choose(flag, x, x) + 1_u32
  end
end

assert(next_choice(false, 41) == 42)
assert(next_choice(true, 4294967295_u32) == 0)
print('Rewrite passed')`,
  laws: `local function same_choice(flag: boolean, x: uint32): boolean
  return choose(flag, x, x) == x
end

local function next_value(flag: boolean, x: uint32): boolean
  return next_choice(flag, x) == x + 1_u32
end`,
  proof: `local function same_choice(flag, x)
  if flag then return refl() else return refl() end
end

local function next_value(flag, x)
  rewrite(same_choice(flag, x), next_choice(flag, x) == _ + 1_u32)
  return refl()
end`,
};

export const inductionFiles = {
  bend: `#syntax 'syntax.bend2'

bend2 (count_small(uint32): uint32) verify [=[
import Base

def count(+n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      1n+count(p)

def count_small(x: U32) -> U32:
  U32.from_nat(count(U32.to_nat(x)))

law identity:
  for +n: Nat
  {count(n) == n : Nat}

def identity(n):
  match n:
    case 0n:
      {==}
    case 1n+p:
      %identity(p) : {count(1n+p) == 1n+_ : Nat}
      {==}
]=]

assert(count_small(0) == 0)
assert(count_small(1) == 1)
assert(count_small(42) == 42)
print('Induction passed')`,
  main: `#syntax 'syntax.bend2'

bend2 nelua (count_small) verify do
  local function count(n: nat): nat
    if n == 0_nat then
      return 0_nat
    else
      return succ(count(n - 1_nat))
    end
  end

  local function count_small(x: uint32): uint32
    return to_uint32(count(to_nat(x)))
  end
end

assert(count_small(0) == 0)
assert(count_small(1) == 1)
assert(count_small(42) == 42)
print('Induction passed')`,
  laws: `local function identity(n: nat): boolean
  return count(n) == n
end`,
  proof: `local function identity(n)
  if n == 0_nat then
    return refl()
  else
    rewrite(identity(n - 1_nat), count(n) == succ(_))
    return refl()
  end
end`,
};

export const witnessFiles = {
  bend: `#syntax 'syntax.bend2'

bend2 (choose(boolean, uint32, uint32): uint32) verify [=[
import Base

def choose(+flag: Bool, +x: U32, +y: U32) -> U32:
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

law choice_exists:
  for +flag: Bool
  for +x: U32
  exs y: U32
  {choose(flag, x, x) == y : U32}

def choice_exists(flag, x):
  (x, same_choice(flag, x))
]=]

assert(choose(true, 42, 42) == 42)
assert(choose(false, 42, 42) == 42)
print('Witness passed')`,
  main: `#syntax 'syntax.bend2'

bend2 nelua (choose) verify do
  local function choose(flag: boolean, x: uint32, y: uint32): uint32
    if flag then return x else return y end
  end
end

assert(choose(true, 42, 42) == 42)
assert(choose(false, 42, 42) == 42)
print('Witness passed')`,
  laws: `local function same_choice(flag: boolean, x: uint32): boolean
  return choose(flag, x, x) == x
end

local function choice_exists(flag: boolean, x: uint32): boolean
  return exists(function(y: uint32): boolean
    return choose(flag, x, x) == y
  end)
end`,
  proof: `local function same_choice(flag, x)
  if flag then return refl() else return refl() end
end

local function choice_exists(flag, x)
  return witness(x, same_choice(flag, x))
end`,
};

export const collections = `#syntax 'syntax.bend2'
require 'vector'

bend2 nelua (count_above gpu_at(1, 4096), keep_scaled, largest) do
  local function count_above(values: vector(uint32), threshold: uint32): uint32
    local count: uint32 = 0
    for i = 0, < #values do
      if values[i] > threshold then count = count + 1_u32 end
    end
    return count
  end

  local function keep_scaled(values: vector(uint32), limit: uint32): vector(uint32)
    local result: vector(uint32) = {}
    for i = 0, < #values do
      if values[i] < limit then result:push(values[i] * 3_u32) end
    end
    return result
  end

  local function largest(values: vector(uint32)): uint32
    local best: uint32 = 0
    for i = 0, < #values do
      if values[i] > best then best = values[i] end
    end
    return best
  end
end

local input: vector(uint32) = {}
local sizes: [9]uint32 = {0, 1, 2, 3, 31, 257, 4095, 4096, 4097}
for j = 0, < #sizes do
  while #input < sizes[j] do
    input:push(((@uint32)(#input) * 7919_u32) % 101_u32)
  end
  local selected = keep_scaled(input, 43)
  local count, best, pos = 0_u32, 0_u32, 0
  for i = 0, < #input do
    if input[i] > 42 then count = count + 1_u32 end
    if input[i] > best then best = input[i] end
    if input[i] < 43 then
      assert(selected[pos] == input[i] * 3_u32)
      pos = pos + 1
    end
  end
  assert(pos == #selected)
  assert(largest(input) == best)
  assert(count_above(input, 42) == count)
  selected:destroy()
end
input:destroy()
print('Vector results agree')`;

export const vectorMain = `#syntax 'syntax.bend2'
require 'vector'

bend2 nelua (copy_words, choose) verify do
  local function copy_words(xs: vector(uint32)): vector(uint32)
    if #xs == 0 then
      return xs
    else
      return cons(xs[0], copy_words(tail(xs)))
    end
  end

  local function choose(flag: boolean, x: uint32, y: uint32): uint32
    if flag then return x else return y end
  end
end

local input: vector(uint32) = {1, 7, 4294967295_u32}
local output = copy_words(input)
assert(#output == #input)
for i = 0, < #input do assert(input[i] == output[i]) end
output:destroy()
input:destroy()
assert(choose(false, 3, 7) == 7)
print('Vector laws passed')`;

export const vectorLaws = `local function copy_preserves_values(xs: vector(uint32)): boolean
  return copy_words(xs) == xs
end

local function choose_equal(flag: boolean, x: uint32, y: uint32): boolean
  return implies(x == y, choose(flag, x, y) == y)
end

local function inputs_exist(x: uint32): boolean
  return exists(function(a: uint32): boolean
    return exists(function(b: uint32): boolean
      return choose(true, a, b) == x
    end)
  end)
end`;

export const vectorProof = `local function copy_preserves_values(xs)
  if #xs == 0 then
    return refl()
  else
    rewrite(copy_preserves_values(tail(xs)), copy_words(xs) == cons(xs[0], _))
    return refl()
  end
end

local function choose_equal(flag, x, y)
  if flag then return premise() else return refl() end
end

local function inputs_exist(x)
  return witness(x, witness(x, refl()))
end`;
