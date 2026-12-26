import argparse, glob, time, torch
from diffusers import LTXConditionPipeline
from diffusers.pipelines.ltx.pipeline_ltx_condition import LTXVideoCondition
from diffusers.hooks import apply_group_offloading
from diffusers.utils import export_to_video, load_image
from transformers import T5EncoderModel

p = argparse.ArgumentParser()
p.add_argument("--keys", required=True, help="path:frame_index,path:frame_index,...")
p.add_argument("--prompt", required=True)
p.add_argument("--out", default="outputs/linked.mp4")
p.add_argument("--width", type=int, default=576)
p.add_argument("--height", type=int, default=320)
p.add_argument("--frames", type=int, default=145)
p.add_argument("--steps", type=int, default=40)
p.add_argument("--seed", type=int, default=42)
p.add_argument("--neg", default=None, help="replace the built-in negative prompt (the default forbids morphing, which a scene of something coming apart needs)")
a = p.parse_args()

base = "/mnt/windows/hf-video-cache/hub/models--Lightricks--LTX-Video/snapshots/"
new = "/mnt/windows/hf-video-cache/hub/models--Lightricks--LTX-Video-0.9.5/snapshots/"
v1 = glob.glob(base + "*")[0]
v95 = glob.glob(new + "*")[0]
t0 = time.time()
te = T5EncoderModel.from_pretrained(v1 + "/text_encoder", torch_dtype=torch.bfloat16)
pipe = LTXConditionPipeline.from_pretrained(v95, text_encoder=te, torch_dtype=torch.bfloat16)
dev = torch.device("cuda")
pipe.transformer.enable_layerwise_casting(storage_dtype=torch.float8_e4m3fn, compute_dtype=torch.bfloat16)
pipe.transformer.enable_group_offload(onload_device=dev, offload_device=torch.device("cpu"), offload_type="leaf_level", use_stream=True)
apply_group_offloading(pipe.text_encoder, onload_device=dev, offload_type="leaf_level")
apply_group_offloading(pipe.vae, onload_device=dev, offload_type="leaf_level")
print("loaded in %.0fs" % (time.time() - t0), flush=True)

conds = []
for item in a.keys.split(","):
    parts = item.split(":")
    strength = float(parts[2]) if len(parts) > 2 else 1.0
    conds.append(LTXVideoCondition(image=load_image(parts[0]), frame_index=int(parts[1]), strength=strength))
neg = a.neg or "worst quality, blurry, jittery, distorted, text, watermark, logo, warped, morphing, melting, rubbery, wobbling, deformed, bending hull, changing shape"
t1 = time.time()
frames = pipe(conditions=conds, prompt=a.prompt, negative_prompt=neg, width=a.width, height=a.height,
              num_frames=a.frames, num_inference_steps=a.steps, generator=torch.Generator("cpu").manual_seed(a.seed)).frames[0]
export_to_video(frames, a.out, fps=24)
print("saved", a.out, "in %.0fs" % (time.time() - t1), "peak VRAM %.2f GB" % (torch.cuda.max_memory_allocated() / 1e9))
