"""Arbiter: fp32 GPU (sdpa) and bf16 eager-attention GPU final logit diffs for all 24 items."""
import torch, json
from lib import *
res = {}
for tag, dt, attn in [("fp32_sdpa", torch.float32, "sdpa"), ("bf16_eager", torch.bfloat16, "eager")]:
    tok = AutoTokenizer.from_pretrained(HF["qwen3-4b"])
    mdl = AutoModelForCausalLM.from_pretrained(HF["qwen3-4b"], dtype=dt, attn_implementation=attn).to(DEV).eval()
    m = M.__new__(M); m.tok = tok; m.model = mdl
    for it in ITEMS24:
        b = m.item_build(it)
        with torch.no_grad(): lg = mdl(input_ids=torch.tensor([b["ids"]], device=DEV), use_cache=False).logits[0, b["P1"]].float()
        res.setdefault(it["id"], {})[tag] = float(lg[b["tB"]] - lg[b["tA"]])
    del mdl; torch.cuda.empty_cache()
json.dump(res, open("/root/out/repro/qwen3-4b__arbiter.json", "w"), indent=1)
for k, v in res.items(): print(k, {a: round(x, 3) for a, x in v.items()})
