import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/prediction_provider.dart';
import 'input_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PredictionProvider>().checkServer();
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final server = context.watch<PredictionProvider>().serverOnline;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: _slide,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.health_and_safety_rounded,
                              size: 36, color: Colors.white),
                        ),
                        const SizedBox(height: 20),
                        const Text('Breast Cancer\nPrediction Tool',
                          style: TextStyle(
                            fontSize: 28, fontWeight: FontWeight.w700,
                            color: Colors.white, height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Uses AI to analyze tumor characteristics\nand predict if a tumor is benign or malignant.',
                          style: TextStyle(
                            fontSize: 14, color: Colors.white.withOpacity(0.85), height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Server status chip
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: server ? AppColors.successLight : AppColors.dangerLight,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: server ? AppColors.success : AppColors.danger,
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              server ? Icons.circle : Icons.circle_outlined,
                              size: 8,
                              color: server ? AppColors.success : AppColors.danger,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              server ? 'AI Model Online' : 'AI Model Offline',
                              style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600,
                                color: server ? AppColors.success : AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      TextButton.icon(
                        onPressed: () => context.read<PredictionProvider>().checkServer(),
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Refresh'),
                        style: TextButton.styleFrom(foregroundColor: AppColors.textMuted),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Info cards
                  const Text('How it works',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                  const SizedBox(height: 14),

                  _StepCard(
                    step: '1',
                    icon: Icons.tune,
                    color: AppColors.purple,
                    bg: AppColors.purpleLight,
                    title: 'Enter tumor measurements',
                    subtitle: 'Use simple sliders to input values from a medical report',
                  ),
                  _StepCard(
                    step: '2',
                    icon: Icons.psychology_rounded,
                    color: AppColors.primary,
                    bg: AppColors.successLight,
                    title: 'AI analyzes the data',
                    subtitle: 'Our trained model processes the tumor characteristics',
                  ),
                  _StepCard(
                    step: '3',
                    icon: Icons.fact_check_rounded,
                    color: AppColors.warning,
                    bg: AppColors.warningLight,
                    title: 'Get instant prediction',
                    subtitle: 'See whether the tumor is likely benign or malignant',
                  ),

                  const SizedBox(height: 8),

                  // Disclaimer
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.warningLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, color: AppColors.warning, size: 18),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'This tool is for educational purposes only. Always consult a qualified doctor for medical diagnosis.',
                            style: TextStyle(fontSize: 13, color: AppColors.warning, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Start button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: server
                          ? () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) => const InputScreen()))
                          : null,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(server ? 'Start Prediction' : 'Server Offline'),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String step;
  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final String subtitle;

  const _StepCard({
    required this.step, required this.icon, required this.color,
    required this.bg, required this.title, required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(
                    fontSize: 12, color: AppColors.textMuted, height: 1.4)),
              ],
            ),
          ),
          Container(
            width: 26, height: 26,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Center(child: Text(step, style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: color))),
          ),
        ],
      ),
    );
  }
}
