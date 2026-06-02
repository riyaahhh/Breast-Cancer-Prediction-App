import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary    = Color(0xFF1D9E75);
  static const primaryDark= Color(0xFF0F6E56);
  static const danger     = Color(0xFFE24B4A);
  static const dangerLight= Color(0xFFFCEBEB);
  static const success    = Color(0xFF1D9E75);
  static const successLight=Color(0xFFE1F5EE);
  static const warning    = Color(0xFFBA7517);
  static const warningLight=Color(0xFFFAEEDA);
  static const bg         = Color(0xFFF8FAF9);
  static const card       = Color(0xFFFFFFFF);
  static const textPrimary= Color(0xFF1A1A1A);
  static const textMuted  = Color(0xFF6B7280);
  static const border     = Color(0xFFE5E7EB);
  static const purple     = Color(0xFF7F77DD);
  static const purpleLight= Color(0xFFEEEDFE);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: AppColors.bg,
    textTheme: GoogleFonts.interTextTheme(),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.card,
      elevation: 0,
      scrolledUnderElevation: 1,
      centerTitle: true,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      margin: const EdgeInsets.only(bottom: 12),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: AppColors.primary,
      inactiveTrackColor: AppColors.border,
      thumbColor: AppColors.primary,
      overlayColor: AppColors.primary.withOpacity(0.12),
      trackHeight: 5,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
    ),
  );
}

// Feature definitions — plain English labels + ranges + tips for common people
class FeatureInfo {
  final String key;
  final String label;
  final String plainLabel;
  final String description;
  final String lowLabel;
  final String highLabel;
  final double min;
  final double max;
  final double defaultValue;
  final double step;
  final int decimals;
  final IconData icon;

  const FeatureInfo({
    required this.key,
    required this.label,
    required this.plainLabel,
    required this.description,
    required this.lowLabel,
    required this.highLabel,
    required this.min,
    required this.max,
    required this.defaultValue,
    required this.step,
    required this.decimals,
    required this.icon,
  });
}

const List<FeatureInfo> kFeatures = [
  FeatureInfo(
    key: 'mean_radius',
    label: 'Mean Radius',
    plainLabel: 'Tumor Size (Radius)',
    description: 'Average distance from the center to the edge of the tumor cells. Larger values may indicate malignancy.',
    lowLabel: 'Small',
    highLabel: 'Large',
    min: 6, max: 28, defaultValue: 14, step: 0.1, decimals: 1,
    icon: Icons.radio_button_unchecked,
  ),
  FeatureInfo(
    key: 'mean_texture',
    label: 'Mean Texture',
    plainLabel: 'Cell Surface Texture',
    description: 'How rough or uneven the cell surfaces appear under a microscope. Higher values mean more irregular texture.',
    lowLabel: 'Smooth',
    highLabel: 'Rough',
    min: 9, max: 40, defaultValue: 19, step: 0.1, decimals: 1,
    icon: Icons.grain,
  ),
  FeatureInfo(
    key: 'mean_perimeter',
    label: 'Mean Perimeter',
    plainLabel: 'Tumor Boundary Length',
    description: 'The average length around the outside of tumor cells. Larger perimeter usually means bigger or more irregular cells.',
    lowLabel: 'Short',
    highLabel: 'Long',
    min: 40, max: 190, defaultValue: 90, step: 0.5, decimals: 1,
    icon: Icons.crop_square,
  ),
  FeatureInfo(
    key: 'mean_area',
    label: 'Mean Area',
    plainLabel: 'Tumor Cell Area',
    description: 'Average surface area of the tumor cells. Larger area often correlates with malignancy.',
    lowLabel: 'Small area',
    highLabel: 'Large area',
    min: 140, max: 2500, defaultValue: 650, step: 5, decimals: 0,
    icon: Icons.square_outlined,
  ),
  FeatureInfo(
    key: 'mean_smoothness',
    label: 'Mean Smoothness',
    plainLabel: 'Cell Edge Smoothness',
    description: 'How smooth the edges of the tumor cells are. Lower smoothness (more jagged edges) can indicate cancer.',
    lowLabel: 'Very smooth',
    highLabel: 'Very jagged',
    min: 0.05, max: 0.17, defaultValue: 0.096, step: 0.001, decimals: 3,
    icon: Icons.waves,
  ),
  FeatureInfo(
    key: 'mean_compactness',
    label: 'Mean Compactness',
    plainLabel: 'Cell Compactness',
    description: 'How tightly packed and compact the tumor cells are. Higher values often seen in malignant tumors.',
    lowLabel: 'Loose',
    highLabel: 'Compact',
    min: 0.02, max: 0.35, defaultValue: 0.10, step: 0.001, decimals: 3,
    icon: Icons.compress,
  ),
  FeatureInfo(
    key: 'mean_concavity',
    label: 'Mean Concavity',
    plainLabel: 'Cell Indentations',
    description: 'How many inward dips or indentations appear on the cell boundaries. More concavities = higher cancer risk.',
    lowLabel: 'Few dips',
    highLabel: 'Many dips',
    min: 0, max: 0.43, defaultValue: 0.09, step: 0.001, decimals: 3,
    icon: Icons.waterfall_chart,
  ),
  FeatureInfo(
    key: 'mean_concave_points',
    label: 'Mean Concave Points',
    plainLabel: 'Number of Concave Points',
    description: 'Number of specific points where the cell boundary curves inward. A key indicator of malignancy.',
    lowLabel: 'Very few',
    highLabel: 'Many',
    min: 0, max: 0.21, defaultValue: 0.05, step: 0.001, decimals: 3,
    icon: Icons.scatter_plot,
  ),
  FeatureInfo(
    key: 'mean_symmetry',
    label: 'Mean Symmetry',
    plainLabel: 'Cell Shape Symmetry',
    description: 'How symmetrical the tumor cells are. Malignant cells tend to be more asymmetrical.',
    lowLabel: 'Asymmetric',
    highLabel: 'Very symmetric',
    min: 0.10, max: 0.31, defaultValue: 0.18, step: 0.001, decimals: 3,
    icon: Icons.balance,
  ),
  FeatureInfo(
    key: 'mean_fractal_dim',
    label: 'Mean Fractal Dimension',
    plainLabel: 'Cell Border Complexity',
    description: 'How complex and irregular the cell borders are at different scales. Higher values indicate more complex, irregular borders.',
    lowLabel: 'Simple',
    highLabel: 'Complex',
    min: 0.05, max: 0.10, defaultValue: 0.062, step: 0.0001, decimals: 4,
    icon: Icons.account_tree,
  ),
];
