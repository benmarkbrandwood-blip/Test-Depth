#!/bin/bash
# Run one video script on the graphics card: waits for it to be free, takes the shared lock.
# Usage: tools/video/run.sh gen_link.py --keys a.png:0,b.png:72 --prompt "..." --out out.mp4
# Needs the environment in docs/skill-video-clips.md (VIDEO_HOME, default ~/spaceship_test).
HOME_DIR="${VIDEO_HOME:-$HOME/spaceship_test}"
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HOME_DIR/.venv/bin/activate"
export HF_HOME=/mnt/windows/hf-video-cache PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True HF_HUB_ETAG_TIMEOUT=8 HF_HUB_DOWNLOAD_TIMEOUT=30
until [ "$(nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits)" -lt 1500 ]; do sleep 15; done
script="$1"; shift
flock -x ~/.cache/llm-gpu.lock timeout 600 python "$HERE/$script" "$@"
