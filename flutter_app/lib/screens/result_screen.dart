import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/prediction_provider.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'input_screen.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainCtrl;
  late AnimationController _barCtrl;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  late Animation<double> _barAnim;

  @override
  void initState() {
    super.initState();
    _mainCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _barCtrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnim  = CurvedAnimation(parent: _mainCtrl, curve: Curves.easeOut);
    _scaleAnim = Tween<double>(begin: 0.7, end: 1.0)
        .animate(CurvedAnimation(parent: _mainCtrl, curve: Curves.elasticOut));
    _barAnim   = CurvedAnimation(parent: _barCtrl, curve: Curves.easeOut);
    _mainCtrl.forward();
    Future.delayed(const Duration(milliseconds: 400), () => _barCtrl.forward());
  }

  @override
  void dispose() { _mainCtrl.dispose(); _barCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PredictionProvider>();
    final result   = provider.result;

    if (result == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isBenign      = result.isBenign;
    final primaryColor  = isBenign ? AppColors.success : AppColors.danger;
    final primaryLight  = isBenign ? AppColors.successLight : AppColors.dangerLight;
    final icon          = isBenign ? Icons.check_circle_rounded : Icons.warning_rounded;
    final headline      = isBenign ? 'Likely Benign' : 'Likely Malignant';
    final subhead       = isBenign
        ? 'The tumor shows characteristics of a non-cancerous growth.'
        : 'The tumor shows characteristics that may indicate cancer.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Result'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            children: [
              // Main result card
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: primaryLight,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: primaryColor.withOpacity(0.3), width: 1.5),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 44, color: primaryColor),
                      ),
                      const SizedBox(height: 16),
                      Text(headline,
                        style: TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w800, color: primaryColor)),
                      const SizedBox(height: 8),
                      Text(subhead,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14, color: primaryColor.withOpacity(0.8), height: 1.5)),
                      const SizedBox(height: 16),
                      // Confidence badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Confidence: ${result.confidence}%',
                          style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Probability bars card
              _SectionCard(
                title: 'Probability Breakdown',
                icon: Icons.bar_chart_rounded,
                child: Column(
                  children: [
                    _AnimatedProbBar(
                      label: 'Benign (Non-cancerous)',
                      value: result.benignProb,
                      color: AppColors.success,
                      animation: _barAnim,
                    ),
                    const SizedBox(height: 14),
                    _AnimatedProbBar(
                      label: 'Malignant (Cancerous)',
                      value: result.malignantProb,
                      color: AppColors.danger,
                      animation: _barAnim,
                    ),
                  ],
                ),
              ),

              // What this means card
              _SectionCard(
                title: 'What does this mean?',
                icon: Icons.help_outline_rounded,
                child: isBenign
                    ? _WhatItMeans(
                        color: AppColors.success,
                        bg: AppColors.successLight,
                        points: [
                          'Benign tumors are NOT cancerous',
                          'They usually grow slowly and do not spread',
                          'They are generally not life-threatening',
                          'Regular monitoring is still recommended',
                        ],
                      )
                    : _WhatItMeans(
                        color: AppColors.danger,
                        bg: AppColors.dangerLight,
                        points: [
                          'Malignant tumors may be cancerous',
                          'They can grow and spread to other tissues',
                          'Immediate medical consultation is strongly advised',
                          'Early detection greatly improves treatment outcomes',
                        ],
                      ),
              ),

              // Input summary card
              _SectionCard(
                title: 'Your Input Summary',
                icon: Icons.list_alt_rounded,
                child: _InputSummary(values: provider.featureValues),
              ),

              // Important notice
              if (!isBenign)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.dangerLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.danger.withOpacity(0.3)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.emergency_rounded, color: AppColors.danger, size: 20),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Please do not panic. This is an AI prediction tool. Consult a qualified oncologist or doctor immediately for professional diagnosis.',
                          style: TextStyle(fontSize: 13, color: AppColors.danger, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 20),

              // Action buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    provider.resetFeatures();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const InputScreen()),
                      (r) => r.isFirst,
                    );
                  },
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Predict Again'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    provider.resetFeatures();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (r) => false,
                    );
                  },
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Go Home'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textMuted,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Helper widgets ──────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  const _SectionCard({required this.title, required this.icon, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(title,
                style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _AnimatedProbBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final Animation<double> animation;

  const _AnimatedProbBar({
    required this.label, required this.value,
    required this.color, required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                color: AppColors.textPrimary)),
            Text('${value.toStringAsFixed(1)}%',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        AnimatedBuilder(
          animation: animation,
          builder: (_, __) => ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: animation.value * (value / 100),
              backgroundColor: AppColors.border,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 10,
            ),
          ),
        ),
      ],
    );
  }
}

class _WhatItMeans extends StatelessWidget {
  final Color color;
  final Color bg;
  final List<String> points;
  const _WhatItMeans({required this.color, required this.bg, required this.points});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: points.map((p) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 6, height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(p, style: const TextStyle(
                fontSize: 13, color: AppColors.textPrimary, height: 1.5))),
          ],
        ),
      )).toList(),
    );
  }
}

class _InputSummary extends StatelessWidget {
  final List<double> values;
  const _InputSummary({required this.values});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(kFeatures.length, (i) {
        final f = kFeatures[i];
        final v = values[i];
        final displayVal = f.decimals == 0
            ? v.toInt().toString()
            : v.toStringAsFixed(f.decimals > 2 ? 2 : f.decimals);
        final norm = (v - f.min) / (f.max - f.min);
        final color = norm < 0.33
            ? AppColors.success
            : norm < 0.66 ? AppColors.warning : AppColors.danger;

        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              Expanded(
                child: Text(f.plainLabel,
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted))),
              Text(displayVal,
                style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
        );
      }),
    );
  }
}
