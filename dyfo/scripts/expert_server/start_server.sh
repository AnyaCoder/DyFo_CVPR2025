#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=/dev/null
source "$SCRIPT_DIR/../server_config.sh"

# If CUDA_VISIBLE_DEVICES is not set, default to 0
if [ -z "$CUDA_VISIBLE_DEVICES" ]; then
    CUDA_VISIBLE_DEVICES="0"
fi

# Get CUDA_VISIBLE_DEVICES environment variable
IFS=',' read -ra GPUS <<< "$CUDA_VISIBLE_DEVICES"

if [ -n "$DYFO_EXPERT_PORTS" ]; then
    IFS=',' read -ra CONFIGURED_PORTS <<< "$DYFO_EXPERT_PORTS"
else
    CONFIGURED_PORTS=()
fi

cd "$SCRIPT_DIR"

# Start a service for each GPU
for i in "${!GPUS[@]}"; do
    gpu_id="${GPUS[$i]// /}"
    configured_port="${CONFIGURED_PORTS[$i]// /}"
    if [ -n "$configured_port" ]; then
        PORT="$configured_port"
    else
        PORT=$((8000 + gpu_id))
    fi
    echo "Starting server on port $PORT"
    # Set CUDA device and start service
    CUDA_VISIBLE_DEVICES="$gpu_id" python model_service.py --port "$PORT" --max_batch_size 12 &
done

# Wait for all background processes to complete
wait
