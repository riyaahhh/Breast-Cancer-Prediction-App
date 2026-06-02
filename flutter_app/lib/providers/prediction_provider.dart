import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../app_theme.dart';

enum PredictionState { idle, loading, success, error }

class PredictionProvider extends ChangeNotifier {
  PredictionState state = PredictionState.idle;
  PredictionResult? result;
  String? errorMessage;
  bool serverOnline = false;

  // Feature values — indexed same as kFeatures
  late List<double> featureValues;

  PredictionProvider() {
    featureValues = kFeatures.map((f) => f.defaultValue).toList();
  }

  void updateFeature(int index, double value) {
    featureValues[index] = value;
    notifyListeners();
  }

  void resetFeatures() {
    featureValues = kFeatures.map((f) => f.defaultValue).toList();
    state = PredictionState.idle;
    result = null;
    errorMessage = null;
    notifyListeners();
  }

  Future<void> checkServer() async {
    serverOnline = await ApiService.checkHealth();
    notifyListeners();
  }

  Future<void> predict() async {
    state = PredictionState.loading;
    errorMessage = null;
    notifyListeners();

    try {
      result = await ApiService.predict(featureValues);
      state  = PredictionState.success;
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      state = PredictionState.error;
    }
    notifyListeners();
  }
}
