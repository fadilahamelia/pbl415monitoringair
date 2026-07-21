from fastapi import FastAPI
from pydantic import BaseModel
import joblib
from pathlib import Path
from typing import Optional

from ..utils.preprocess import build_features


MODEL_PATH = Path(__file__).resolve().parents[1] / 'models' / 'water_model.joblib'

app = FastAPI(title='Water Quality Inference')


class Reading(BaseModel):
    turbidity: Optional[float]
    ph: Optional[float]
    tds: Optional[float]
    temperature: Optional[float]


def load_model(path: Path = MODEL_PATH):
    if not path.exists():
        raise FileNotFoundError(f"Model not found: {path}")
    return joblib.load(path)


_MODEL = None


@app.on_event('startup')
def startup():
    global _MODEL
    _MODEL = load_model()


@app.post('/predict')
def predict(reading: Reading):
    # build DataFrame-like row
    row = {k: getattr(reading, k) for k in ['turbidity', 'ph', 'tds', 'temperature']}
    import pandas as pd
    df = pd.DataFrame([row])
    X = build_features(df)
    prob = float(_MODEL.predict_proba(X)[0, 1])
    recommend = prob >= 0.65
    return {'probability': prob, 'recommend': recommend}
