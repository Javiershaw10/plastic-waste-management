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
      return Center(
        child: SingleChildScrollView(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(32),
            ),
            child: Column(
              children: [
                if (imageBytes == null)
                  const BottleMascot(size: 130)
                else
                  ImagePreview(
                    imageBytes: imageBytes,
                    height: 250,
                    fit: BoxFit.contain,
                  ),
                const SizedBox(height: 12),
                Text(
                  'Belum ada hasil',
                  style: displayStyle(size: 26, weight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Yuk scan foto plastik untuk melihat hasil contohnya.',
                  textAlign: TextAlign.center,
                  style: bodyStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 20),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: PrimaryButton(
                    label: 'Mulai Scan',
                    icon: Icons.center_focus_strong_rounded,
                    onPressed: onScanAgain,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final plasticType = result.plasticType;
    if (result.status == PredictionStatus.unknown || plasticType == null) {
      return _unknownResult(result);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = MediaQuery.sizeOf(context).width > 1024;
        final wide = desktop || constraints.maxWidth > 850;
        final summary = _summaryCard(
          desktop: desktop,
          prediction: result,
          plasticType: plasticType,
        );
        final details = _details(plasticType);
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!desktop) ...[
                const PageHeading(
                  title: 'Hasil Scan',
                  subtitle: 'Kenali hasil prediksi dan informasi plastiknya.',
                ),
                const SizedBox(height: 20),
              ],
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: summary),
                    const SizedBox(width: 20),
                    Expanded(flex: 6, child: details),
                  ],
                )
              else ...[
                summary,
                const SizedBox(height: 16),
                details,
              ],
              if (!desktop) ...[
                const SizedBox(height: 18),
                SizedBox(
                  width: wide ? 240 : double.infinity,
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
        );
      },
    );
  }

  Widget _unknownResult(PredictionResult result) {
    final isNonPlastic = result.status == PredictionStatus.nonPlastic;
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(32),
            ),
            child: Column(
              children: [
                const BottleMascot(size: 130),
                const SizedBox(height: 12),
                Text(
                  isNonPlastic
                      ? 'Bukan sampah plastik'
                      : 'Objek belum dikenali',
                  textAlign: TextAlign.center,
                  style: displayStyle(size: 26, weight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  result.message,
                  textAlign: TextAlign.center,
                  style: bodyStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.mint,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${isNonPlastic ? 'Keyakinan non-plastik' : 'Keyakinan tertinggi'} '
                    '${(result.confidence * 100).round()}%',
                    style: bodyStyle(
                      size: 12,
                      weight: FontWeight.w800,
                      color: AppColors.leafDark,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: PrimaryButton(
                    label: 'Coba Scan Lagi',
                    icon: Icons.refresh_rounded,
                    onPressed: onScanAgain,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _summaryCard({
    required bool desktop,
    required PredictionResult prediction,
    required PlasticType plasticType,
  }) {
    return Container(
      padding: EdgeInsets.all(desktop ? 28 : 18),
      decoration: BoxDecoration(
        color: AppColors.leaf,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (desktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 240,
                  child: ImagePreview(
                    imageBytes: imageBytes,
                    height: 240,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 14),
                const BottleMascot(size: 120),
              ],
            )
          else
            ImagePreview(imageBytes: imageBytes, height: 240),
          const SizedBox(height: 16),
          Text(
            'Ini kemungkinan besar...',
            style: bodyStyle(size: 15, color: AppColors.cream),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: plasticType.background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${plasticType.code}  ${plasticType.symbol}',
              style: displayStyle(
                size: desktop ? 56 : 28,
                weight: FontWeight.w800,
                color: plasticType.accent,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            plasticType.fullName,
            style: displayStyle(
              size: 20,
              weight: FontWeight.w700,
              color: AppColors.cream,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _badge(
                'Keyakinan model ${(prediction.confidence * 100).round()}%',
              ),
              _badge('Selisih ${(prediction.margin * 100).round()}%'),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Ini prediksi, bukan jaminan pasti benar.',
            style: bodyStyle(size: 13, color: AppColors.cream),
          ),
          if (desktop) ...[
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
    );
  }

  Widget _details(PlasticType plasticType) {
    return Column(
      children: [
        InfoCard(
          title: 'Apa itu ${plasticType.code}?',
          icon: Icons.info_outline_rounded,
          child: Text(plasticType.description, style: bodyStyle()),
        ),
        const SizedBox(height: 14),
        InfoCard(
          title: 'Karakteristik',
          icon: Icons.checklist_rounded,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: plasticType.characteristics
                .map((trait) => _traitChip(trait))
                .toList(),
          ),
        ),
        const SizedBox(height: 14),
        InfoCard(
          title: 'Daur Ulang ♻️',
          icon: Icons.recycling_rounded,
          child: Text(
            '${plasticType.recycling}\n\nAturan bisa berbeda di tiap daerah.',
            style: bodyStyle(),
          ),
        ),
      ],
    );
  }

  Widget _badge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.cream.withAlpha(35),
        border: Border.all(color: AppColors.cream.withAlpha(110)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: bodyStyle(
          size: 12,
          weight: FontWeight.w800,
          color: AppColors.cream,
        ),
      ),
    );
  }

  Widget _traitChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: bodyStyle(size: 13, weight: FontWeight.w700)),
    );
  }
}
