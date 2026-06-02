import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_theme.dart';
import '../providers/prediction_provider.dart';
import 'result_screen.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});
  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  int _expandedIndex = 0;
  final PageController _pageCtrl = PageController();
  int _currentPage = 0;

  // Split 10 features into 2 pages of 5 each
  static const int _perPage = 5;
  int get _totalPages => (kFeatures.length / _perPage).ceil();

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _predict();
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageCtrl.previousPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _predict() async {
    final provider = context.read<PredictionProvider>();
    await provider.predict();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ResultScreen()),
      );
    }
  }

  @override
  void dispose() { _pageCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PredictionProvider>();
    final isLoading = provider.state == PredictionState.loading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Enter Tumor Data'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () {
              provider.resetFeatures();
              setState(() { _currentPage = 0; _expandedIndex = 0; });
              _pageCtrl.jumpToPage(0);
            },
            child: const Text('Reset', style: TextStyle(color: AppColors.textMuted)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar + step indicator
          _ProgressHeader(currentPage: _currentPage, totalPages: _totalPages),

          // Feature pages
          Expanded(
            child: PageView.builder(
              controller: _pageCtrl,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (p) => setState(() {
                _currentPage = p;
                _expandedIndex = 0;
              }),
              itemCount: _totalPages,
              itemBuilder: (ctx, pageIdx) {
                final start = pageIdx * _perPage;
                final end   = (start + _perPage).clamp(0, kFeatures.length);
                final pageFeatures = kFeatures.sublist(start, end);

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  itemCount: pageFeatures.length,
                  itemBuilder: (ctx, i) {
                    final globalIdx = start + i;
                    final feature   = pageFeatures[i];
                    final isExpanded = _expandedIndex == i;

                    return _FeatureCard(
                      feature: feature,
                      value: provider.featureValues[globalIdx],
                      isExpanded: isExpanded,
                      onTap: () => setState(() =>
                          _expandedIndex = isExpanded ? -1 : i),
                      onChanged: (v) => provider.updateFeature(globalIdx, v),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        currentPage: _currentPage,
        totalPages: _totalPages,
        isLoading: isLoading,
        onBack: _prevPage,
        onNext: _nextPage,
      ),
    );
  }
}

// ─── Progress header ────────────────────────────────────────────────────────
class _ProgressHeader extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  const _ProgressHeader({required this.currentPage, required this.totalPages});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.card,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Step ${currentPage + 1} of $totalPages',
                style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMuted),
              ),
              const Spacer(),
              Text(
                currentPage == 0 ? 'Basic measurements' : 'Shape & complexity',
                style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (currentPage + 1) / totalPages,
              backgroundColor: AppColors.border,
              valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Feature card ────────────────────────────────────────────────────────────
class _FeatureCard extends StatelessWidget {
  final FeatureInfo feature;
  final double value;
  final bool isExpanded;
  final VoidCallback onTap;
  final ValueChanged<double> onChanged;

  const _FeatureCard({
    required this.feature, required this.value, required this.isExpanded,
    required this.onTap, required this.onChanged,
  });

  String get _displayValue {
    if (feature.decimals == 0) return value.toInt().toString();
    return value.toStringAsFixed(feature.decimals);
  }

  double get _normalizedValue =>
      (value - feature.min) / (feature.max - feature.min);

  Color get _riskColor {
    // High feature values often mean higher risk
    if (_normalizedValue < 0.33) return AppColors.success;
    if (_normalizedValue < 0.66) return AppColors.warning;
    return AppColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isExpanded ? AppColors.primary : AppColors.border,
          width: isExpanded ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          // Header row — always visible
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 42, height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.successLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(feature.icon, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(feature.plainLabel,
                          style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary)),
                        const SizedBox(height: 2),
                        Text(feature.label,
                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  // Current value badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _riskColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _riskColor.withOpacity(0.3)),
                    ),
                    child: Text(_displayValue,
                      style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700, color: _riskColor)),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.textMuted, size: 20,
                  ),
                ],
              ),
            ),
          ),

          // Expanded content
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 200),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.bg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline_rounded,
                          size: 15, color: AppColors.textMuted),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(feature.description,
                            style: const TextStyle(
                              fontSize: 12, color: AppColors.textMuted, height: 1.5)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Slider
                  Slider(
                    value: value,
                    min: feature.min,
                    max: feature.max,
                    divisions: ((feature.max - feature.min) / feature.step).round().clamp(1, 500),
                    onChanged: onChanged,
                  ),

                  // Low / High labels
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _RangeLabel(feature.lowLabel, AppColors.success),
                        _RangeLabel(feature.highLabel, AppColors.danger),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Range min/max
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Min: ${feature.min.toStringAsFixed(feature.decimals > 2 ? 2 : feature.decimals)}',
                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      Text('Max: ${feature.max.toStringAsFixed(feature.decimals > 2 ? 2 : feature.decimals)}',
                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RangeLabel extends StatelessWidget {
  final String text;
  final Color color;
  const _RangeLabel(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
    );
  }
}

// ─── Bottom navigation bar ───────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final bool isLoading;
  final VoidCallback onBack;
  final VoidCallback onNext;

  const _BottomNav({
    required this.currentPage, required this.totalPages,
    required this.isLoading, required this.onBack, required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final isLast = currentPage == totalPages - 1;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (currentPage > 0)
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded, size: 18),
                label: const Text('Back'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textMuted,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          if (currentPage > 0) const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: isLoading ? null : onNext,
              icon: isLoading
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Icon(isLast ? Icons.psychology_rounded : Icons.arrow_forward_rounded, size: 18),
              label: Text(isLoading
                  ? 'Analyzing...'
                  : isLast
                      ? 'Get Prediction'
                      : 'Next'),
            ),
          ),
        ],
      ),
    );
  }
}
