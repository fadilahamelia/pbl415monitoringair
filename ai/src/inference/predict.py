"""Simple inference script to load model and predict recommendation for readings."""
import argparse
import json
from pathlib import Path
import joblib
import pandas as pd

from ..utils.preprocess import build_features


def load_model(path: str):
    p = Path(path)
    if not p.exists():
        raise FileNotFoundError(f"Model not found: {path}")
    return joblib.load(p)


def predict_from_json(model, json_path: str):
    with open(json_path, 'r') as fh:
        obj = json.load(fh)
    df = pd.DataFrame([obj])
    X = build_features(df)
    prob = model.predict_proba(X)[0, 1]
    decision = prob >= 0.65
    return {'probability': float(prob), 'recommend': bool(decision)}


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--model', default='ai/src/models/water_model.joblib')
    p.add_argument('--input', required=True, help='JSON file with reading, keys: turbidity,ph,tds,temperature')
    args = p.parse_args()

    model = load_model(args.model)
    out = predict_from_json(model, args.input)
    print(json.dumps(out, indent=2))


if __name__ == '__main__':
    main()
