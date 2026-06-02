import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class PredictionResult {
  final String prediction;
  final double confidence;
  final double benignProb;
  final double malignantProb;
  final bool isBenign;

  PredictionResult({
    required this.prediction,
    required this.confidence,
    required this.benignProb,
    required this.malignantProb,
    required this.isBenign,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      prediction:    json['prediction'],
      confidence:    (json['confidence'] as num).toDouble(),
      benignProb:    (json['benign_prob'] as num).toDouble(),
      malignantProb: (json['malignant_prob'] as num).toDouble(),
      isBenign:      json['is_benign'] as bool,
    );
  }
}

class ApiService {
  // Change this to your ngrok URL when running on physical device
  // For emulator/local use: http://10.0.2.2:5000
  // For web/desktop: http://localhost:5000
 static String  get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000';

  static Future<bool> checkHealth() async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/health'))
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<PredictionResult> predict(List<double> features) async {
    final res = await http.post(
      Uri.parse('$baseUrl/predict'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'features': features}),
    ).timeout(const Duration(seconds: 10));

    final body = jsonDecode(res.body) as Map<String, dynamic>;

    if (res.statusCode == 200) {
      return PredictionResult.fromJson(body);
    } else {
      throw Exception(body['error'] ?? 'Prediction failed');
    }
  }
}
