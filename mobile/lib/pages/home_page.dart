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
        final screenWidth = MediaQuery.sizeOf(context).width;
        final wide = screenWidth > 1024 || constraints.maxWidth > 900;
        final desktop = screenWidth > 1024;
        final gridColumns = desktop
            ? 4
            : screenWidth > 600
            ? 3
            : 2;

        return SingleChildScrollView(
          child: desktop
              ? _desktopContent()
              : _mobileContent(gridColumns: gridColumns, wide: wide),
        );
      },
    );
  }

  Widget _mobileContent({required int gridColumns, required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Halo! 👋', style: bodyStyle(size: 17, color: AppColors.muted)),
        Text(
          'Yuk kenali sampah plastikmu',
          style: displayStyle(size: 30, weight: FontWeight.w800, height: 1.12),
        ),
        const SizedBox(height: 20),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: _heroCard()),
              const SizedBox(width: 20),
              const Expanded(child: TipsCard()),
            ],
          )
        else ...[
          _heroCard(),
          const SizedBox(height: 24),
        ],
        const SizedBox(height: 24),
        const SectionTitle('Jenis yang bisa dikenali'),
        const SizedBox(height: 12),
        _plasticGrid(gridColumns: gridColumns, desktop: false),
        if (!wide) ...[const SizedBox(height: 20), const TipsCard()],
        const SizedBox(height: 18),
        Center(
          child: Text(
            '🔒  Tanpa login. Gambar tidak disimpan.',
            textAlign: TextAlign.center,
            style: bodyStyle(size: 13, color: AppColors.muted),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _desktopContent() {
    return Column(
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
                    'Halo! 👋',
                    style: bodyStyle(size: 20, color: AppColors.muted),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Yuk kenali sampah plastikmu',
                    style: displayStyle(
                      size: 54,
                      weight: FontWeight.w800,
                      height: 1.04,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Foto sampah plastik, kami bantu kenali jenisnya',
                    style: bodyStyle(size: 18, color: AppColors.muted),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: 240,
                        child: PrimaryButton(
                          label: 'Mulai Scan',
                          icon: Icons.center_focus_strong_rounded,
                          onPressed: onStartScan,
                        ),
                      ),
                      SizedBox(
                        width: 190,
                        child: SecondaryButton(
                          label: 'Pilih dari Galeri',
                          icon: Icons.photo_library_outlined,
                          onPressed: () => onPickImage(ImageSource.gallery),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 48),
            Expanded(child: _desktopMascotCard()),
          ],
        ),
        const SizedBox(height: 28),
        Text(
          'Jenis yang bisa dikenali',
          style: displayStyle(size: 22, weight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        _plasticGrid(gridColumns: 4, desktop: true),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(child: TipsCard()),
            const SizedBox(width: 24),
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    size: 18,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Tanpa login. Gambar tidak disimpan.',
                      style: bodyStyle(size: 13, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _plasticGrid({required int gridColumns, required bool desktop}) {
    return GridView.builder(
      itemCount: PlasticTypes.all.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: gridColumns,
        mainAxisSpacing: desktop ? 16 : 12,
        crossAxisSpacing: desktop ? 16 : 12,
        mainAxisExtent: desktop ? 88 : 78,
      ),
      itemBuilder: (context, index) =>
          PlasticTypeCard(plasticType: PlasticTypes.all[index], large: desktop),
    );
  }

  Widget _desktopMascotCard() {
    return Container(
      height: 330,
      decoration: BoxDecoration(
        color: AppColors.leaf,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              color: AppColors.leafDark.withAlpha(90),
              shape: BoxShape.circle,
            ),
          ),
          const BottleMascot(size: 230),
          const Positioned(
            left: 44,
            top: 42,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.lime,
              size: 28,
            ),
          ),
          const Positioned(
            right: 54,
            top: 72,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.cream,
              size: 20,
            ),
          ),
          const Positioned(
            right: 72,
            bottom: 40,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.lime,
              size: 34,
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      decoration: BoxDecoration(
        color: AppColors.leaf,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Foto sampah plastik, kami bantu kenali jenisnya',
                  style: displayStyle(
                    size: 22,
                    weight: FontWeight.w700,
                    color: AppColors.cream,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const BottleMascot(size: 100),
            ],
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Mulai Scan',
            icon: Icons.center_focus_strong_rounded,
            onPressed: onStartScan,
          ),
          const SizedBox(height: 12),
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
      ),
    );
  }
}
