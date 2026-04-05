#!/bin/bash

# Shared DyFo server configuration.
# You can either edit the variables below directly or create
# dyfo/scripts/server_config.local.sh for machine-specific overrides.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DYFO_SERVER_CONFIG_LOCAL="${DYFO_SERVER_CONFIG_LOCAL:-$SCRIPT_DIR/server_config.local.sh}"

if [ -f "$DYFO_SERVER_CONFIG_LOCAL" ]; then
    # shellcheck source=/dev/null
    source "$DYFO_SERVER_CONFIG_LOCAL"
fi

: "${DYFO_LMM_HOST:=localhost}"
: "${DYFO_EXPERT_HOST:=localhost}"
: "${DYFO_LMM_API_BASES:=}"
: "${DYFO_LMM_PORTS:=}"
: "${DYFO_EXPERT_URLS:=}"
: "${DYFO_EXPERT_PORTS:=}"
: "${DYFO_VLLM_MODEL:=}"
: "${DYFO_VLLM_PORT:=}"

export DYFO_LMM_HOST
export DYFO_EXPERT_HOST
export DYFO_LMM_API_BASES
export DYFO_LMM_PORTS
export DYFO_EXPERT_URLS
export DYFO_EXPERT_PORTS
export DYFO_VLLM_MODEL
export DYFO_VLLM_PORT

dyfo_csv_first() {
    local csv="$1"
    IFS=',' read -ra items <<< "$csv"
    for item in "${items[@]}"; do
        item="${item// /}"
        if [ -n "$item" ]; then
            echo "$item"
            return 0
        fi
    done
    return 1
}

dyfo_default_gpu_port() {
    local gpu_list="${CUDA_VISIBLE_DEVICES:-0}"
    IFS=',' read -ra gpus <<< "$gpu_list"
    local first_gpu="${gpus[0]// /}"
    echo $((8000 + first_gpu))
}

dyfo_effective_vllm_port() {
    if [ -n "$DYFO_VLLM_PORT" ]; then
        echo "$DYFO_VLLM_PORT"
        return 0
    fi

    if [ -n "$DYFO_LMM_PORTS" ]; then
        dyfo_csv_first "$DYFO_LMM_PORTS"
        return 0
    fi

    dyfo_default_gpu_port
}

dyfo_effective_lmm_targets() {
    if [ -n "$DYFO_LMM_API_BASES" ]; then
        echo "$DYFO_LMM_API_BASES"
        return 0
    fi

    if [ -n "$DYFO_LMM_PORTS" ]; then
        echo "${DYFO_LMM_HOST}:{${DYFO_LMM_PORTS}}/v1"
        return 0
    fi

    echo "${DYFO_LMM_HOST}:{auto from CUDA_VISIBLE_DEVICES}/v1"
}

dyfo_effective_expert_targets() {
    if [ -n "$DYFO_EXPERT_URLS" ]; then
        echo "$DYFO_EXPERT_URLS"
        return 0
    fi

    if [ -n "$DYFO_EXPERT_PORTS" ]; then
        echo "${DYFO_EXPERT_HOST}:{${DYFO_EXPERT_PORTS}}/predict"
        return 0
    fi

    echo "${DYFO_EXPERT_HOST}:{8001}/predict"
}

dyfo_print_runtime_config() {
    local label="${1:-runtime}"
    echo "[dyfo][$label] LMM targets: $(dyfo_effective_lmm_targets)"
    echo "[dyfo][$label] Expert targets: $(dyfo_effective_expert_targets)"
}
