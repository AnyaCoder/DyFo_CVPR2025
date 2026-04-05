#!/bin/bash

# Copy this file to dyfo/scripts/server_config.local.sh and edit it, or
# point DYFO_SERVER_CONFIG_LOCAL to another path before running the scripts.

# Option 1: give full vLLM OpenAI-compatible base URLs directly.
# /v1 will be appended automatically in Python if you omit it.
# export DYFO_LMM_API_BASES="http://server-a:8000/v1,http://server-b:8000/v1"

# Option 2: use one host with multiple vLLM ports.
# export DYFO_LMM_HOST="10.0.0.8"
# export DYFO_LMM_PORTS="8000,8001,8002,8003"

# Optional: control the model and local startup port used by qwen_server.sh.
# export DYFO_VLLM_MODEL="Qwen/Qwen2.5-VL-7B-Instruct"
# export DYFO_VLLM_PORT="8000"

# Option 1: give full expert endpoints directly.
# /predict will be appended automatically in Python if you omit it.
# export DYFO_EXPERT_URLS="http://server-c:9001/predict,http://server-d:9001/predict"

# Option 2: use one host with multiple expert ports.
# export DYFO_EXPERT_HOST="10.0.0.9"
# export DYFO_EXPERT_PORTS="9001,9002"
