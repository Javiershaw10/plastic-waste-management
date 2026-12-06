import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/plastic_types.dart';
import '../theme/app_theme.dart';
import '../widgets/app_components.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    required this.onStartScan,
    required this.onPickImage,
    super.key,
  });

  final VoidCallback onStartScan;
  final ValueChanged<ImageSource> onPickImage;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final screenWidth = MediaQuery.sizeOf(context).width;
        final twoColumn = width >= 740;
        final compactCards = width < 880;
        final isMobile = screenWidth <= AppBreakpoints.mobileMax;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo!',
                style: bodyStyle(
                  size: isMobile ? 15 : 17,
                  weight: FontWeight.w800,
                  color: AppColors.leaf,
                ),
              ),
              Text(
                'Yuk kenali sampah plastikmu',
                style: displayStyle(
                  size: screenWidth > AppBreakpoints.tabletMax
                      ? 40
                      : isMobile
                      ? 28
                      : 33,
                  weight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              SizedBox(height: isMobile ? 16 : 22),
              if (twoColumn)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: _heroCard(wide: true)),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 5,
                      child: _plasticSection(
                        compact: compactCards,
                        showPath: true,
                      ),
                    ),
                  ],
                )
              else ...[
                _heroCard(wide: false),
                const SizedBox(height: 22),
                _plasticSection(compact: isMobile, showPath: !isMobile),
              ],
              SizedBox(height: isMobile ? 18 : 24),
              const TipsCard(),
              const SizedBox(height: 14),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Tanpa login. Gambar tidak disimpan.',
                        textAlign: TextAlign.center,
                        style: bodyStyle(size: 12, color: AppColors.muted),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _plasticSection({required bool compact, required bool showPath}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle('Jenis yang bisa dikenali', showPath: showPath),
        const SizedBox(height: 12),
        _plasticGrid(compact: compact),
      ],
    );
  }

  Widget _plasticGrid({required bool compact}) {
    final types = PlasticTypes.all;
    final spacing = compact ? 10.0 : 12.0;
    return Column(
      children: [
        for (var row = 0; row < types.length; row += 2) ...[
          if (row > 0) SizedBox(height: spacing),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: PlasticTypeCard(
                    plasticType: types[row],
                    compact: compact,
                  ),
                ),
                SizedBox(width: spacing),
                Expanded(
                  child: row + 1 < types.length
                      ? PlasticTypeCard(
                          plasticType: types[row + 1],
                          compact: compact,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _heroCard({required bool wide}) {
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
                width: wide ? 180 : 140,
                height: wide ? 180 : 140,
                decoration: BoxDecoration(
                  color: AppColors.leafDark.withAlpha(65),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Positioned(
            right: wide ? 24 : 16,
            top: 16,
            child: const IgnorePointer(
              child: Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.lime,
                size: 20,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(wide ? 26 : 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Foto sampah plastik, kami bantu kenali jenisnya',
                            style: displayStyle(
                              size: wide ? 26 : 22,
                              weight: FontWeight.w800,
                              color: AppColors.cream,
                              height: 1.15,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ambil foto atau pilih gambar untuk memulai.',
                            style: bodyStyle(
                              size: wide ? 15 : 13,
                              color: AppColors.cream.withAlpha(230),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: wide ? 12 : 6),
                    BottleMascot(
                      size: wide ? 116 : 84,
                      pose: PlikoPose.wave,
                      onGreen: true,
                    ),
                  ],
                ),
                SizedBox(height: wide ? 20 : 16),
                if (wide)
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 160),
                        child: PrimaryButton(
                          label: 'Mulai Scan',
                          icon: Icons.center_focus_strong_rounded,
                          onPressed: onStartScan,
                        ),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 176),
                        child: SecondaryButton(
                          label: 'Pilih dari Galeri',
                          icon: Icons.photo_library_outlined,
                          onPressed: () => onPickImage(ImageSource.gallery),
                          onGreen: true,
                        ),
                      ),
                    ],
                  )
                else ...[
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      label: 'Mulai Scan',
                      icon: Icons.center_focus_strong_rounded,
                      onPressed: onStartScan,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SecondaryButton(
                      label: 'Pilih dari Galeri',
                      icon: Icons.photo_library_outlined,
                      onPressed: () => onPickImage(ImageSource.gallery),
                      onGreen: true,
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
}
