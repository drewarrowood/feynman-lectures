import re, sys; sys.path.insert(0, '.')
from q5_restate import R; from items import ITEMS
def split(lean):
    pre, thm = lean.split("theorem t", 1) if "\ndef " in "\n" + lean.split("theorem t")[0] else ("", lean.split("theorem t", 1)[1])
    body = thm.rsplit(":= sorry", 1)[0]
    # binders before the top-level ' : ' that starts the statement (first ':' at bracket depth 0)
    d = 0
    for k, ch in enumerate(body):
        if ch in "([{⦃": d += 1
        elif ch in ")]}⦄": d -= 1
        elif ch == ":" and d == 0 and body[k+1] != "=": break
    binders, concl = body[:k].strip(), body[k+1:].strip()
    prop = f"∀ {binders}, {concl}" if binders else concl
    return pre.strip(), prop
TAC = """by
  first
  | exact Iff.rfl
  | (constructor <;> intro h <;> intros <;> simp_all [eq_comm, Nat.add_comm, Nat.mul_comm, div_eq_mul_inv, not_lt, ge_iff_le, gt_iff_lt])
  | aesop
  | (simp only [Irrational, Set.mem_range, not_exists]; constructor <;> intro h q hq <;> exact h q hq.symm)
  | (constructor <;> intro h <;> intros <;> first | tauto | (by_contra hc; simp_all))"""
OVR = {
 ("darapti-import", 2): "by\n  constructor <;> (intro h α S P R a b c; first | exact h S P R c a b | exact h S P R b c a)",
 ("darapti-import", 3): "by\n  constructor <;> (intro h α S P R a b c; obtain ⟨x, h1, h2⟩ := h S P R a b c; exact ⟨x, h2, h1⟩)",
 ("nat-sub", 2): "by\n  constructor <;> intro h a b <;> exact (h a b).symm",
 ("nat-sub", 3): "by\n  constructor <;> intro h a b <;> exact h b a",
 ("bad-prime-def", 2): "by\n  constructor <;> (intro h n hn; obtain ⟨p, h1, h2⟩ := h n hn; exact ⟨p, h2, h1⟩)",
 ("king-forall", 2): "by\n  constructor <;> (intro h Person K B x; have := @h Person K B x; tauto)",
 ("king-russell", 2): "by\n  constructor <;> (intro h Person K B; obtain ⟨x, h1, h2, h3⟩ := @h Person K B; exact ⟨x, h1, h3, h2⟩)",
}
out = ["import Mathlib", "set_option linter.unusedVariables false", ""]
for n, it in enumerate(ITEMS[:24]):
    pre0, p0 = split(it["lean"])
    for v, L in enumerate(R[it["id"]]["lean"]):
        pre1, p1 = split(L)
        out += [f"namespace Q5_{n:02d}_v{v+1} -- {it['id']}"]
        if pre0: out += [pre0]
        if pre1 and pre1 != pre0: out += [pre1]
        out += [f"theorem equiv : ({p0}) ↔ ({p1}) := {OVR.get((it['id'], v+1), TAC)}", f"end Q5_{n:02d}_v{v+1}", ""]
open("/workspace/fidelity-experiments/results/Q5/Q5_equiv.lean", "w").write("\n".join(out))
print(len(out))
