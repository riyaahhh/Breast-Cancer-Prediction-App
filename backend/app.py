import pickle
import numpy as np
from flask import Flask, request, jsonify
from flask_cors import CORS

app = Flask(__name__)
CORS(app)

# ---------- Load model & scaler ----------
try:
    with open('breast_cancer_model.pkl', 'rb') as f:
        model = pickle.load(f)
    with open('breast_cancer_scaler.pkl', 'rb') as f:
        scaler = pickle.load(f)
    print("✅ Model and scaler loaded successfully")
except FileNotFoundError:
    print("⚠️  Model files not found — run train_model.py first")
    model, scaler = None, None

# Dataset means for remaining 20 features (we only expose top 10 to users)
REMAINING_MEANS = [
    0.405, 1.216, 2.866, 40.34, 0.007041, 0.02548,
    0.03189, 0.01170, 0.02054, 0.003795,
    16.27, 25.68, 107.3, 880.6, 0.1323, 0.2543,
    0.2722, 0.1146, 0.2900, 0.08374
]

FEATURE_NAMES = [
    "mean radius", "mean texture", "mean perimeter", "mean area",
    "mean smoothness", "mean compactness", "mean concavity",
    "mean concave points", "mean symmetry", "mean fractal dimension"
]

@app.route('/health', methods=['GET'])
def health():
    return jsonify({'status': 'ok', 'model_loaded': model is not None})

@app.route('/predict', methods=['POST'])
def predict():
    if model is None:
        return jsonify({'error': 'Model not loaded. Run train_model.py first.'}), 503

    try:
        data = request.get_json()
        if not data or 'features' not in data:
            return jsonify({'error': 'Missing features in request body'}), 400

        features = data['features']
        if len(features) != 10:
            return jsonify({'error': f'Expected 10 features, got {len(features)}'}), 400

        full_input   = features + REMAINING_MEANS
        input_array  = np.array([full_input])
        scaled       = scaler.transform(input_array)
        pred         = model.predict(scaled)[0]
        prob         = model.predict_proba(scaled)[0]

        label        = 'Benign' if pred == 1 else 'Malignant'
        confidence   = round(float(max(prob)) * 100, 1)
        benign_prob  = round(float(prob[1]) * 100, 1)
        malig_prob   = round(float(prob[0]) * 100, 1)

        return jsonify({
            'prediction':     label,
            'confidence':     confidence,
            'benign_prob':    benign_prob,
            'malignant_prob': malig_prob,
            'is_benign':      bool(pred == 1),
        })

    except Exception as e:
        return jsonify({'error': str(e)}), 500

if __name__ == '__main__':
    print("🚀 Starting Breast Cancer Prediction API on http://localhost:5000")
    app.run(debug=True, host='0.0.0.0', port=5000)
