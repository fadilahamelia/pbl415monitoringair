import numpy as np
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.ensemble import RandomForestClassifier


FEATURE_ORDER = ['turbidity', 'ph', 'tds', 'temperature']


def build_features(df):
    # ensure columns present and in order
    X = df.reindex(columns=FEATURE_ORDER)
    return X.values.astype(float)


def make_pipeline(random_state=42):
    clf = RandomForestClassifier(n_estimators=100, random_state=random_state)
    pipe = Pipeline([
        ('scaler', StandardScaler()),
        ('clf', clf),
    ])
    return pipe
