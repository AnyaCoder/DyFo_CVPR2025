import os
import base64
import io

from openai import OpenAI, AsyncOpenAI
from PIL import Image
import math


def _parse_csv_env(env_name):
    value = os.environ.get(env_name, "")
    return [item.strip() for item in value.split(",") if item.strip()]


def _normalize_openai_base_url(base_url):
    normalized = base_url.rstrip("/")
    if not normalized.endswith("/v1"):
        normalized = f"{normalized}/v1"
    return normalized


def _normalize_expert_url(url):
    normalized = url.rstrip("/")
    if not normalized.endswith("/predict"):
        normalized = f"{normalized}/predict"
    return normalized


def _get_gpu_ports(base_port=8000):
    gpu_ids = [int(x.strip()) for x in os.environ.get("CUDA_VISIBLE_DEVICES", "0").split(",") if x.strip()]
    return [base_port + gpu_id for gpu_id in gpu_ids]


def _get_lmm_api_bases():
    configured_bases = _parse_csv_env("DYFO_LMM_API_BASES")
    if configured_bases:
        return [_normalize_openai_base_url(base_url) for base_url in configured_bases]

    env_ports = _parse_csv_env("DYFO_LMM_PORTS")
    if env_ports:
        ports = [int(item) for item in env_ports]
    else:
        ports = _get_gpu_ports(base_port=8000)

    host = os.environ.get("DYFO_LMM_HOST", "localhost").strip() or "localhost"
    return [f"http://{host}:{port}/v1" for port in ports]


def get_expert_urls(default_ports=None):
    configured_urls = _parse_csv_env("DYFO_EXPERT_URLS")
    if configured_urls:
        return [_normalize_expert_url(url) for url in configured_urls]

    if default_ports is None:
        default_ports = [8001]

    env_ports = _parse_csv_env("DYFO_EXPERT_PORTS")
    if env_ports:
        ports = [int(item) for item in env_ports]
    else:
        ports = default_ports

    host = os.environ.get("DYFO_EXPERT_HOST", "localhost").strip() or "localhost"
    return [f"http://{host}:{port}/predict" for port in ports]


def get_expert_ports(default_ports=None):
    """Backward-compatible helper that returns only expert ports."""
    if default_ports is None:
        default_ports = [8001]

    env_ports = _parse_csv_env("DYFO_EXPERT_PORTS")
    if not env_ports:
        return default_ports

    return [int(item) for item in env_ports]


# Configure OpenAI client load balancing
def get_openai_clients_and_models(model_name="Qwen/Qwen2-VL-7B-Instruct"):
    api_key = "EMPTY"
    api_bases = _get_lmm_api_bases()

    clients = []
    models = []
    
    # Create one client per configured vLLM endpoint.
    for api_base in api_bases:
        client = AsyncOpenAI(
            api_key=api_key,
            base_url=api_base,
            timeout=3600
        )
        clients.append(client)
        models.append(model_name)
        
    return clients, models

# # Get all clients and models
# clients, models = get_openai_clients_and_models()

def split_list(lst, n):
    """Split a list into n (roughly) equal-sized chunks"""
    chunk_size = math.ceil(len(lst) / n)  # integer division
    return [lst[i:i+chunk_size] for i in range(0, len(lst), chunk_size)]

def get_chunk(lst, n, k):
    chunks = split_list(lst, n)
    return chunks[k]

def is_none(value):
    if value is None:
        return True
    if type(value) is float and math.isnan(value):
        return True
    if type(value) is str and value.lower() == 'nan':
        return True
    if type(value) is str and value.lower() == 'none':
        return True
    return False

def get_options(row, options):
    parsed_options = []
    for option in options:
        option_value = row[option]
        if is_none(option_value):
            break
        parsed_options.append(option_value)
    return parsed_options

def load_image_from_base64(base64_str):
    image_bytes = base64.b64decode(base64_str)
    image = Image.open(io.BytesIO(image_bytes)).convert('RGB')
    return image
