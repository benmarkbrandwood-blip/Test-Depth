#!/usr/bin/env python3
"""Draw pictures on this computer with Z-Image Turbo (the model behind the hosted tool), for when the hosted service isn't there.
Usage: tools/pictures/draw_local.py OUTDIR JOBS.json     JOBS: {"name": [seed, "prompt"], ...}; pictures already in OUTDIR are skipped.
Needs the video environment (docs/skill-video-clips.md) and about 21 GB of model files in HF_HOME; takes the graphics card's lock."""
import gc, json, os, sys, time, fcntl
os.environ.setdefault("HF_HOME", "/mnt/windows/hf-video-cache")
os.environ.setdefault("HF_HUB_OFFLINE", "1")
os.environ.setdefault("PYTORCH_CUDA_ALLOC_CONF", "expandable_segments:True")
import torch
from huggingface_hub import snapshot_download, hf_hub_download
from diffusers import ZImagePipeline, ZImageTransformer2DModel
from diffusers.hooks import apply_group_offloading

out, jobs = sys.argv[1], json.load(open(sys.argv[2]))
W, H = 1536, 864
jobs = {n: j for n, j in jobs.items() if not os.path.exists(f"{out}/{n}.webp")}
if not jobs:
    sys.exit("nothing to draw")
os.makedirs(out, exist_ok=True)
lock = open(os.path.expanduser("~/.cache/llm-gpu.lock"), "a")
fcntl.flock(lock, fcntl.LOCK_EX)
cuda = torch.device("cuda")
base = snapshot_download("Tongyi-MAI/Z-Image-Turbo", allow_patterns=["model_index.json", "scheduler/*", "text_encoder/*", "tokenizer/*", "transformer/config.json", "vae/*"])


def offload(module, stream=False):
    apply_group_offloading(module, onload_device=cuda, offload_device=torch.device("cpu"), offload_type="leaf_level", use_stream=stream)


def in_memory(module):
    """The weights copied out of the file on disk: left there, they are read again at every step (a minute a step)."""
    for p in module.parameters():
        p.data = p.data.clone()


# The words first, and then the text model is dropped: both don't fit in memory together.
words = ZImagePipeline.from_pretrained(base, transformer=None, vae=None, torch_dtype=torch.bfloat16)
in_memory(words.text_encoder)
offload(words.text_encoder)
said = {}
with torch.no_grad():
    for name, (seed, prompt) in jobs.items():
        e, _ = words.encode_prompt(prompt, device=cuda, do_classifier_free_guidance=False)
        said[name] = [x.to("cpu") for x in e]
del words
gc.collect(); torch.cuda.empty_cache()
print("words done", flush=True)

unet = ZImageTransformer2DModel.from_single_file(hf_hub_download("Comfy-Org/z_image_turbo", "split_files/diffusion_models/z_image_turbo_bf16.safetensors"),
                                                 config=base, subfolder="transformer", torch_dtype=torch.bfloat16)
pipe = ZImagePipeline.from_pretrained(base, transformer=unet, text_encoder=None, tokenizer=None, torch_dtype=torch.bfloat16)
in_memory(unet)
free = torch.cuda.mem_get_info()[0] - 2.2e9         # room for the work itself and the last step
for name, part in list(unet.named_children()):      # as many layers as fit stay on the card, and the rest are passed through it
    if name != "layers":
        part.to(cuda)
for p in list(unet._parameters.values()):
    if p is not None:
        p.data = p.data.to(cuda)
free -= torch.cuda.memory_allocated()
kept = 0
for layer in unet.layers:
    need = sum(p.numel() * p.element_size() for p in layer.parameters())
    if free > need:
        layer.to(cuda)
        free -= need
        kept += 1
    else:
        offload(layer, True)
print("%d of %d layers kept on the card" % (kept, len(unet.layers)), flush=True)
pipe.vae.to(cuda)
pipe.vae.enable_tiling()
pipe.scheduler.set_shift(3.0)
for name, (seed, prompt) in jobs.items():
    t = time.time()
    with torch.no_grad():
        image = pipe(prompt_embeds=[x.to(cuda) for x in said[name]], width=W, height=H, num_inference_steps=8, guidance_scale=0.0,
                     generator=torch.Generator("cuda").manual_seed(int(seed))).images[0]
    image.save(f"{out}/{name}.part.webp", quality=95)
    os.replace(f"{out}/{name}.part.webp", f"{out}/{name}.webp")
    print(f"{name} {time.time() - t:.0f}s peak {torch.cuda.max_memory_allocated() / 1e9:.1f} GB", flush=True)
