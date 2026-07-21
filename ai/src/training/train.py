"""Train a simple water-quality classifier and save the model.

This script will generate synthetic data if no CSV is provided.
"""
import argparse
from pathlib import Path
import joblib
import numpy as np
import pandas as pd

from ..utils.preprocess import make_pipeline, build_features


def make_synthetic(n=2000, seed=0):
    rng = np.random.RandomState(seed)
    turbidity = rng.normal(loc=4, scale=3, size=n)
    ph = rng.normal(loc=7.2, scale=0.6, size=n)
    tds = rng.normal(loc=300, scale=80, size=n)
    temperature = rng.normal(loc=27, scale=3, size=n)

    # label rules: mark problematic when multiple thresholds exceeded
    labels = []
    for t, p, d, temp in zip(turbidity, ph, tds, temperature):
        votes = 0
        if d > 350:
            votes += 1
        if t > 10:
            votes += 1
        if p < 6.5 or p > 8.5:
            votes += 1
        labels.append(1 if votes >= 2 else 0)

    df = pd.DataFrame({
        'turbidity': turbidity.clip(min=0),
        'ph': ph,
        'tds': tds.clip(min=0),
        'temperature': temperature,
        'recommend': labels,
    })
    return df


def train_and_save(data_path: str | None, out_path: str):
    if data_path:
        df = pd.read_csv(data_path)
    else:
        df = make_synthetic()

    X = build_features(df)
    y = df['recommend'].values

    pipe = make_pipeline()
    pipe.fit(X, y)

    out = Path(out_path)
    out.parent.mkdir(parents=True, exist_ok=True)
    joblib.dump(pipe, out)
    print(f"Saved model to {out}")


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--data', help='CSV file with training data (optional)')
    p.add_argument('--out', default='ai/src/models/water_model.joblib')
    args = p.parse_args()
    train_and_save(args.data, args.out)


if __name__ == '__main__':
    main()
