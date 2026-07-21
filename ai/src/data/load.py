import pandas as pd
from pathlib import Path


def load_csv(path: str):
    p = Path(path)
    if not p.exists():
        raise FileNotFoundError(f"Data file not found: {path}")
    return pd.read_csv(p)


def ensure_data_exists(path: str):
    p = Path(path)
    if not p.exists():
        p.parent.mkdir(parents=True, exist_ok=True)
        # no-op: caller may generate synthetic data
    return p
