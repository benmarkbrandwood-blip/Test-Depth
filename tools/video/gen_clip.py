import argparse, time, torch
from diffusers import LTXPipeline, LTXImageToVideoPipeline, AutoModel
from diffusers.hooks import apply_group_offloading
from diffusers.utils import export_to_video, load_image

p = argparse.ArgumentParser()
p.add_argument("--prompt", required=True)
p.add_argument("--image", default=None, help="optional keyframe for image-to-video")
p.add_argument("--out", default="outputs/test.mp4")
p.add_argument("--width", type=int, default=512)    # multiple of 32
p.add_argument("--height", type=int, default=320)   # multiple of 32
p.add_argument("--frames", type=int, default=49)    # 8*n + 1
p.add_argument("--steps", type=int, default=30)
p.add_argument("--seed", type=int, default=42)
a = p.parse_args()

MODEL = "Lightricks/LTX-Video"
t0 = time.time()
transformer = AutoModel.from_pretrained(MODEL, subfolder="transformer", torch_dtype=torch.bfloat16)
transformer.enable_layerwise_casting(storage_dtype=torch.float8_e4m3fn, compute_dtype=torch.bfloat16)

Pipe = LTXImageToVideoPipeline if a.image else LTXPipeline
pipe = Pipe.from_pretrained(MODEL, transformer=transformer, torch_dtype=torch.bfloat16)

dev, cpu = torch.device("cuda"), torch.device("cpu")
pipe.transformer.enable_group_offload(onload_device=dev, offload_device=cpu, offload_type="leaf_level", use_stream=True)
apply_group_offloading(pipe.text_encoder, onload_device=dev, offload_type="leaf_level")
apply_group_offloading(pipe.vae, onload_device=dev, offload_type="leaf_level")
print("loaded in %.0fs" % (time.time() - t0), flush=True)

neg = "worst quality, blurry, jittery, distorted, text, watermark, logo"
kw = dict(prompt=a.prompt, negative_prompt=neg, width=a.width, height=a.height,
          num_frames=a.frames, num_inference_steps=a.steps,
          generator=torch.Generator("cpu").manual_seed(a.seed))
if a.image:
    kw["image"] = load_image(a.image)
t1 = time.time()
frames = pipe(**kw).frames[0]
export_to_video(frames, a.out, fps=24)
print("saved", a.out, "in %.0fs" % (time.time() - t1), "peak VRAM %.2f GB" % (torch.cuda.max_memory_allocated() / 1e9))
