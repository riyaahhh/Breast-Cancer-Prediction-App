import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'providers/prediction_provider.dart';
import 'screens/home_screen.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  await dotenv.load(fileName: '.env');   // add this line
  runApp(
    ChangeNotifierProvider(
      create: (_) => PredictionProvider(),
      child: const BreastCancerApp(),
    ),
  );
}

class BreastCancerApp extends StatelessWidget {
  const BreastCancerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cancer Prediction',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const HomeScreen(),
    );
  }
}
