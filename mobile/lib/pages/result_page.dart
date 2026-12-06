import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/plastic_types.dart';
import '../data/prediction_result.dart';
import '../theme/app_theme.dart';
import '../widgets/app_components.dart';

class ResultPage extends StatelessWidget {
  const ResultPage({
    required this.prediction,
    required this.imageBytes,
    required this.onScanAgain,
    super.key,
  });

  final PredictionResult? prediction;
  final Uint8List? imageBytes;
  final VoidCallback onScanAgain;

  @override
  Widget build(BuildContext context) {
    final result = prediction;
    if (result == null) {
      return _emptyState();
    }

    final plasticType = result.plasticType;
    if (result.status == PredictionStatus.unknown || plasticType == null) {
      return _unknownResult(result);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide = width >= 820;
        final compact = width < 420;
        final summary = _summaryCard(
          wide: wide,
          compact: compact,
          prediction: result,
          plasticType: plasticType,
        );
        final details = _details(plasticType);

        return TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, (1 - value) * 18),
                child: child,
              ),
            );
          },
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeading(
                  title: 'Hasil Scan',
                  subtitle: 'Kenali hasil prediksi dan informasi plastiknya.',
                ),
                SizedBox(height: wide ? 20 : 16),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: summary),
                      const SizedBox(width: 24),
                      Expanded(flex: 6, child: details),
                    ],
                  )
                else ...[
                  summary,
                  const SizedBox(height: 16),
                  details,
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      label: 'Scan Lagi',
                      icon: Icons.refresh_rounded,
                      onPressed: onScanAgain,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _emptyState() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeading(
            title: 'Hasil Scan',
            subtitle: 'Jenis plastik yang terdeteksi dari fotomu.',
          ),
          const SizedBox(height: 18),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: AppCard(
                padding: const EdgeInsets.all(26),
                radius: AppRadius.xl,
                child: Column(
                  children: [
                    if (imageBytes == null)
                      const BottleMascot(
                        size: 126,
                        pose: PlikoPose.thinking,
                        onGreen: false,
                      )
                    else
                      ImagePreview(
                        imageBytes: imageBytes,
                        height: 220,
                        fit: BoxFit.contain,
                      ),
                    const SizedBox(height: 12),
                    Text(
                      'Belum ada hasil',
                      textAlign: TextAlign.center,
                      style: displayStyle(size: 26, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Yuk scan foto plastik untuk melihat hasilnya.',
                      textAlign: TextAlign.center,
                      style: bodyStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: SizedBox(
                        width: double.infinity,
                        child: PrimaryButton(
                          label: 'Mulai Scan',
                          icon: Icons.center_focus_strong_rounded,
                          onPressed: onScanAgain,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _unknownResult(PredictionResult result) {
    final isNonPlastic = result.status == PredictionStatus.nonPlastic;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeading(
            title: 'Hasil Scan',
            subtitle: 'Kenali hasil prediksi dan informasi plastiknya.',
          ),
          const SizedBox(height: 18),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: AppCard(
                padding: const EdgeInsets.all(26),
                radius: AppRadius.xl,
                child: Column(
                  children: [
                    const BottleMascot(
                      size: 126,
                      pose: PlikoPose.sad,
                      onGreen: false,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isNonPlastic
                          ? 'Bukan sampah plastik'
                          : 'Objek belum dikenali',
                      textAlign: TextAlign.center,
                      style: displayStyle(size: 26, weight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      result.message,
                      textAlign: TextAlign.center,
                      style: bodyStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.mint,
                        border: Border.all(color: AppColors.border, width: 1.5),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '${isNonPlastic ? 'Keyakinan non-plastik' : 'Keyakinan tertinggi'} '
                        '${(result.confidence * 100).round()}%',
                        style: bodyStyle(
                          size: 13,
                          weight: FontWeight.w800,
                          color: AppColors.leafDark,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: SizedBox(
                        width: double.infinity,
                        child: PrimaryButton(
                          label: 'Coba Scan Lagi',
                          icon: Icons.refresh_rounded,
                          onPressed: onScanAgain,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required bool wide,
    required bool compact,
    required PredictionResult prediction,
    required PlasticType plasticType,
  }) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.leaf,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.card,
      ),
      child: Stack(
        children: [
          Positioned(
            right: -32,
            bottom: -36,
            child: IgnorePointer(
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  color: AppColors.leafDark.withAlpha(75),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const Positioned(
            right: 22,
            top: 18,
            child: IgnorePointer(
              child: Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.lime,
                size: 22,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(wide ? 26 : (compact ? 16 : 20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: ImagePreview(
                          imageBytes: imageBytes,
                          height: 240,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const BottleMascot(
                        size: 96,
                        pose: PlikoPose.cheer,
                        onGreen: true,
                      ),
                    ],
                  )
                else
                  ImagePreview(
                    imageBytes: imageBytes,
                    height: compact ? 200 : 230,
                    fit: BoxFit.contain,
                  ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        'Ini kemungkinan besar...',
                        style: bodyStyle(
                          size: 15,
                          weight: FontWeight.w700,
                          color: AppColors.cream.withAlpha(235),
                        ),
                      ),
                    ),
                    if (!wide)
                      const BottleMascot(
                        size: 52,
                        pose: PlikoPose.cheer,
                        onGreen: true,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: wide ? 20 : 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: plasticType.background,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.leafDark,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${plasticType.code}  ${plasticType.symbol}',
                      style: displayStyle(
                        size: wide ? 52 : 34,
                        weight: FontWeight.w800,
                        color: plasticType.accent,
                        height: 1.08,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  plasticType.fullName,
                  style: displayStyle(
                    size: wide ? 22 : 19,
                    weight: FontWeight.w700,
                    color: AppColors.cream,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _badge(
                      'Tingkat keyakinan ${(prediction.confidence * 100).round()}%',
                      highlighted: true,
                    ),
                    _badge('Selisih ${(prediction.margin * 100).round()}%'),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Ini prediksi, bukan jaminan pasti benar.',
                  style: bodyStyle(
                    size: 13,
                    color: AppColors.cream.withAlpha(230),
                  ),
                ),
                if (wide) ...[
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      label: 'Scan Lagi',
                      icon: Icons.refresh_rounded,
                      onPressed: onScanAgain,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _details(PlasticType plasticType) {
    return Column(
      children: [
        InfoCard(
          title: 'Apa itu ${plasticType.code}?',
          icon: Icons.info_outline_rounded,
          child: Text(
            plasticType.description,
            textAlign: TextAlign.justify,
            style: bodyStyle(),
          ),
        ),
        const SizedBox(height: 14),
        InfoCard(
          title: 'Karakteristik',
          icon: Icons.auto_awesome_rounded,
          iconBackground: AppColors.lime,
          iconColor: AppColors.leafDark,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: plasticType.characteristics
                .map(
                  (trait) =>
                      AppChip(label: trait, icon: Icons.auto_awesome_rounded),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 14),
        InfoCard(
          title: 'Daur Ulang ♻️',
          icon: Icons.recycling_rounded,
          borderColor: AppColors.lime,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                plasticType.recycling,
                textAlign: TextAlign.justify,
                style: bodyStyle(),
              ),
              const SizedBox(height: 10),
              Text(
                'Aturan bisa berbeda di tiap daerah.',
                style: bodyStyle(
                  size: 13,
                  weight: FontWeight.w800,
                  color: AppColors.leafDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _badge(String label, {bool highlighted = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.lime : AppColors.cream.withAlpha(35),
        border: highlighted
            ? null
            : Border.all(color: AppColors.cream.withAlpha(110)),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: bodyStyle(
          size: 13,
          weight: FontWeight.w800,
          color: highlighted ? AppColors.ink : AppColors.cream,
        ),
      ),
    );
  }
}
