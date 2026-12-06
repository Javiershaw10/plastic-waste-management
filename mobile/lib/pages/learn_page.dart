import 'package:material_ui/material_ui.dart';

import '../data/plastic_types.dart';
import '../theme/app_theme.dart';
import '../widgets/app_components.dart';

class LearnPage extends StatelessWidget {
  const LearnPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide = width >= 840;
        final compact = width < 440;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(title: 'Belajar'),
              const SizedBox(height: 16),
              _banner(compact: compact, wide: wide),
              SizedBox(height: wide ? 20 : 16),
              _plasticGrid(columns: wide ? 4 : 2, compact: compact),
              SizedBox(height: wide ? 20 : 16),
              _informationCards(
                sideBySide: wide,
                horizontalSteps: width >= 460,
                showLimitationsMascot: width >= 300,
                compact: compact,
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _banner({required bool compact, required bool wide}) {
    final mascotSize = compact ? 72.0 : (wide ? 104.0 : 88.0);
    return Container(
      key: const ValueKey('learn-banner'),
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.leaf,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: const [
          BoxShadow(color: AppColors.leafDark, offset: Offset(0, 4)),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: -24,
            bottom: -44,
            child: IgnorePointer(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.leafDark.withAlpha(70),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 18 : 26,
              vertical: compact ? 16 : 20,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Kenalan sama '),
                            TextSpan(
                              text: '4 jenis plastik',
                              style: TextStyle(color: AppColors.lime),
                            ),
                            const TextSpan(text: ' yuk!'),
                          ],
                        ),
                        style: displayStyle(
                          size: compact ? 23 : (wide ? 36 : 28),
                          weight: FontWeight.w800,
                          color: AppColors.cream,
                          height: 1.12,
                        ),
                      ),
                      if (!compact) ...[
                        const SizedBox(height: 10),
                        DottedPath(
                          maxWidth: 180,
                          color: AppColors.cream.withAlpha(110),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                BottleMascot(
                  size: mascotSize,
                  pose: PlikoPose.wave,
                  onGreen: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _plasticGrid({required int columns, required bool compact}) {
    final types = PlasticTypes.all;
    final spacing = compact ? 10.0 : 14.0;
    return Column(
      children: [
        for (var start = 0; start < types.length; start += columns) ...[
          if (start > 0) SizedBox(height: spacing),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var col = 0; col < columns; col++) ...[
                  if (col > 0) SizedBox(width: spacing),
                  Expanded(
                    child: start + col < types.length
                        ? _LearnCard(
                            plasticType: types[start + col],
                            compact: compact,
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _informationCards({
    required bool sideBySide,
    required bool horizontalSteps,
    required bool showLimitationsMascot,
    required bool compact,
  }) {
    final steps = const [
      _HowToStep(
        number: '1',
        icon: Icons.photo_camera_outlined,
        label: 'Foto sampah plastikmu',
      ),
      _HowToStep(
        number: '2',
        icon: Icons.schedule_rounded,
        label: 'Tunggu sebentar',
      ),
      _HowToStep(
        number: '3',
        icon: Icons.check_rounded,
        label: 'Lihat jenis & cara daur ulangnya',
      ),
    ];

    final howTo = InfoCard(
      title: 'Cara pakai',
      icon: Icons.menu_book_outlined,
      child: horizontalSteps
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var index = 0; index < steps.length; index++) ...[
                  if (index > 0)
                    const Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(top: 24, left: 6, right: 6),
                        child: DottedPath(),
                      ),
                    ),
                  Expanded(flex: 2, child: steps[index]),
                ],
              ],
            )
          : Column(
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  if (i > 0) const SizedBox(height: 12),
                  _CompactHowToRow(step: steps[i]),
                ],
              ],
            ),
    );

    final limitations = InfoCard(
      title: 'Keterbatasan',
      icon: Icons.info_outline_rounded,
      borderColor: AppColors.lime,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.leaf,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'Perlu diingat',
                    style: bodyStyle(
                      size: 12,
                      weight: FontWeight.w800,
                      color: AppColors.cream,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Hasil bisa kurang tepat jika foto gelap atau buram. '
                  'Informasi daur ulang juga dapat berbeda di tiap daerah.',
                  style: bodyStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
          if (showLimitationsMascot) ...[
            const SizedBox(width: 10),
            BottleMascot(
              size: compact ? 64 : 78,
              pose: PlikoPose.thinking,
              onGreen: false,
            ),
          ],
        ],
      ),
    );

    if (!sideBySide) {
      return Column(children: [howTo, const SizedBox(height: 14), limitations]);
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 3, child: howTo),
          const SizedBox(width: 16),
          Expanded(flex: 2, child: limitations),
        ],
      ),
    );
  }
}

class _LearnCard extends StatelessWidget {
  const _LearnCard({required this.plasticType, required this.compact});

  final PlasticType plasticType;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 14 : 18),
      decoration: BoxDecoration(
        color: plasticType.background,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PlasticCodeBadge(
                plasticType: plasticType,
                size: compact ? 42 : 50,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      plasticType.code,
                      maxLines: 1,
                      softWrap: false,
                      style: displayStyle(
                        size: compact ? 21 : 25,
                        weight: FontWeight.w800,
                        color: plasticType.accent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            plasticType.fullName,
            style: bodyStyle(
              size: compact ? 13 : 14,
              weight: FontWeight.w800,
              color: plasticType.accent,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            plasticType.description,
            textAlign: TextAlign.justify,
            style: bodyStyle(
              size: compact ? 13 : 14,
              weight: FontWeight.w600,
              height: 1.38,
            ),
          ),
          const Spacer(),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              'Contoh: ${plasticType.example}',
              textAlign: TextAlign.center,
              style: bodyStyle(
                size: compact ? 12 : 13,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HowToStep extends StatelessWidget {
  const _HowToStep({
    required this.number,
    required this.icon,
    required this.label,
  });

  final String number;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.mint,
            border: Border.all(color: AppColors.leaf, width: 2),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(icon, color: AppColors.leaf, size: 24),
        ),
        const SizedBox(height: 8),
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.leaf,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: bodyStyle(
              size: 12,
              weight: FontWeight.w800,
              color: AppColors.cream,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: displayStyle(size: 14, weight: FontWeight.w700, height: 1.2),
        ),
      ],
    );
  }
}

class _CompactHowToRow extends StatelessWidget {
  const _CompactHowToRow({required this.step});

  final _HowToStep step;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.mint,
            border: Border.all(color: AppColors.leaf, width: 2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(step.icon, color: AppColors.leaf, size: 22),
        ),
        const SizedBox(width: 12),
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.leaf,
            shape: BoxShape.circle,
          ),
          child: Text(
            step.number,
            style: bodyStyle(
              size: 12,
              weight: FontWeight.w800,
              color: AppColors.cream,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            step.label,
            style: displayStyle(size: 15, weight: FontWeight.w700, height: 1.2),
          ),
        ),
      ],
    );
  }
}
