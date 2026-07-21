AI training and inference quickstart

1. Install dependencies (from project root):

```bash
pip install -r ai/requirements.txt
```

2. Train (uses synthetic data if none provided):

```bash
python -m ai.src.training.train --out ai/src/models/water_model.joblib
```

3. Predict from a single JSON reading:

```bash
echo '{"turbidity":12.0, "ph":7.0, "tds":420.0, "temperature":27.0}' > reading.json
python -m ai.src.inference.predict --model ai/src/models/water_model.joblib --input reading.json
```

4. Run a FastAPI inference server (recommended for backend integration)

```bash
# install deps
pip install -r ai/requirements.txt

# ensure model exists (train if needed)
python -m ai.src.training.train --out ai/src/models/water_model.joblib

# run server (from project root)
uvicorn ai.src.inference.server:app --reload --port 8000
```

5. Call from Node (example in `backend/src/services/python_inference_client.js`)

```js
const { predictReading } = require('./src/services/python_inference_client');
(async () => {
	const r = await predictReading({ turbidity:12, ph:7.0, tds:420, temperature:27 });
	console.log(r);
})();
```

Notes:
- Replace `modelPredictStub` in backend with a call to the saved model for production use.
- Ensure preprocessing (feature order) matches training when integrating with the backend.
