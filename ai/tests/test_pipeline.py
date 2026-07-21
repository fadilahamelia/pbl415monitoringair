import tempfile
import json
from pathlib import Path
from ai.src.training.train import train_and_save
from ai.src.inference.predict import load_model, predict_from_json


def test_train_and_predict():
    with tempfile.TemporaryDirectory() as td:
        model_path = Path(td) / 'model.joblib'
        # train synthetic model
        train_and_save(None, str(model_path))

        model = load_model(str(model_path))

        # create a bad reading that should recommend
        reading = {
            'turbidity': 12.0,
            'ph': 7.0,
            'tds': 420.0,
            'temperature': 27.0,
        }

        # write json
        input_path = Path(td) / 'reading.json'
        input_path.write_text(json.dumps(reading))

        out = predict_from_json(model, str(input_path))
        assert 'probability' in out
        assert isinstance(out['probability'], float)