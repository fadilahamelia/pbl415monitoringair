# AI Module

Modul AI untuk analisis data deret waktu kejernihan air berbasis data sensor turbidity.

## Tanggung Jawab

- Menyiapkan pipeline data time-series.
- Feature engineering untuk signal turbidity.
- Training, evaluasi, dan versioning model.
- Menyediakan artefak model untuk inferensi real-time/batch.

## Struktur Singkat

- `src/data/` -> Data mentah dan data proses.
- `src/features/` -> Transformasi/feature extraction.
- `src/training/` -> Script training.
- `src/inference/` -> Logic prediksi.
- `src/evaluation/` -> Metrik dan validasi model.
- `notebooks/` -> Eksplorasi eksperimen.
- `experiments/` -> Tracking hasil eksperimen.
