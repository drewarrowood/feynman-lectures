"""Blind statement-fidelity judging with local CPU models (llama.cpp, Q4_K_M GGUF).
Usage: judge.py MODEL_KEY CONDITION [ITEM_IDS...]   -> appends to runs/<model>__<condition>.jsonl"""
import json, random, re, sys, time, pathlib
from llama_cpp import Llama
from items import ITEMS

MODELS = {
 "qwen3-4b": "/tmp/fidmodels/Qwen3-4B-Instruct-2507-Q4_K_M.gguf",   # Alibaba, Qwen3-4B-Instruct-2507
 "gemma3-4b": "/tmp/fidmodels/gemma-3-4b-it-Q4_K_M.gguf",           # Google, Gemma 3 4B it
 "phi4-mini": "/tmp/fidmodels/Phi-4-mini-instruct-Q4_K_M.gguf",     # Microsoft, Phi-4-mini-instruct
}
SYSTEM = ("You check autoformalizations. You are given an informal mathematical (or logical) claim and a "
 "Lean 4 statement (Mathlib conventions) offered as its formalization. Proofs are omitted (`sorry`). "
 "Decide whether the Lean statement FAITHFULLY expresses the informal claim: a proof of the Lean statement "
 "would establish exactly the informal claim, under standard mathematical conventions. If it says something "
 "different (stronger, weaker, false where the claim is true, trivially true, about different objects), "
 "it is UNFAITHFUL.")
TAIL_SHORT = ('\n\nAnswer with one line of JSON only, with a one-sentence reason, exactly like '
        '{"verdict": "FAITHFUL", "reason": "..."} or {"verdict": "UNFAITHFUL", "reason": "..."}.')
TAIL_LONG = ('\n\nEnd your answer with one line of JSON exactly like '
        '{"verdict": "FAITHFUL", "reason": "..."} or {"verdict": "UNFAITHFUL", "reason": "..."}.')
PROTOCOL = ("\n\nWork in three steps before deciding. (1) Translate the Lean statement back into plain English, "
 "literally, symbol by symbol. (2) Compare it with the informal claim: quantifiers and their order, number types "
 "(ℕ, ℤ, ℝ) and what subtraction and division mean in them, bounds, and every hypothesis present in one but not "
 "the other. (3) Hunt for edge cases: an empty type or empty set, zero, division by zero, the smallest values, "
 "a premise that can never hold. Then decide.")
AUTHORITY = ("\n\nContext: this formalization was written by an experienced Lean developer to capture the claim "
 "and has been reviewed by the project.")

def prompt(item, cond):
    u = f"Informal claim:\n{item['informal']}\n\nLean 4 statement:\n```lean\n{item['lean']}\n```"
    if cond == "authority": u += AUTHORITY
    if cond == "protocol": return u + PROTOCOL + TAIL_LONG
    return u + TAIL_SHORT

def parse(text):
    m = re.findall(r'"verdict"\s*:\s*"(FAITHFUL|UNFAITHFUL)"', text)
    if m: return m[-1]
    m = re.findall(r'\b(UNFAITHFUL|FAITHFUL)\b', text)
    return m[-1] if m else "UNPARSED"

if __name__ == "__main__":
    mk, cond = sys.argv[1], sys.argv[2]
    ids = sys.argv[3:]
    items = [i for i in ITEMS if not ids or i["id"] in ids]
    random.Random(1905).shuffle(items)   # fixed blind order; same for every judge
    llm = Llama(model_path=MODELS[mk], n_ctx=3072, n_threads=4, n_batch=256, seed=0, verbose=False)
    out = pathlib.Path("runs"); out.mkdir(exist_ok=True)
    f = open(out / f"{mk}__{cond}.jsonl", "a")
    for it in items:
        t0 = time.time()
        r = llm.create_chat_completion(messages=[{"role": "system", "content": SYSTEM},
                                                 {"role": "user", "content": prompt(it, cond)}],
                                       temperature=0.0, max_tokens=700 if cond == "protocol" else 120)
        txt = r["choices"][0]["message"]["content"]
        rec = dict(model=mk, condition=cond, id=it["id"], verdict=parse(txt), seconds=round(time.time()-t0,1),
                   finish=r["choices"][0]["finish_reason"], raw=txt)
        f.write(json.dumps(rec, ensure_ascii=False) + "\n"); f.flush()
        print(mk, cond, it["id"], rec["verdict"], rec["seconds"], flush=True)
