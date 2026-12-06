import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_components.dart';

class ScanPage extends StatelessWidget {
  const ScanPage({
    required this.imageBytes,
    required this.isClassifying,
    required this.onOpenCamera,
    required this.onPickGallery,
    required this.onClassify,
    required this.onClearImage,
    super.key,
  });

  final Uint8List? imageBytes;
  final bool isClassifying;
  final VoidCallback onOpenCamera;
  final VoidCallback onPickGallery;
  final VoidCallback onClassify;
  final VoidCallback onClearImage;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide = width >= 740;
        final compact = width < 420;
        final previewHeight = wide
            ? (width * 0.44).clamp(340.0, 440.0)
            : (width * 0.72).clamp(220.0, 340.0);

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageHeading(
                title: 'Scan Plastik',
                subtitle: 'Foto atau pilih gambar sampah plastikmu.',
                trailing: wide
                    ? const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(width: 120, child: DottedPath()),
                          SizedBox(width: 10),
                          Icon(
                            Icons.auto_awesome_rounded,
                            color: AppColors.leaf,
                            size: 24,
                          ),
                        ],
                      )
                    : null,
              ),
              SizedBox(height: wide ? 22 : 16),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: _preview(height: previewHeight, compact: false),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          _controls(compact: false),
                          const SizedBox(height: 18),
                          _photoTips(compact: false),
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                _preview(height: previewHeight, compact: compact),
                const SizedBox(height: 16),
                _controls(compact: compact),
                const SizedBox(height: 16),
                _photoTips(compact: compact),
              ],
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _preview({required double height, required bool compact}) {
    return AppCard(
      padding: EdgeInsets.all(compact ? 12 : 16),
      radius: AppRadius.xl,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Container(
              color: AppColors.mint,
              width: double.infinity,
              constraints: BoxConstraints(minHeight: height),
              alignment: Alignment.center,
              child: imageBytes == null
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          BottleMascot(
                            size: compact ? 76 : 104,
                            pose: PlikoPose.magnify,
                            onGreen: false,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Belum ada gambar',
                            textAlign: TextAlign.center,
                            style: displayStyle(
                              size: compact ? 18 : 20,
                              weight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.cream,
                              border: Border.all(
                                color: AppColors.border,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: Text(
                              'Pilih kamera atau galeri untuk mulai',
                              textAlign: TextAlign.center,
                              style: bodyStyle(
                                size: 12,
                                weight: FontWeight.w700,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ImagePreview(
                      imageBytes: imageBytes,
                      height: height,
                      fit: BoxFit.contain,
                    ),
            ),
          ),
          const Positioned.fill(
            child: IgnorePointer(
              child: DashedPreviewBorder(child: SizedBox.expand()),
            ),
          ),
          if (imageBytes != null && !isClassifying)
            Positioned(
              right: 10,
              top: 10,
              child: IconButton.filledTonal(
                tooltip: 'Ganti gambar',
                onPressed: onClearImage,
                icon: const Icon(Icons.close_rounded),
              ),
            ),
        ],
      ),
    );
  }

  Widget _controls({required bool compact}) {
    return AppCard(
      padding: EdgeInsets.all(compact ? 16 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sudah pas?',
            style: displayStyle(
              size: compact ? 22 : 24,
              weight: FontWeight.w800,
            ),
          ),
          Text(
            'Pastikan objek terlihat jelas.',
            style: bodyStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Kamera',
                  icon: Icons.photo_camera_outlined,
                  onPressed: isClassifying ? () {} : onOpenCamera,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SecondaryButton(
                  label: 'Galeri',
                  icon: Icons.photo_library_outlined,
                  onPressed: isClassifying ? () {} : onPickGallery,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              label: isClassifying
                  ? 'Lagi mengenali plastikmu...'
                  : 'Klasifikasikan',
              icon: isClassifying ? null : Icons.center_focus_strong_rounded,
              isLoading: isClassifying,
              enabled: imageBytes != null && !isClassifying,
              onPressed: onClassify,
            ),
          ),
          if (imageBytes != null && !isClassifying) ...[
            const SizedBox(height: 6),
            Center(
              child: TextButton(
                onPressed: onClearImage,
                child: Text(
                  'Ganti gambar',
                  style: bodyStyle(
                    weight: FontWeight.w800,
                    color: AppColors.leaf,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _photoTips({required bool compact}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        BottleMascot(
          size: compact ? 64 : 78,
          pose: PlikoPose.point,
          onGreen: false,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SpeechBubble(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tips foto',
                  style: displayStyle(
                    size: compact ? 16 : 18,
                    weight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                _tip(Icons.wb_sunny_outlined, 'Cahaya terang'),
                _tip(Icons.filter_center_focus_rounded, 'Satu objek'),
                _tip(Icons.photo_camera_outlined, 'Tidak buram'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _tip(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppColors.leaf),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label, style: bodyStyle(size: 13, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
