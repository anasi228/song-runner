import sys, json, time, os
from pathlib import Path
ROOT = Path("/workspace/ACE-Step-1.5"); sys.path.insert(0, str(ROOT))
from acestep.handler import AceStepHandler
from acestep.llm_inference import LLMHandler
from acestep.inference import GenerationParams, GenerationConfig, generate_music
jobs = json.load(open(sys.argv[1])); out = Path(sys.argv[2]); out.mkdir(parents=True, exist_ok=True)
use_lm = sys.argv[3] == "lm"
dit = AceStepHandler()
print(dit.initialize_service(project_root=str(ROOT), config_path=os.environ.get("CFG", "acestep-v15-turbo"), device="cuda"), flush=True)
llm = None
if use_lm:
    llm = LLMHandler()
    print(llm.initialize(checkpoint_dir=str(ROOT / "checkpoints"), lm_model_path="acestep-5Hz-lm-1.7B", backend="pt", device="cuda"), flush=True)
for j in jobs:
    t = time.time()
    p = GenerationParams(caption=j["caption"], lyrics=j["lyrics"], vocal_language=j["lang"], duration=j["dur"], bpm=j.get("bpm"),
                         thinking=use_lm, use_cot_caption=False, use_cot_language=False, use_cot_metas=use_lm)
    r = generate_music(dit, llm, p, GenerationConfig(batch_size=2, audio_format="wav"), save_dir=str(out / j["name"]))
    print("DONE", j["name"], r.success, getattr(r, "error", None), [a["path"] for a in (r.audios or [])], f"{time.time()-t:.0f}s", flush=True)
