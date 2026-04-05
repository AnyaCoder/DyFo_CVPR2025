#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/../server_config.sh"

gpu_list="${CUDA_VISIBLE_DEVICES:-0}"
IFS=',' read -ra GPULIST <<< "$gpu_list"
port="$(dyfo_effective_vllm_port)"
model="${DYFO_VLLM_MODEL:-Qwen/Qwen2.5-VL-7B-Instruct}"

echo "[dyfo][lmm/qwen] Starting vLLM on port $port with model $model"
vllm serve "$model" --port "$port" "$@"
