import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/plastic_types.dart';
import '../theme/app_theme.dart';

enum PlikoPose { wave, cheer, point, magnify, sad, thinking }

typedef PlikoMascot = BottleMascot;

class PageHeading extends StatelessWidget {
  const PageHeading({
    required this.title,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final headingSize = width > AppBreakpoints.tabletMax
        ? 36.0
        : width > AppBreakpoints.mobileMax
        ? 30.0
        : 26.0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: displayStyle(
                  size: headingSize,
                  weight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: bodyStyle(
                    size: width > AppBreakpoints.mobileMax ? 15 : 14,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 16), trailing!],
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
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.enabled && !widget.isLoading;
    final fillColor = !isEnabled
        ? AppColors.lime.withAlpha(140)
        : _hovered
        ? AppColors.limeHover
        : AppColors.lime;
    return MouseRegion(
      onEnter: isEnabled ? (_) => setState(() => _hovered = true) : null,
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: isEnabled ? (_) => setState(() => _pressed = true) : null,
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: isEnabled ? (_) => setState(() => _pressed = false) : null,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 100),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
            constraints: const BoxConstraints(minHeight: 52),
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(AppRadius.button),
              boxShadow: _pressed || !isEnabled ? const [] : AppShadows.button,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.button),
                onTap: isEnabled ? widget.onPressed : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: widget.isLoading
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                widget.label,
                                textAlign: TextAlign.center,
                                style: displayStyle(
                                  size: 17,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (widget.icon != null) ...[
                              Icon(widget.icon, size: 21, color: AppColors.ink),
                              const SizedBox(width: 8),
                            ],
                            Flexible(
                              child: Text(
                                widget.label,
                                textAlign: TextAlign.center,
                                style: displayStyle(
                                  size: 18,
                                  weight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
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
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: foreground,
        backgroundColor: onGreen ? Colors.transparent : AppColors.cream,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        minimumSize: const Size(0, 48),
        side: BorderSide(
          color: onGreen ? AppColors.cream.withAlpha(115) : AppColors.leaf,
          width: 2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 19),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: bodyStyle(
                size: 15,
                weight: FontWeight.w800,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderColor = AppColors.border,
    this.backgroundColor = AppColors.cream,
    this.radius = AppRadius.lg,
    this.showShadow = true,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color borderColor;
  final Color backgroundColor;
  final double radius;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: showShadow ? AppShadows.card : const [],
      ),
      child: child,
    );
  }
}

class PlasticCodeBadge extends StatelessWidget {
  const PlasticCodeBadge({
    required this.plasticType,
    this.size = 44,
    this.fontSize,
    this.creamBackground = true,
    super.key,
  });

  final PlasticType plasticType;
  final double size;
  final double? fontSize;
  final bool creamBackground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: creamBackground ? AppColors.cream : plasticType.background,
        border: Border.all(color: plasticType.accent, width: 2.5),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: Text(
        plasticType.symbol,
        style: displayStyle(
          size: fontSize ?? size * 0.62,
          weight: FontWeight.w800,
          color: plasticType.accent,
          height: 1,
        ),
      ),
    );
  }
}

class PlasticTypeCard extends StatelessWidget {
  const PlasticTypeCard({
    required this.plasticType,
    this.large = false,
    this.compact = false,
    super.key,
  });

  final PlasticType plasticType;
  final bool large;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final badgeSize = large ? 48.0 : (compact ? 38.0 : 42.0);
    return Container(
      padding: EdgeInsets.all(large ? 14 : (compact ? 10 : 12)),
      decoration: BoxDecoration(
        color: AppColors.cream,
        border: Border.all(color: AppColors.border, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          PlasticCodeBadge(
            plasticType: plasticType,
            size: badgeSize,
            creamBackground: false,
          ),
          SizedBox(width: compact ? 8 : 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  plasticType.code,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayStyle(
                    size: large ? 21 : (compact ? 18 : 20),
                    weight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  plasticType.example,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: bodyStyle(
                    size: compact ? 12 : 13,
                    weight: FontWeight.w700,
                    color: AppColors.muted,
                    height: 1.2,
                  ),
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
  const SectionTitle(this.title, {this.showPath = false, super.key});

  final String title;
  final bool showPath;

  @override
  Widget build(BuildContext context) {
    if (!showPath) {
      return Text(
        title,
        style: displayStyle(size: 20, weight: FontWeight.w800),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final showLine = constraints.maxWidth >= 350;
        return Row(
          children: [
            const Icon(Icons.eco_outlined, size: 22, color: AppColors.leaf),
            const SizedBox(width: 8),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  maxLines: 1,
                  softWrap: false,
                  style: displayStyle(size: 20, weight: FontWeight.w800),
                ),
              ),
            ),
            if (showLine) ...[
              const SizedBox(width: 12),
              const SizedBox(width: 72, child: DottedPath()),
            ],
          ],
        );
      },
    );
  }
}

class TipsCard extends StatelessWidget {
  const TipsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width <= AppBreakpoints.mobileMax;
    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 14 : 18,
        vertical: compact ? 12 : 14,
      ),
      borderColor: AppColors.lime,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.lime,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              size: 21,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: bodyStyle(size: compact ? 14 : 15),
                children: const [
                  TextSpan(
                    text: 'Tips: ',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  TextSpan(text: 'foto di tempat terang, satu objek saja ya!'),
                ],
              ),
            ),
          ),
          if (!compact) ...[
            const SizedBox(width: 12),
            const Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.leaf,
              size: 22,
            ),
          ],
        ],
      ),
    );
  }
}

class AppChip extends StatelessWidget {
  const AppChip({required this.label, this.icon, super.key});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cream,
        border: Border.all(color: AppColors.lime, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: AppColors.leaf),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: bodyStyle(size: 13, weight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class SpeechBubble extends StatelessWidget {
  const SpeechBubble({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.cream,
        border: Border.all(color: AppColors.border, width: 2),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppRadius.lg),
          topRight: Radius.circular(AppRadius.lg),
          bottomRight: Radius.circular(AppRadius.lg),
          bottomLeft: Radius.circular(8),
        ),
        boxShadow: AppShadows.card,
      ),
      child: child,
    );
  }
}

class DottedPath extends StatelessWidget {
  const DottedPath({
    this.axis = Axis.horizontal,
    this.maxWidth,
    this.color = const Color(0x662F9E4F),
    super.key,
  });

  final Axis axis;
  final double? maxWidth;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final child = SizedBox(
      width: axis == Axis.horizontal ? double.infinity : 4,
      height: axis == Axis.horizontal ? 4 : double.infinity,
      child: CustomPaint(
        painter: _DottedPathPainter(axis: axis, color: color),
      ),
    );
    if (maxWidth != null) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth!),
        child: child,
      );
    }
    return child;
  }
}

class _DottedPathPainter extends CustomPainter {
  const _DottedPathPainter({required this.axis, required this.color});

  final Axis axis;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    const dash = 6.0;
    const gap = 8.0;
    if (axis == Axis.horizontal) {
      final y = size.height / 2;
      for (var x = 2.0; x < size.width - 2; x += dash + gap) {
        final end = (x + dash).clamp(0.0, size.width - 2);
        canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      }
    } else {
      final x = size.width / 2;
      for (var y = 2.0; y < size.height - 2; y += dash + gap) {
        final end = (y + dash).clamp(0.0, size.height - 2);
        canvas.drawLine(Offset(x, y), Offset(x, end), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DottedPathPainter oldDelegate) =>
      oldDelegate.axis != axis || oldDelegate.color != color;
}

class BottleMascot extends StatelessWidget {
  const BottleMascot({
    this.size = 112,
    this.pose = PlikoPose.wave,
    this.onGreen = true,
    super.key,
  });

  final double size;
  final PlikoPose pose;
  final bool onGreen;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _PlikoPainter(pose: pose, onGreen: onGreen),
      ),
    );
  }
}

class _PlikoPainter extends CustomPainter {
  const _PlikoPainter({required this.pose, required this.onGreen});

  final PlikoPose pose;
  final bool onGreen;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyColor = onGreen ? AppColors.cream : AppColors.leaf;
    final capColor = onGreen ? AppColors.lime : AppColors.leafDark;
    final labelColor = AppColors.lime;
    final armColor = onGreen ? AppColors.cream : AppColors.leaf;
    final faceColor = AppColors.ink;

    final armPaint = Paint()
      ..color = armColor
      ..strokeWidth = (w * 0.065).clamp(2.5, 9.0)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Arms based on pose (drawn inside bounds)
    switch (pose) {
      case PlikoPose.wave:
        canvas.drawLine(
          Offset(w * 0.24, h * 0.46),
          Offset(w * 0.12, h * 0.57),
          armPaint,
        );
        canvas.drawLine(
          Offset(w * 0.76, h * 0.46),
          Offset(w * 0.90, h * 0.28),
          armPaint,
        );
      case PlikoPose.cheer:
        canvas.drawLine(
          Offset(w * 0.24, h * 0.44),
          Offset(w * 0.10, h * 0.24),
          armPaint,
        );
        canvas.drawLine(
          Offset(w * 0.76, h * 0.44),
          Offset(w * 0.90, h * 0.24),
          armPaint,
        );
      case PlikoPose.point:
        canvas.drawLine(
          Offset(w * 0.24, h * 0.46),
          Offset(w * 0.12, h * 0.56),
          armPaint,
        );
        canvas.drawLine(
          Offset(w * 0.76, h * 0.46),
          Offset(w * 0.93, h * 0.42),
          armPaint,
        );
      case PlikoPose.magnify:
      case PlikoPose.sad:
      case PlikoPose.thinking:
        canvas.drawLine(
          Offset(w * 0.24, h * 0.48),
          Offset(w * 0.14, h * 0.60),
          armPaint,
        );
        canvas.drawLine(
          Offset(w * 0.76, h * 0.48),
          Offset(w * 0.86, h * 0.58),
          armPaint,
        );
    }

    // Cap
    final capRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.37, h * 0.05, w * 0.26, h * 0.11),
      Radius.circular(w * 0.05),
    );
    canvas.drawRRect(capRect, Paint()..color = capColor);

    // Bottle neck & body
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.23, h * 0.17, w * 0.54, h * 0.74),
      Radius.circular(w * 0.15),
    );
    final neckRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.34, h * 0.14, w * 0.32, h * 0.10),
      Radius.circular(w * 0.05),
    );
    final bodyPaint = Paint()..color = bodyColor;
    canvas.drawRRect(neckRect, bodyPaint);
    canvas.drawRRect(bodyRect, bodyPaint);

    // Label band
    final bandRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.23, h * 0.63, w * 0.54, h * 0.15),
      Radius.circular(w * 0.03),
    );
    canvas.drawRRect(bandRect, Paint()..color = labelColor);

    // Eyes
    final eyePaint = Paint()..color = faceColor;
    final eyeStroke = Paint()
      ..color = faceColor
      ..strokeWidth = (w * 0.038).clamp(1.6, 4.5)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (pose == PlikoPose.cheer) {
      // Happy curved eyes
      final leftEye = Path()
        ..moveTo(w * 0.35, h * 0.42)
        ..quadraticBezierTo(w * 0.40, h * 0.36, w * 0.45, h * 0.42);
      final rightEye = Path()
        ..moveTo(w * 0.55, h * 0.42)
        ..quadraticBezierTo(w * 0.60, h * 0.36, w * 0.65, h * 0.42);
      canvas.drawPath(leftEye, eyeStroke);
      canvas.drawPath(rightEye, eyeStroke);
    } else {
      final eyeRadius = (w * 0.038).clamp(1.8, 5.5);
      canvas.drawCircle(Offset(w * 0.40, h * 0.41), eyeRadius, eyePaint);
      canvas.drawCircle(Offset(w * 0.60, h * 0.41), eyeRadius, eyePaint);
    }

    // Mouth
    final mouthPaint = Paint()
      ..color = faceColor
      ..strokeWidth = (w * 0.036).clamp(1.6, 4.2)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    switch (pose) {
      case PlikoPose.cheer:
        final smile = Path()
          ..moveTo(w * 0.39, h * 0.49)
          ..quadraticBezierTo(w * 0.50, h * 0.60, w * 0.61, h * 0.49)
          ..close();
        canvas.drawPath(smile, Paint()..color = faceColor);
      case PlikoPose.sad:
        final frown = Path()
          ..moveTo(w * 0.41, h * 0.54)
          ..quadraticBezierTo(w * 0.50, h * 0.48, w * 0.59, h * 0.54);
        canvas.drawPath(frown, mouthPaint);
      case PlikoPose.thinking:
        canvas.drawLine(
          Offset(w * 0.42, h * 0.52),
          Offset(w * 0.58, h * 0.52),
          mouthPaint,
        );
      case PlikoPose.wave:
      case PlikoPose.point:
      case PlikoPose.magnify:
        final smile = Path()
          ..moveTo(w * 0.40, h * 0.49)
          ..quadraticBezierTo(w * 0.50, h * 0.57, w * 0.60, h * 0.49);
        canvas.drawPath(smile, mouthPaint);
    }

    // Pose accessories inside bounds
    if (pose == PlikoPose.thinking) {
      canvas.drawCircle(
        Offset(w * 0.85, h * 0.16),
        w * 0.09,
        Paint()..color = AppColors.lime,
      );
      final qPainter = TextPainter(
        text: TextSpan(
          text: '?',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: (w * 0.12).clamp(8.0, 18.0),
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      qPainter.paint(
        canvas,
        Offset(w * 0.85 - qPainter.width / 2, h * 0.16 - qPainter.height / 2),
      );
    } else if (pose == PlikoPose.magnify) {
      final lensCenter = Offset(w * 0.82, h * 0.56);
      final lensRadius = w * 0.10;
      canvas.drawCircle(
        lensCenter,
        lensRadius,
        Paint()..color = AppColors.cream.withAlpha(220),
      );
      canvas.drawCircle(
        lensCenter,
        lensRadius,
        Paint()
          ..color = AppColors.leafDark
          ..strokeWidth = (w * 0.032).clamp(1.8, 4.0)
          ..style = PaintingStyle.stroke,
      );
      canvas.drawLine(
        Offset(w * 0.89, h * 0.63),
        Offset(w * 0.95, h * 0.72),
        Paint()
          ..color = AppColors.leafDark
          ..strokeWidth = (w * 0.04).clamp(2.0, 5.0)
          ..strokeCap = StrokeCap.round,
      );
    } else if (pose == PlikoPose.wave || pose == PlikoPose.cheer) {
      // Sparkle star
      final cx = w * 0.15;
      final cy = h * 0.16;
      final r = w * 0.065;
      final star = Path()
        ..moveTo(cx, cy - r)
        ..lineTo(cx + r * 0.28, cy - r * 0.28)
        ..lineTo(cx + r, cy)
        ..lineTo(cx + r * 0.28, cy + r * 0.28)
        ..lineTo(cx, cy + r)
        ..lineTo(cx - r * 0.28, cy + r * 0.28)
        ..lineTo(cx - r, cy)
        ..lineTo(cx - r * 0.28, cy - r * 0.28)
        ..close();
      canvas.drawPath(star, Paint()..color = AppColors.lime);
    }
  }

  @override
  bool shouldRepaint(covariant _PlikoPainter oldDelegate) =>
      oldDelegate.pose != pose || oldDelegate.onGreen != onGreen;
}

class ImagePreview extends StatelessWidget {
  const ImagePreview({
    required this.imageBytes,
    this.height = 230,
    this.fit = BoxFit.cover,
    super.key,
  });

  final Uint8List? imageBytes;
  final double height;
  final BoxFit fit;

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
          child: BottleMascot(
            size: 120,
            pose: PlikoPose.magnify,
            onGreen: false,
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Image.memory(
        imageBytes!,
        height: height,
        width: double.infinity,
        fit: fit,
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  const InfoCard({
    required this.title,
    required this.child,
    this.icon,
    this.borderColor = AppColors.border,
    this.iconBackground = AppColors.mint,
    this.iconColor = AppColors.leaf,
    super.key,
  });

  final String title;
  final Widget child;
  final IconData? icon;
  final Color borderColor;
  final Color iconBackground;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      borderColor: borderColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    border: Border.all(
                      color: AppColors.leaf.withAlpha(90),
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: iconColor, size: 21),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(child: SectionTitle(title)),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class DashedPreviewBorder extends StatelessWidget {
  const DashedPreviewBorder({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRRectPainter(),
      child: Padding(padding: const EdgeInsets.all(4), child: child),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.leaf
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(28)),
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

class DoodleBackground extends StatelessWidget {
  const DoodleBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _DoodleBackgroundPainter(),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _DoodleBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Organic edge blobs
    canvas
      ..drawOval(
        Rect.fromCenter(
          center: Offset(size.width * 0.94, size.height * 0.06),
          width: (size.width * 0.36).clamp(180.0, 480.0),
          height: (size.height * 0.28).clamp(160.0, 360.0),
        ),
        Paint()..color = AppColors.blob.withAlpha(160),
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(size.width * 0.14, size.height * 0.96),
          width: (size.width * 0.38).clamp(200.0, 440.0),
          height: (size.height * 0.28).clamp(160.0, 320.0),
        ),
        Paint()..color = AppColors.lime.withAlpha(65),
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(size.width * 0.72, size.height * 0.74),
          width: (size.width * 0.24).clamp(140.0, 300.0),
          height: (size.height * 0.20).clamp(120.0, 220.0),
        ),
        Paint()..color = AppColors.blob.withAlpha(110),
      );

    // Subtle dot grid (~12% leaf opacity, 22px spacing)
    final dots = Paint()..color = AppColors.leaf.withAlpha(30);
    for (var x = 10.0; x < size.width; x += 22) {
      for (var y = 10.0; y < size.height; y += 22) {
        canvas.drawCircle(Offset(x, y), 1.3, dots);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
