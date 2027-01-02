import Base

def nelua_lower_branch5(test: Bool, +nelua_lower_value2: U32, +nelua_lower_value3: U32) -> U32:
  match test:
    case True{}:
      nelua_lower_value2
    case False{}:
      U32.add(0, 0)

def nelua_lower_branch4(test: Bool, +nelua_lower_value2: U32, +nelua_lower_value3: U32) -> U32:
  match test:
    case True{}:
      U32.add(0, 1)
    case False{}:
      nelua_lower_branch5(U32.is_eq(nelua_lower_value3, U32.add(0, 2)), nelua_lower_value2, nelua_lower_value3)

def nelua_lower_function1(+nelua_lower_value2: U32, +nelua_lower_value3: U32) -> U32:
  nelua_lower_branch4(U32.is_eq(nelua_lower_value3, U32.add(0, 3)), nelua_lower_value2, nelua_lower_value3)

def nelua_lower_branch9(test: Bool, +nelua_lower_value7: U32, +nelua_lower_value8: U32) -> U32:
  match test:
    case True{}:
      U32.sub(U32.add(0, 1), nelua_lower_value7)
    case False{}:
      nelua_lower_function1(nelua_lower_value7, nelua_lower_value8)

def nelua_lower_function6(+nelua_lower_value7: U32, +nelua_lower_value8: U32) -> U32:
  nelua_lower_branch9(U32.is_eq(nelua_lower_value8, U32.add(0, 6)), nelua_lower_value7, nelua_lower_value8)

def nelua_lower_branch13(test: Bool, +nelua_lower_value11: U32, +nelua_lower_value12: U32) -> U32:
  match test:
    case True{}:
      U32.sub(U32.add(0, 1), nelua_lower_value11)
    case False{}:
      U32.add(0, 0)

def nelua_lower_function10(+nelua_lower_value11: U32, +nelua_lower_value12: U32) -> U32:
  nelua_lower_branch13(U32.is_eq(nelua_lower_value12, U32.add(0, 2)), nelua_lower_value11, nelua_lower_value12)

def nelua_lower_branch19(test: Bool, +nelua_lower_value15: U32, +nelua_lower_value16: U32) -> U32:
  match test:
    case True{}:
      U32.add(0, 1)
    case False{}:
      U32.add(0, 0)

def nelua_lower_branch18(test: Bool, +nelua_lower_value15: U32, +nelua_lower_value16: U32) -> U32:
  match test:
    case True{}:
      nelua_lower_value15
    case False{}:
      nelua_lower_branch19(U32.is_eq(nelua_lower_value16, U32.add(0, 3)), nelua_lower_value15, nelua_lower_value16)

def nelua_lower_branch17(test: Bool, +nelua_lower_value15: U32, +nelua_lower_value16: U32) -> U32:
  match test:
    case True{}:
      U32.add(0, 1)
    case False{}:
      nelua_lower_branch18(U32.is_eq(nelua_lower_value16, U32.add(0, 4)), nelua_lower_value15, nelua_lower_value16)

def nelua_lower_function14(+nelua_lower_value15: U32, +nelua_lower_value16: U32) -> U32:
  nelua_lower_branch17(U32.is_ge(nelua_lower_value16, U32.add(0, 6)), nelua_lower_value15, nelua_lower_value16)

def nelua_lower_branch26(test: Bool, +nelua_lower_value21: U32, +nelua_lower_value22: U32, +nelua_lower_value23: U32) -> U32:
  match test:
    case True{}:
      nelua_lower_function14(nelua_lower_value22, nelua_lower_value23)
    case False{}:
      nelua_lower_function1(nelua_lower_value22, nelua_lower_value23)

def nelua_lower_branch25(test: Bool, +nelua_lower_value21: U32, +nelua_lower_value22: U32, +nelua_lower_value23: U32) -> U32:
  match test:
    case True{}:
      nelua_lower_function10(nelua_lower_value22, nelua_lower_value23)
    case False{}:
      nelua_lower_branch26(U32.is_eq(nelua_lower_value21, U32.add(0, 3)), nelua_lower_value21, nelua_lower_value22, nelua_lower_value23)

def nelua_lower_branch24(test: Bool, +nelua_lower_value21: U32, +nelua_lower_value22: U32, +nelua_lower_value23: U32) -> U32:
  match test:
    case True{}:
      nelua_lower_function6(nelua_lower_value22, nelua_lower_value23)
    case False{}:
      nelua_lower_branch25(U32.is_eq(nelua_lower_value21, U32.add(0, 2)), nelua_lower_value21, nelua_lower_value22, nelua_lower_value23)

def nelua_lower_function20(+nelua_lower_value21: U32, +nelua_lower_value22: U32, +nelua_lower_value23: U32) -> U32:
  nelua_lower_branch24(U32.is_eq(nelua_lower_value21, U32.add(0, 1)), nelua_lower_value21, nelua_lower_value22, nelua_lower_value23)

def nelua_lower_branch31(test: Bool, +nelua_lower_value28: U32, +nelua_lower_value29: U32) -> U32:
  match test:
    case True{}:
      U32.add(0, 448)
    case False{}:
      U32.add(0, 0)

def nelua_lower_branch35(test: Bool, +nelua_lower_value28: U32, +nelua_lower_value29: U32) -> U32:
  match test:
    case True{}:
      U32.add(0, 384)
    case False{}:
      U32.add(0, 0)

def nelua_lower_branch34(test: Bool, +nelua_lower_value28: U32, +nelua_lower_value29: U32) -> U32:
  match test:
    case True{}:
      U32.add(0, 96)
    case False{}:
      nelua_lower_branch35(U32.is_lt(nelua_lower_value29, U32.add(0, 10)), nelua_lower_value28, nelua_lower_value29)

def nelua_lower_branch33(test: Bool, +nelua_lower_value28: U32, +nelua_lower_value29: U32) -> U32:
  match test:
    case True{}:
      U32.add(0, 0)
    case False{}:
      nelua_lower_branch34(U32.is_lt(nelua_lower_value29, U32.add(0, 8)), nelua_lower_value28, nelua_lower_value29)

def nelua_lower_branch38(test: Bool, +nelua_lower_value28: U32, +nelua_lower_value29: U32) -> U32:
  match test:
    case True{}:
      U32.add(0, 384)
    case False{}:
      U32.add(0, 0)

def nelua_lower_branch37(test: Bool, +nelua_lower_value28: U32, +nelua_lower_value29: U32) -> U32:
  match test:
    case True{}:
      U32.add(0, 384)
    case False{}:
      nelua_lower_branch38(U32.is_eq(nelua_lower_value29, U32.add(0, 8)), nelua_lower_value28, nelua_lower_value29)

def nelua_lower_branch41(test: Bool, +nelua_lower_value28: U32, +nelua_lower_value29: U32) -> U32:
  match test:
    case True{}:
      U32.add(0, 224)
    case False{}:
      U32.add(0, 0)

def nelua_lower_branch40(test: Bool, +nelua_lower_value28: U32, +nelua_lower_value29: U32) -> U32:
  match test:
    case True{}:
      U32.add(0, 128)
    case False{}:
      nelua_lower_branch41(U32.is_eq(nelua_lower_value29, U32.add(0, 6)), nelua_lower_value28, nelua_lower_value29)

def nelua_lower_branch39(test: Bool, +nelua_lower_value28: U32, +nelua_lower_value29: U32) -> U32:
  match test:
    case True{}:
      U32.add(0, 64)
    case False{}:
      nelua_lower_branch40(U32.is_eq(nelua_lower_value29, U32.add(0, 5)), nelua_lower_value28, nelua_lower_value29)

def nelua_lower_branch36(test: Bool, +nelua_lower_value28: U32, +nelua_lower_value29: U32) -> U32:
  match test:
    case True{}:
      nelua_lower_branch37(U32.is_eq(nelua_lower_value29, U32.add(0, 7)), nelua_lower_value28, nelua_lower_value29)
    case False{}:
      nelua_lower_branch39(U32.is_eq(nelua_lower_value29, U32.add(0, 4)), nelua_lower_value28, nelua_lower_value29)

def nelua_lower_branch32(test: Bool, +nelua_lower_value28: U32, +nelua_lower_value29: U32) -> U32:
  match test:
    case True{}:
      nelua_lower_branch33(U32.is_lt(nelua_lower_value29, U32.add(0, 6)), nelua_lower_value28, nelua_lower_value29)
    case False{}:
      nelua_lower_branch36(U32.is_eq(nelua_lower_value28, U32.add(0, 3)), nelua_lower_value28, nelua_lower_value29)

def nelua_lower_branch30(test: Bool, +nelua_lower_value28: U32, +nelua_lower_value29: U32) -> U32:
  match test:
    case True{}:
      nelua_lower_branch31(U32.is_eq(nelua_lower_value29, U32.add(0, 7)), nelua_lower_value28, nelua_lower_value29)
    case False{}:
      nelua_lower_branch32(U32.is_eq(nelua_lower_value28, U32.add(0, 2)), nelua_lower_value28, nelua_lower_value29)

def nelua_lower_function27(+nelua_lower_value28: U32, +nelua_lower_value29: U32) -> U32:
  nelua_lower_branch30(U32.is_eq(nelua_lower_value28, U32.add(0, 1)), nelua_lower_value28, nelua_lower_value29)

def survives(x1: U32, x2: U32) -> U32:
  nelua_lower_function1(x1, x2)

def decide(x1: U32, x2: U32, x3: U32) -> U32:
  nelua_lower_function20(x1, x2, x3)

def seed_row(x1: U32, x2: U32) -> U32:
  nelua_lower_function27(x1, x2)
