"""
Run this script once to train and save the model.
  python train_model.py
"""
import pickle
from sklearn.datasets import load_breast_cancer
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, classification_report

print("Loading dataset...")
data = load_breast_cancer()
X, y = data.data, data.target

X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)

scaler = StandardScaler()
X_train_sc = scaler.fit_transform(X_train)
X_test_sc  = scaler.transform(X_test)

print("Training Random Forest model...")
model = RandomForestClassifier(n_estimators=100, random_state=42)
model.fit(X_train_sc, y_train)

y_pred = model.predict(X_test_sc)
acc = accuracy_score(y_test, y_pred)
print(f"\n✅ Accuracy: {acc:.4f} ({acc*100:.1f}%)")
print("\nClassification Report:")
print(classification_report(y_test, y_pred, target_names=['Malignant', 'Benign']))

with open('breast_cancer_model.pkl', 'wb') as f:
    pickle.dump(model, f)
with open('breast_cancer_scaler.pkl', 'wb') as f:
    pickle.dump(scaler, f)

print("✅ Model saved as breast_cancer_model.pkl")
print("✅ Scaler saved as breast_cancer_scaler.pkl")
print("\nNow run: python app.py")
