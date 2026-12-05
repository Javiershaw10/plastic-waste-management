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
        final desktop = MediaQuery.sizeOf(context).width > 1024;
        final wide =
            MediaQuery.sizeOf(context).width > 1024 ||
            constraints.maxWidth > 800;
        return SingleChildScrollView(
          child: desktop
              ? _desktopLayout()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PageHeading(
                      title: 'Scan Plastik',
                      subtitle:
                          'Ambil foto atau pilih gambar dari perangkatmu.',
                    ),
                    const SizedBox(height: 24),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: _preview(height: 420)),
                          const SizedBox(width: 28),
                          Expanded(
                            flex: 5,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: _controls(context),
                            ),
                          ),
                        ],
                      )
                    else ...[
                      _preview(height: constraints.maxWidth > 600 ? 360 : 270),
                      const SizedBox(height: 20),
                      _controls(context),
                    ],
                    const SizedBox(height: 24),
                  ],
                ),
        );
      },
    );
  }

  Widget _desktopLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 6, child: _desktopPreview()),
        const SizedBox(width: 24),
        Expanded(flex: 6, child: _desktopControls()),
      ],
    );
  }

  Widget _desktopPreview() {
    return Container(
      height: 560,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Container(
              color: const Color(0xFFDFF0E3),
              width: double.infinity,
              height: double.infinity,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: ImagePreview(imageBytes: imageBytes, height: 400),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DashedPreviewBorder(child: const SizedBox.expand()),
            ),
          ),
          if (imageBytes == null)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Pilih kamera atau galeri untuk mulai',
                  style: bodyStyle(size: 14, color: AppColors.muted),
                ),
              ),
            ),
          if (imageBytes != null)
            Positioned(
              right: 12,
              top: 12,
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

  Widget _desktopControls() {
    return Container(
      height: 560,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sudah pas?',
            style: displayStyle(size: 26, weight: FontWeight.w800),
          ),
          Text(
            'Pastikan objek terlihat jelas.',
            style: bodyStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Kamera',
                  icon: Icons.photo_camera_outlined,
                  onPressed: onOpenCamera,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SecondaryButton(
                  label: 'Galeri',
                  icon: Icons.photo_library_outlined,
                  onPressed: onPickGallery,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              label: isClassifying ? 'Lagi mengenali...' : 'Klasifikasikan',
              icon: isClassifying ? null : Icons.auto_awesome_rounded,
              isLoading: isClassifying,
              enabled: imageBytes != null && !isClassifying,
              onPressed: onClassify,
            ),
          ),
          if (imageBytes != null)
            Center(
              child: TextButton(
                onPressed: onClearImage,
                child: Text(
                  'Ganti gambar',
                  style: bodyStyle(
                    weight: FontWeight.w800,
                    color: AppColors.leafDark,
                  ),
                ),
              ),
            ),
          const Spacer(),
          Text(
            'Tips foto yang mudah dikenali',
            style: bodyStyle(size: 14, weight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _checklistCard(
                  icon: Icons.wb_sunny_outlined,
                  title: 'Cahaya terang',
                  description: 'Foto di tempat yang cukup cahaya',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _checklistCard(
                  icon: Icons.filter_1_rounded,
                  title: 'Satu objek',
                  description: 'Satu sampah per foto',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _checklistCard(
                  icon: Icons.photo_camera_outlined,
                  title: 'Tidak buram',
                  description: 'Tahan kamera sebentar',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _checklistCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: AppColors.lime,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 19, color: AppColors.ink),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: bodyStyle(size: 13, weight: FontWeight.w800),
                ),
                Text(
                  description,
                  style: bodyStyle(size: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _preview({required double height}) {
    return DashedPreviewBorder(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            SizedBox(
              width: double.infinity,
              child: ImagePreview(imageBytes: imageBytes, height: height),
            ),
            if (imageBytes == null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 18,
                child: Column(
                  children: [
                    Text(
                      'Belum ada gambar',
                      style: displayStyle(size: 20, weight: FontWeight.w800),
                    ),
                    Text(
                      'Pilih foto plastik untuk melihat pratinjaunya.',
                      textAlign: TextAlign.center,
                      style: bodyStyle(size: 13, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            if (imageBytes != null)
              Positioned(
                top: 12,
                right: 12,
                child: IconButton.filledTonal(
                  tooltip: 'Ganti gambar',
                  onPressed: onClearImage,
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _controls(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sudah pas? Pastikan objek terlihat jelas ya.',
          style: bodyStyle(size: 15, weight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: 'Kamera',
                icon: Icons.photo_camera_outlined,
                onPressed: onOpenCamera,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SecondaryButton(
                label: 'Galeri',
                icon: Icons.photo_library_outlined,
                onPressed: onPickGallery,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: PrimaryButton(
            label: isClassifying ? 'Lagi mengenali...' : 'Klasifikasikan',
            icon: isClassifying ? null : Icons.auto_awesome_rounded,
            isLoading: isClassifying,
            enabled: imageBytes != null && !isClassifying,
            onPressed: onClassify,
          ),
        ),
        if (imageBytes != null) ...[
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: onClearImage,
              child: Text(
                'Ganti gambar',
                style: bodyStyle(
                  weight: FontWeight.w800,
                  color: AppColors.leafDark,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
