function word_to_u32(w) {
  let x = 0;
  for (let i = 0; w.$ === "WCon"; i++) {
    x |= Number(w.head) << i;
    w = w.tail;
  }
  return x >>> 0;
}

function u32_to_word(x) {
  let w = {$: "WNil"};
  for (let i = 31; i >= 0; i--) {
    w = {$: "WCon", head: ((x >>> i) & 1) === 1, tail: w};
  }
  return w;
}

function cmp_new(a, b) {
  return {$: a < b ? "LT" : a === b ? "EQ" : "GT"};
}

function tup_new(a, b) {
  return {$: "Tuple", fst: a, snd: b};
}

function nat_divmod(a, b) {
  return tup_new(b && Math.trunc(a / b), b ? a % b : a);
}

function nat_chk(n) {
  if (n > 281474976710655) {
    throw "bend: a Nat past the largest immediate 2^48-1";
  }
  return n;
}

function nat_in(n) {
  if (!Number.isInteger(n) || n < 0 || n > 2 ** 53) {
    throw "bend: expected a Nat host number: an integer from 0 to 2^53";
  }
  return n;
}

function f32_show(x) {
  let s = "nan";
  for (let p = 1; x === x && p <= 9 && f32_round(s) !== x; p += 1) {
    s = String(Number(x.toExponential(p - 1)));
  }
  return (Object.is(x, -0) ? "-0" : s).replace("Infinity", "inf");
}

function f32_bits(x) {
  return new Uint32Array(new Float32Array([x]).buffer)[0];
}

function f32_from_bits(u) {
  return new Float32Array(new Uint32Array([u]).buffer)[0];
}

function f32_read(s) {
  const re = /^[\t\n\v\f\r ]*[+-]?((\d+(?:\.\d*)?|\.\d+)(e[+-]?\d+)?|inf(inity)?|nan)$/i;
  return re.test(s) ? {$: "Some", value: f32_round(
    s.replace(/inf\w*/i, "Infinity"))} : {$: "None"};
}

const f32_round = function f32_round(s) {
  const d = Number(s);
  const a = Math.abs(d);
  const f = Math.fround(a);
  const g = 2 * a - Math.min(f, 2 ** 128);
  if (g === f || Math.fround(g) !== g || g === Infinity) {
    return Math.sign(d) * f;
  }
  let k = 0;
  while (a * 2 ** k % 1 !== 0) {
    k += 1;
  }
  const [, i, r, e] = /(\d*)\.?(\d*)(?:e([+-]?\d+))?$/i.exec(s);
  const n = Number(e ?? 0) - r.length;
  const x = BigInt(i + r) * 2n ** BigInt(k) * 10n ** BigInt(Math.max(n, 0));
  const y = BigInt(a * 2 ** k) * 10n ** BigInt(Math.max(-n, 0));
  return Math.sign(d) * (x === y || x > y !== g > f ? f : g);
};

const char_new = function char_new(c) {
  return c < 55296 ? String.fromCharCode(c) : c >= 57344 && c <= 1114111 ? String.fromCodePoint(c) : String.fromCharCode(56320, c >>> 22, c >>> 11 & 2047, c & 2047);
};

function char_len(s, at = 0) {
  const c = s.codePointAt(at);
  return c === 0xDC00 ? 4 : c > 0xFFFF ? 2 : 1;
}

function char_code(s) {
  return s.length < 4 ? s.codePointAt(0)
    : (s.charCodeAt(1) << 22 | s.charCodeAt(2) << 11 | s.charCodeAt(3)) >>> 0;
}

function string_contains(s, p) {
  // A match starts at a Char, not inside a packed U32 code.
  for (let at = 0; at <= s.length; at += char_len(s, at)) {
    if (s.startsWith(p, at)) {
      return true;
    }
  }
  return false;
}

function str_out(s) {
  return s.replace(/\uDC00[^]{3}/gu, "\uFFFD");
}

function str_in(s) {
  return s.replace(/\p{Cs}/gu, "\uFFFD");
}

// Array
// =====

function array_new(d, v, lgs) {
  if (d > 31 - lgs) {
    throw "bend: an array past the deepest block class 31 (depth + log2 words per cell)";
  }
  return Array(2 ** d).fill(v);
}

function array_node(a, b) {
  if (a.length !== b.length) {
    throw "bend: runtime fail-stop";
  }
  return a.concat(b);
}

function array_swap(a, i, v) {
  const old = a[i &= a.length - 1];
  a[i] = v;
  return tup_new(a, old);
}

// Run
// ===

function run_tail(f, x) {
  return {$: "$JMP", f: f.j?.f === f ? f.j : f, x};
}

function run_clo(j) {
  const f = (x) => run_loop(j(x));
  f.j = j;
  j.f = f;
  return f;
}

function run_loop(r) {
  while (r !== null && typeof r === "object" && r.$ === "$JMP") {
    r = r.f(r.x);
  }
  return r;
}

function run_lib(f, n) {
  return (...a) => a.length < n ? run_lib((...b) => f(...a, ...b), n - a.length)
    : run_loop(f(...a));
}

// Effect
// ======

const $0eff = Object.create(null);
const io_file_append = new Set();

function io_eff(k, run) {
  if (arguments.length > 2) {
    throw new Error("bend: " + k + " takes no need: an effect that waits parks itself");
  }
  if (k in $0eff) {
    throw new Error("bend: two effects register " + k);
  }
  $0eff[k] = run;
}
// Program
// =======

function $nelua_lower_branch5(_test_0, _nelua_lower_value2_0, _nelua_lower_value3_0) {
  if (_test_0) {
    return _nelua_lower_value2_0;
  } else {
    return ((0 + 0) >>> 0);
  }
}

function $nelua_lower_branch4(_test_0, _nelua_lower_value2_0, _nelua_lower_value3_0) {
  if (_test_0) {
    return ((0 + 1) >>> 0);
  } else {
    const _x_0 = ((0 + 2) >>> 0);
    return $nelua_lower_branch5((_nelua_lower_value3_0 === _x_0), _nelua_lower_value2_0, _nelua_lower_value3_0);
  }
}

function $nelua_lower_function1(_nelua_lower_value2_0, _nelua_lower_value3_0) {
  const _x_0 = ((0 + 3) >>> 0);
  return $nelua_lower_branch4((_nelua_lower_value3_0 === _x_0), _nelua_lower_value2_0, _nelua_lower_value3_0);
}

function $nelua_lower_branch9(_test_0, _nelua_lower_value7_0, _nelua_lower_value8_0) {
  if (_test_0) {
    const _x_0 = ((0 + 1) >>> 0);
    return ((_x_0 - _nelua_lower_value7_0) >>> 0);
  } else {
    return $nelua_lower_function1(_nelua_lower_value7_0, _nelua_lower_value8_0);
  }
}

function $nelua_lower_function6(_nelua_lower_value7_0, _nelua_lower_value8_0) {
  const _x_0 = ((0 + 6) >>> 0);
  return $nelua_lower_branch9((_nelua_lower_value8_0 === _x_0), _nelua_lower_value7_0, _nelua_lower_value8_0);
}

function $nelua_lower_branch13(_test_0, _nelua_lower_value11_0, _nelua_lower_value12_0) {
  if (_test_0) {
    const _x_0 = ((0 + 1) >>> 0);
    return ((_x_0 - _nelua_lower_value11_0) >>> 0);
  } else {
    return ((0 + 0) >>> 0);
  }
}

function $nelua_lower_function10(_nelua_lower_value11_0, _nelua_lower_value12_0) {
  const _x_0 = ((0 + 2) >>> 0);
  return $nelua_lower_branch13((_nelua_lower_value12_0 === _x_0), _nelua_lower_value11_0, _nelua_lower_value12_0);
}

function $nelua_lower_branch19(_test_0, _nelua_lower_value15_0, _nelua_lower_value16_0) {
  if (_test_0) {
    return ((0 + 1) >>> 0);
  } else {
    return ((0 + 0) >>> 0);
  }
}

function $nelua_lower_branch18(_test_0, _nelua_lower_value15_0, _nelua_lower_value16_0) {
  if (_test_0) {
    return _nelua_lower_value15_0;
  } else {
    const _x_0 = ((0 + 3) >>> 0);
    return $nelua_lower_branch19((_nelua_lower_value16_0 === _x_0), _nelua_lower_value15_0, _nelua_lower_value16_0);
  }
}

function $nelua_lower_branch17(_test_0, _nelua_lower_value15_0, _nelua_lower_value16_0) {
  if (_test_0) {
    return ((0 + 1) >>> 0);
  } else {
    const _x_0 = ((0 + 4) >>> 0);
    return $nelua_lower_branch18((_nelua_lower_value16_0 === _x_0), _nelua_lower_value15_0, _nelua_lower_value16_0);
  }
}

function $nelua_lower_function14(_nelua_lower_value15_0, _nelua_lower_value16_0) {
  const _x_0 = ((0 + 6) >>> 0);
  return $nelua_lower_branch17((_nelua_lower_value16_0 >= _x_0), _nelua_lower_value15_0, _nelua_lower_value16_0);
}

function $nelua_lower_branch26(_test_0, _nelua_lower_value21_0, _nelua_lower_value22_0, _nelua_lower_value23_0) {
  if (_test_0) {
    return $nelua_lower_function14(_nelua_lower_value22_0, _nelua_lower_value23_0);
  } else {
    return $nelua_lower_function1(_nelua_lower_value22_0, _nelua_lower_value23_0);
  }
}

function $nelua_lower_branch25(_test_0, _nelua_lower_value21_0, _nelua_lower_value22_0, _nelua_lower_value23_0) {
  if (_test_0) {
    return $nelua_lower_function10(_nelua_lower_value22_0, _nelua_lower_value23_0);
  } else {
    const _x_0 = ((0 + 3) >>> 0);
    return $nelua_lower_branch26((_nelua_lower_value21_0 === _x_0), _nelua_lower_value21_0, _nelua_lower_value22_0, _nelua_lower_value23_0);
  }
}

function $nelua_lower_branch24(_test_0, _nelua_lower_value21_0, _nelua_lower_value22_0, _nelua_lower_value23_0) {
  if (_test_0) {
    return $nelua_lower_function6(_nelua_lower_value22_0, _nelua_lower_value23_0);
  } else {
    const _x_0 = ((0 + 2) >>> 0);
    return $nelua_lower_branch25((_nelua_lower_value21_0 === _x_0), _nelua_lower_value21_0, _nelua_lower_value22_0, _nelua_lower_value23_0);
  }
}

function $nelua_lower_function20(_nelua_lower_value21_0, _nelua_lower_value22_0, _nelua_lower_value23_0) {
  const _x_0 = ((0 + 1) >>> 0);
  return $nelua_lower_branch24((_nelua_lower_value21_0 === _x_0), _nelua_lower_value21_0, _nelua_lower_value22_0, _nelua_lower_value23_0);
}

function $nelua_lower_branch31(_test_0, _nelua_lower_value28_0, _nelua_lower_value29_0) {
  if (_test_0) {
    return ((0 + 448) >>> 0);
  } else {
    return ((0 + 0) >>> 0);
  }
}

function $nelua_lower_branch35(_test_0, _nelua_lower_value28_0, _nelua_lower_value29_0) {
  if (_test_0) {
    return ((0 + 384) >>> 0);
  } else {
    return ((0 + 0) >>> 0);
  }
}

function $nelua_lower_branch34(_test_0, _nelua_lower_value28_0, _nelua_lower_value29_0) {
  if (_test_0) {
    return ((0 + 96) >>> 0);
  } else {
    const _x_0 = ((0 + 10) >>> 0);
    return $nelua_lower_branch35((_nelua_lower_value29_0 < _x_0), _nelua_lower_value28_0, _nelua_lower_value29_0);
  }
}

function $nelua_lower_branch33(_test_0, _nelua_lower_value28_0, _nelua_lower_value29_0) {
  if (_test_0) {
    return ((0 + 0) >>> 0);
  } else {
    const _x_0 = ((0 + 8) >>> 0);
    return $nelua_lower_branch34((_nelua_lower_value29_0 < _x_0), _nelua_lower_value28_0, _nelua_lower_value29_0);
  }
}

function $nelua_lower_branch38(_test_0, _nelua_lower_value28_0, _nelua_lower_value29_0) {
  if (_test_0) {
    return ((0 + 384) >>> 0);
  } else {
    return ((0 + 0) >>> 0);
  }
}

function $nelua_lower_branch37(_test_0, _nelua_lower_value28_0, _nelua_lower_value29_0) {
  if (_test_0) {
    return ((0 + 384) >>> 0);
  } else {
    const _x_0 = ((0 + 8) >>> 0);
    return $nelua_lower_branch38((_nelua_lower_value29_0 === _x_0), _nelua_lower_value28_0, _nelua_lower_value29_0);
  }
}

function $nelua_lower_branch41(_test_0, _nelua_lower_value28_0, _nelua_lower_value29_0) {
  if (_test_0) {
    return ((0 + 224) >>> 0);
  } else {
    return ((0 + 0) >>> 0);
  }
}

function $nelua_lower_branch40(_test_0, _nelua_lower_value28_0, _nelua_lower_value29_0) {
  if (_test_0) {
    return ((0 + 128) >>> 0);
  } else {
    const _x_0 = ((0 + 6) >>> 0);
    return $nelua_lower_branch41((_nelua_lower_value29_0 === _x_0), _nelua_lower_value28_0, _nelua_lower_value29_0);
  }
}

function $nelua_lower_branch39(_test_0, _nelua_lower_value28_0, _nelua_lower_value29_0) {
  if (_test_0) {
    return ((0 + 64) >>> 0);
  } else {
    const _x_0 = ((0 + 5) >>> 0);
    return $nelua_lower_branch40((_nelua_lower_value29_0 === _x_0), _nelua_lower_value28_0, _nelua_lower_value29_0);
  }
}

function $nelua_lower_branch36(_test_0, _nelua_lower_value28_0, _nelua_lower_value29_0) {
  if (_test_0) {
    const _x_0 = ((0 + 7) >>> 0);
    return $nelua_lower_branch37((_nelua_lower_value29_0 === _x_0), _nelua_lower_value28_0, _nelua_lower_value29_0);
  } else {
    const _x_1 = ((0 + 4) >>> 0);
    return $nelua_lower_branch39((_nelua_lower_value29_0 === _x_1), _nelua_lower_value28_0, _nelua_lower_value29_0);
  }
}

function $nelua_lower_branch32(_test_0, _nelua_lower_value28_0, _nelua_lower_value29_0) {
  if (_test_0) {
    const _x_0 = ((0 + 6) >>> 0);
    return $nelua_lower_branch33((_nelua_lower_value29_0 < _x_0), _nelua_lower_value28_0, _nelua_lower_value29_0);
  } else {
    const _x_1 = ((0 + 3) >>> 0);
    return $nelua_lower_branch36((_nelua_lower_value28_0 === _x_1), _nelua_lower_value28_0, _nelua_lower_value29_0);
  }
}

function $nelua_lower_branch30(_test_0, _nelua_lower_value28_0, _nelua_lower_value29_0) {
  if (_test_0) {
    const _x_0 = ((0 + 7) >>> 0);
    return $nelua_lower_branch31((_nelua_lower_value29_0 === _x_0), _nelua_lower_value28_0, _nelua_lower_value29_0);
  } else {
    const _x_1 = ((0 + 2) >>> 0);
    return $nelua_lower_branch32((_nelua_lower_value28_0 === _x_1), _nelua_lower_value28_0, _nelua_lower_value29_0);
  }
}

function $nelua_lower_function27(_nelua_lower_value28_0, _nelua_lower_value29_0) {
  const _x_0 = ((0 + 1) >>> 0);
  return $nelua_lower_branch30((_nelua_lower_value28_0 === _x_0), _nelua_lower_value28_0, _nelua_lower_value29_0);
}

function $survives(_x1_0, _x2_0) {
  return $nelua_lower_function1(_x1_0, _x2_0);
}

function $decide(_x1_0, _x2_0, _x3_0) {
  return $nelua_lower_function20(_x1_0, _x2_0, _x3_0);
}

function $seed_row(_x1_0, _x2_0) {
  return $nelua_lower_function27(_x1_0, _x2_0);
}
export default {
  "nelua_lower_branch5": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch5(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch4": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch4(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_function1": run_lib((a0,a1) => run_loop($nelua_lower_function1(a0 >>> 0,a1 >>> 0)), 2),
  "nelua_lower_branch9": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch9(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_function6": run_lib((a0,a1) => run_loop($nelua_lower_function6(a0 >>> 0,a1 >>> 0)), 2),
  "nelua_lower_branch13": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch13(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_function10": run_lib((a0,a1) => run_loop($nelua_lower_function10(a0 >>> 0,a1 >>> 0)), 2),
  "nelua_lower_branch19": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch19(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch18": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch18(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch17": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch17(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_function14": run_lib((a0,a1) => run_loop($nelua_lower_function14(a0 >>> 0,a1 >>> 0)), 2),
  "nelua_lower_branch26": run_lib((a0,a1,a2,a3) => run_loop($nelua_lower_branch26(a0,a1 >>> 0,a2 >>> 0,a3 >>> 0)), 4),
  "nelua_lower_branch25": run_lib((a0,a1,a2,a3) => run_loop($nelua_lower_branch25(a0,a1 >>> 0,a2 >>> 0,a3 >>> 0)), 4),
  "nelua_lower_branch24": run_lib((a0,a1,a2,a3) => run_loop($nelua_lower_branch24(a0,a1 >>> 0,a2 >>> 0,a3 >>> 0)), 4),
  "nelua_lower_function20": run_lib((a0,a1,a2) => run_loop($nelua_lower_function20(a0 >>> 0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch31": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch31(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch35": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch35(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch34": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch34(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch33": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch33(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch38": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch38(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch37": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch37(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch41": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch41(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch40": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch40(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch39": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch39(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch36": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch36(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch32": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch32(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_branch30": run_lib((a0,a1,a2) => run_loop($nelua_lower_branch30(a0,a1 >>> 0,a2 >>> 0)), 3),
  "nelua_lower_function27": run_lib((a0,a1) => run_loop($nelua_lower_function27(a0 >>> 0,a1 >>> 0)), 2),
  "survives": run_lib((a0,a1) => run_loop($survives(a0 >>> 0,a1 >>> 0)), 2),
  "decide": run_lib((a0,a1,a2) => run_loop($decide(a0 >>> 0,a1 >>> 0,a2 >>> 0)), 3),
  "seed_row": run_lib((a0,a1) => run_loop($seed_row(a0 >>> 0,a1 >>> 0)), 2),
};
