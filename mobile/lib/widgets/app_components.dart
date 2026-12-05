import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/plastic_types.dart';
import '../theme/app_theme.dart';

class PageHeading extends StatelessWidget {
  const PageHeading({
    required this.title,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: displayStyle(size: 30, weight: FontWeight.w800)),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: bodyStyle(color: AppColors.muted)),
        ],
      ],
    );
  }
}

class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.enabled = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool enabled;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.enabled && !widget.isLoading;
    return GestureDetector(
      onTapDown: isEnabled ? (_) => setState(() => _pressed = true) : null,
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: isEnabled ? (_) => setState(() => _pressed = false) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
        height: 58,
        decoration: BoxDecoration(
          color: isEnabled ? AppColors.lime : AppColors.lime.withAlpha(130),
          borderRadius: BorderRadius.circular(20),
          boxShadow: _pressed || !isEnabled
              ? const []
              : const [
                  BoxShadow(
                    color: AppColors.leafDark,
                    offset: Offset(0, 4),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: isEnabled ? widget.onPressed : null,
            child: Center(
              child: widget.isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.ink,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(widget.icon, size: 22),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          widget.label,
                          style: displayStyle(
                            size: 20,
                            weight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.onGreen = false,
    super.key,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool onGreen;

  @override
  Widget build(BuildContext context) {
    final foreground = onGreen ? AppColors.cream : AppColors.leafDark;
    return SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 19),
        label: Text(label, style: bodyStyle(weight: FontWeight.w800)),
        style: OutlinedButton.styleFrom(
          foregroundColor: foreground,
          side: BorderSide(
            color: onGreen ? AppColors.cream.withAlpha(105) : AppColors.leaf,
            width: 2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }
}

class PlasticTypeCard extends StatelessWidget {
  const PlasticTypeCard({
    required this.plasticType,
    this.large = false,
    super.key,
  });

  final PlasticType plasticType;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(large ? 18 : 14),
      decoration: BoxDecoration(
        color: plasticType.background,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: large ? 52 : 44,
            height: large ? 52 : 44,
            decoration: const BoxDecoration(
              color: AppColors.cream,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              plasticType.symbol,
              style: displayStyle(
                size: large ? 26 : 22,
                weight: FontWeight.w700,
                color: plasticType.accent,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plasticType.code,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(
                    size: large ? 21 : 20,
                    weight: FontWeight.w800,
                  ),
                ),
                Text(
                  plasticType.example,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: bodyStyle(size: 13, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(title, style: displayStyle(size: 19));
  }
}

class TipsCard extends StatelessWidget {
  const TipsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cream,
        border: Border.all(color: AppColors.lime, width: 2),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.lime,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lightbulb_outline_rounded, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: bodyStyle(),
                children: const [
                  TextSpan(
                    text: 'Tips: ',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(
                    text: 'foto di tempat terang, satu objek saja ya!',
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

class BottleMascot extends StatelessWidget {
  const BottleMascot({
    this.size = 112,
    super.key,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    final bottleWidth = size * 0.62;
    final bottleHeight = size * 0.88;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: size * 0.02,
            child: Container(
              width: bottleWidth * 0.44,
              height: size * 0.12,
              decoration: BoxDecoration(
                color: AppColors.lime,
                borderRadius: BorderRadius.circular(7),
              ),
            ),
          ),
          Positioned(
            top: size * 0.12,
            child: Container(
              width: bottleWidth,
              height: bottleHeight,
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(size * 0.14),
              ),
              child: Column(
                children: [
                  SizedBox(height: size * 0.27),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _eye(size * 0.075),
                      SizedBox(width: size * 0.12),
                      _eye(size * 0.075),
                    ],
                  ),
                  SizedBox(height: size * 0.02),
                  Icon(
                    Icons.sentiment_satisfied_alt_rounded,
                    size: size * 0.19,
                    color: AppColors.ink,
                  ),
                  const Spacer(),
                  Container(
                    height: size * 0.18,
                    decoration: const BoxDecoration(
                      color: AppColors.lime,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: size * 0.4,
            right: size * 0.03,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.lime,
              size: size * 0.15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _eye(double size) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.ink,
          shape: BoxShape.circle,
        ),
      );
}

class ImagePreview extends StatelessWidget {
  const ImagePreview({
    required this.imageBytes,
    this.height = 230,
    super.key,
  });

  final Uint8List? imageBytes;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (imageBytes == null) {
      return Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(26),
        ),
        child: const Center(
          child: BottleMascot(size: 120),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Image.memory(
        imageBytes!,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  const InfoCard({
    required this.title,
    required this.child,
    this.icon,
    super.key,
  });

  final String title;
  final Widget child;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: AppColors.leaf, size: 22),
                const SizedBox(width: 8),
              ],
              Expanded(child: SectionTitle(title)),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class DashedPreviewBorder extends StatelessWidget {
  const DashedPreviewBorder({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRRectPainter(),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: child,
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.leaf
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(32),
        ),
      );
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 10).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + 7;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
