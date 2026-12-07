"""GPU-side helpers for the fidelity experiment queue. Same prompt/tokenisation as fidelity-interp/extract.py."""
import json, sys, re, pathlib, time, contextlib, numpy as np, torch
from transformers import AutoTokenizer, AutoModelForCausalLM
HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from items import ITEMS
_src = (HERE / "judge.py").read_text().replace("from llama_cpp import Llama", "").split('if __name__ == "__main__":')[0]
_ns = {}; exec(compile(_src, "judge.py", "exec"), _ns)
SYSTEM, prompt, parse = _ns["SYSTEM"], _ns["prompt"], _ns["parse"]
ITEMS24 = ITEMS[:24]; BYID = {i["id"]: i for i in ITEMS}
HF = {"qwen3-4b": "/root/hf/qwen3-4b-instruct-2507", "gemma3-4b": "/root/hf/gemma-3-4b-it"}
PREFIX = '{"verdict": "'
DEV = "cuda"

class M:
    def __init__(self, key):
        self.key = key
        self.tok = AutoTokenizer.from_pretrained(HF[key])
        self.model = AutoModelForCausalLM.from_pretrained(HF[key], dtype=torch.bfloat16).to(DEV).eval()
        self.model.requires_grad_(False)
        m = self.model
        self.lm = m.model.language_model if hasattr(m.model, "language_model") else m.model
        self.layers, self.norm, self.head = self.lm.layers, self.lm.norm, m.get_output_embeddings()
        self.NL = len(self.layers)
        cfg = self.lm.config if hasattr(self.lm, "config") else m.config
        self.nH = cfg.num_attention_heads; self.hd = getattr(cfg, "head_dim", cfg.hidden_size // cfg.num_attention_heads)

    def chat(self, user, system=SYSTEM):
        msgs = ([{"role": "system", "content": system}] if system is not None else []) + [{"role": "user", "content": user}]
        return self.tok.apply_chat_template(msgs, add_generation_prompt=True, tokenize=False)

    def build(self, user, system=SYSTEM, words=("FAITHFUL", "UNFAITHFUL"), prefix=PREFIX):
        """ids up to the first token where the two verdict words differ (exactly as extract.py)."""
        ptxt = self.chat(user, system)
        pid = self.tok(ptxt, add_special_tokens=False)["input_ids"]
        fa = self.tok(ptxt + prefix + words[0], add_special_tokens=False)["input_ids"]
        un = self.tok(ptxt + prefix + words[1], add_special_tokens=False)["input_ids"]
        c = 0
        while fa[c] == un[c]: c += 1
        ids = fa[:c]; assert ids[:len(pid)] == pid
        return dict(ids=ids, P0=len(pid) - 1, P1=c - 1, tA=fa[c], tB=un[c], ptxt=ptxt)

    def item_build(self, it, cond="plain"):
        return self.build(prompt(it, cond))

    @torch.no_grad()
    def run(self, b, hooks=(), states=False):
        """One forward. Returns ld = logit(tB) - logit(tA) at P1 (UNFAITHFUL - FAITHFUL), and optionally
        the pre-norm residual after each layer at P0 and P1 (as extract.py stored them)."""
        H0, H1, hs = [], [], []
        if states:
            def cap(mod, inp, out):
                x = out[0] if isinstance(out, tuple) else out
                H0.append(x[0, b["P0"]].float()); H1.append(x[0, b["P1"]].float())
            hs = [L.register_forward_hook(cap) for L in self.layers]
        try:
            out = self.model(input_ids=torch.tensor([b["ids"]], device=DEV), use_cache=False, output_hidden_states=states)
        finally:
            for h in hs: h.remove()
        lg = out.logits[0, b["P1"]].float()
        r = dict(ld=float(lg[b["tB"]] - lg[b["tA"]]), top1=int(lg.argmax()), logits_last=lg)
        if states:
            emb = out.hidden_states[0][0]
            r["h0"] = torch.stack([emb[b["P0"]].float()] + H0).cpu(); r["h1"] = torch.stack([emb[b["P1"]].float()] + H1).cpu()
        return r

    @torch.no_grad()
    def lens(self, H):   # H: [L, d] pre-norm residuals -> logits via final norm + unembedding (as extract.py)
        return self.head(self.norm(H.to(DEV).to(torch.bfloat16))).float().cpu()

    @torch.no_grad()
    def generate(self, user, system=SYSTEM, max_new_tokens=120, temperature=0.0, seed=0):
        ptxt = self.chat(user, system)
        ids = self.tok(ptxt, add_special_tokens=False, return_tensors="pt")["input_ids"].to(DEV)
        kw = dict(max_new_tokens=max_new_tokens, do_sample=temperature > 0, pad_token_id=self.tok.eos_token_id)
        if temperature > 0: torch.manual_seed(seed); kw.update(temperature=temperature, top_p=1.0, top_k=0)
        else: kw.update(temperature=None, top_p=None, top_k=None)
        g = self.model.generate(ids, **kw)
        return self.tok.decode(g[0, ids.shape[1]:], skip_special_tokens=True)

# ---------- interventions (context managers that register hooks)
@contextlib.contextmanager
def hooks(handles):
    try: yield
    finally:
        for h in handles: h.remove()

def ablate(m, comps, means):
    """comps: list of ('mlp', layer) or ('head', layer, h). means: dict comp -> mean vector (torch, on DEV, bf16).
    Mean-ablation at every position."""
    hs = []; by_layer_heads = {}
    for c in comps:
        if c[0] == "mlp":
            mu = means[c]
            hs.append(m.layers[c[1]].mlp.register_forward_hook(lambda mod, i, o, mu=mu: mu.expand_as(o).to(o.dtype)))
        else: by_layer_heads.setdefault(c[1], []).append(c[2])
    for L, heads in by_layer_heads.items():
        def pre(mod, args, heads=heads, L=L):
            x = args[0].clone()
            for h in heads: x[..., h * m.hd:(h + 1) * m.hd] = means[("head", L, h)].to(x.dtype)
            return (x,) + tuple(args[1:])
        hs.append(m.layers[L].self_attn.o_proj.register_forward_pre_hook(pre))
    return hooks(hs)

@torch.no_grad()
def component_means(m, builds):
    """Mean output of every head (o_proj input slice) and every MLP over all positions of all given prompts."""
    S = {}; N = [0]
    hs = []
    for L in range(m.NL):
        def pre(mod, args, L=L):
            x = args[0][0].float(); S[("attn", L)] = S.get(("attn", L), 0) + x.sum(0)
        def mo(mod, i, o, L=L):
            S[("mlp", L)] = S.get(("mlp", L), 0) + o[0].float().sum(0)
        hs.append(m.layers[L].self_attn.o_proj.register_forward_pre_hook(pre)); hs.append(m.layers[L].mlp.register_forward_hook(mo))
    with hooks(hs):
        for b in builds:
            m.model(input_ids=torch.tensor([b["ids"]], device=DEV), use_cache=False); N[0] += len(b["ids"])
    means = {}
    for L in range(m.NL):
        a = S[("attn", L)] / N[0]
        for h in range(m.nH): means[("head", L, h)] = a[h * m.hd:(h + 1) * m.hd].to(torch.bfloat16)
        means[("mlp", L)] = (S[("mlp", L)] / N[0]).to(torch.bfloat16)
    return means

def jdump(path, rows):
    with open(path, "a") as f:
        for r in rows: f.write(json.dumps(r, ensure_ascii=False) + "\n")
