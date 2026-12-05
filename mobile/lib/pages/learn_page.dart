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
        final screenWidth = MediaQuery.sizeOf(context).width;
        final desktop = screenWidth > 1024;
        final columns = screenWidth > 1024
            ? 4
            : screenWidth > 600
            ? 3
            : 2;
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _banner(desktop: desktop),
              SizedBox(height: desktop ? 24 : 20),
              GridView.builder(
                itemCount: PlasticTypes.all.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  mainAxisExtent: desktop ? 300 : 270,
                ),
                itemBuilder: (context, index) {
                  final type = PlasticTypes.all[index];
                  return _LearnCard(plasticType: type, desktop: desktop);
                },
              ),
              const SizedBox(height: 20),
              _informationCards(desktop: desktop),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _banner({required bool desktop}) {
    return Container(
      key: desktop ? const ValueKey('learn-banner') : null,
      height: desktop ? 170 : null,
      padding: desktop
          ? const EdgeInsets.symmetric(horizontal: 30, vertical: 24)
          : const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.leaf,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        children: [
          Expanded(
            child: desktop
                ? Text.rich(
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
                      size: 38,
                      weight: FontWeight.w800,
                      color: AppColors.cream,
                      height: 1.1,
                    ),
                  )
                : Text(
                    'Kenalan sama 4 jenis plastik yuk!',
                    style: displayStyle(
                      size: 26,
                      weight: FontWeight.w800,
                      color: AppColors.cream,
                      height: 1.15,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          BottleMascot(size: desktop ? 110 : 90),
        ],
      ),
    );
  }

  Widget _informationCards({required bool desktop}) {
    final howItWorks = InfoCard(
      title: 'Bagaimana aplikasi ini bekerja?',
      icon: Icons.auto_awesome_rounded,
      child: Text(
        'Pilih atau ambil foto satu benda plastik. Pada tahap demo, aplikasi '
        'menampilkan contoh hasil klasifikasi secara lokal. Integrasi model '
        'akan ditambahkan pada tahap berikutnya.',
        style: bodyStyle(),
      ),
    );
    final limitations = InfoCard(
      title: 'Keterbatasan',
      icon: Icons.info_outline_rounded,
      child: Text(
        'Jenis plastik tidak selalu dapat dipastikan dari tampilan foto saja. '
        'Hasil klasifikasi adalah prediksi dan informasi daur ulang dapat '
        'berbeda menurut fasilitas setempat.',
        style: bodyStyle(),
      ),
    );

    if (!desktop) {
      return Column(
        children: [howItWorks, const SizedBox(height: 14), limitations],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: howItWorks),
        const SizedBox(width: 20),
        Expanded(child: limitations),
      ],
    );
  }
}

class _LearnCard extends StatelessWidget {
  const _LearnCard({required this.plasticType, required this.desktop});

  final PlasticType plasticType;
  final bool desktop;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(desktop ? 24 : 16),
      decoration: BoxDecoration(
        color: plasticType.background,
        borderRadius: BorderRadius.circular(desktop ? 32 : 22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                plasticType.symbol,
                style: displayStyle(
                  size: desktop ? 60 : 44,
                  weight: FontWeight.w800,
                  color: plasticType.accent,
                ),
              ),
              const Spacer(),
              Text(
                plasticType.code,
                style: displayStyle(
                  size: desktop ? 28 : 22,
                  weight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: desktop ? 4 : 6),
          Text(
            plasticType.fullName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: bodyStyle(
              size: desktop ? 13 : 12,
              weight: FontWeight.w800,
              color: plasticType.accent,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Text(
              plasticType.description,
              maxLines: desktop ? 4 : 3,
              overflow: TextOverflow.ellipsis,
              style: bodyStyle(
                size: desktop ? 14 : 13,
                weight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'Contoh: ${plasticType.example}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: bodyStyle(size: 13, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
