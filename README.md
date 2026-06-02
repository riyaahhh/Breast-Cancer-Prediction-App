# 🩺 Breast Cancer Prediction App

A Flutter app + Flask API that predicts whether a breast tumor is Benign or Malignant using a trained Random Forest ML model.

---

## 📁 Project Structure

```
breast_cancer_app/
├── backend/
│   ├── app.py               ← Flask API
│   ├── train_model.py       ← Train & save the ML model
│   └── requirements.txt     ← Python dependencies
└── flutter_app/
    ├── lib/
    │   ├── main.dart
    │   ├── app_theme.dart       ← Colors, theme, feature definitions
    │   ├── screens/
    │   │   ├── home_screen.dart
    │   │   ├── input_screen.dart
    │   │   └── result_screen.dart
    │   ├── providers/
    │   │   └── prediction_provider.dart
    │   └── services/
    │       └── api_service.dart
    └── pubspec.yaml
```

---

## 🚀 Setup Guide

### Step 1 — Backend Setup

```bash
cd backend

# Create virtual environment
python -m venv venv

# Activate it
# Windows:
venv\Scripts\activate
# Mac/Linux:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Train and save the model (run once)
python train_model.py

# Start the Flask API
python app.py
```

You should see:
```
✅ Model and scaler loaded successfully
🚀 Starting Breast Cancer Prediction API on http://localhost:5000
```

---

### Step 2 — Flutter Setup

```bash
cd flutter_app

# Get dependencies
flutter pub get

# Run on Android emulator (API URL is already set to 10.0.2.2:5000)
flutter run

# Run on Web/Desktop
flutter run -d chrome
# (Change baseUrl in lib/services/api_service.dart to http://localhost:5000)
```

---

### Step 3 — Running on a Physical Android Device

1. Find your computer's local IP address:
   - Windows: `ipconfig` → look for IPv4
   - Mac: `ifconfig` → look for inet
   - Example: `192.168.1.5`

2. Open `lib/services/api_service.dart`
3. Change:
   ```dart
   static const String baseUrl = 'http://10.0.2.2:5000';
   ```
   To:
   ```dart
   static const String baseUrl = 'http://192.168.1.5:5000';  // your IP
   ```

4. Run:
   ```bash
   flutter run
   ```

---

### Step 4 — Using ngrok (for Colab or remote backend)

If your Flask API is running on Colab:
```python
!pip install pyngrok -q
from pyngrok import ngrok
public_url = ngrok.connect(5000)
print(public_url)
```

Then update `api_service.dart`:
```dart
static const String baseUrl = 'https://abc123.ngrok.io';  // your ngrok URL
```

---

## 🎯 How the App Works

1. **Home screen** — Introduction and server status check
2. **Input screen** — Two pages of 5 sliders each. Tap any slider card to expand it and see:
   - Plain English description of what the feature means
   - Color-coded value indicator (green = low, yellow = medium, red = high)
   - Friendly range labels (e.g. "Small" to "Large")
3. **Result screen** — Shows:
   - Benign or Malignant prediction with confidence %
   - Animated probability bars
   - Plain English explanation of what the result means
   - Summary of all input values

---

## 🔧 Troubleshooting

| Problem | Fix |
|---|---|
| "Model files not found" | Run `python train_model.py` first |
| App shows "Server Offline" | Make sure `python app.py` is running |
| Connection refused on device | Use your computer's local IP, not 10.0.2.2 |
| ngrok URL expired | Run ngrok again and update `api_service.dart` |
| Flutter pub get fails | Run `flutter doctor` and fix any issues |

---

## ⚠️ Disclaimer

This app is for **educational purposes only**. It is not a substitute for professional medical advice, diagnosis, or treatment. Always consult a qualified healthcare professional.
