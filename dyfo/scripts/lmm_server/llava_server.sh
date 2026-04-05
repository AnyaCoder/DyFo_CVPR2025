#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/../server_config.sh"

port="$(dyfo_effective_vllm_port)"
model="${DYFO_VLLM_MODEL:-llava-hf/llava-1.5-7b-hf}"

echo "[dyfo][lmm/llava] Starting vLLM on port $port with model $model"
vllm serve "$model" --port "$port" --chat-template "$SCRIPT_DIR/template_llava.jinja" "$@"
