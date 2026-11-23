import os
from pathlib import Path

from fastapi import FastAPI, Query

CONFIG_PATH: Path = Path(os.getenv("CONFIG_PATH", "/etc/app/config.yaml"))

allocated_memory: list[bytearray] = []

app: FastAPI = FastAPI()

@app.get("/")
def root() -> dict[str, str]:
    try:
        config_file = CONFIG_PATH.read_text()
    except FileNotFoundError:
        config_file = "<config file not mounted>"

    return {
        "greeting": os.getenv("GREETING", "<GREETING not set>"),
        "config_file": config_file,
    }


@app.get("/healthz")
def health() -> dict[str, str]:
    return {
        "status": "healthy"
    }


@app.get("/leak")
def leak(mb: int = Query(default=10, ge=1, le=64)) -> dict[str, int]:
    allocated_memory.append(bytearray(mb * 1024 * 1024))  # Allocate `mb` MB of memory

    return {
        "allocated_this_request_mb": mb,
        "allocated_memory_mb": sum(len(block) for block in allocated_memory) // (1024 * 1024)
    }
