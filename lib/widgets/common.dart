import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Big green rounded button (Figma: "Log in", "Scan QR code", ...).
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double? width;
  final double height;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.width,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: SnColors.green,
          foregroundColor: SnColors.charcoal,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(height / 2),
          ),
        ),
        child: Text(label, style: snText(16, weight: FontWeight.w700)),
      ),
    );
  }
}

/// Outlined version used for "Keep current product".
class OutlineButtonSn extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const OutlineButtonSn({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: SnColors.green, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        ),
        child: Text(label, style: snText(16, weight: FontWeight.w700)),
      ),
    );
  }
}

/// White card with a thin sage border, used all over the app.
class SoftCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final double radius;

  const SoftCard({
    super.key,
    required this.child,
    this.color = SnColors.white,
    this.borderColor = SnColors.greenLight,
    this.padding = const EdgeInsets.all(20),
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
      ),
      child: child,
    );
  }
}

/// Soft background circles used on Splash and Auth.
class BgCircle extends StatelessWidget {
  final double size;
  final Color color;

  const BgCircle({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

/// Placeholder logo. Replace with Image.asset('assets/logo.png') once the
/// team exports the logo from Figma.
class LogoTile extends StatelessWidget {
  final double size;

  const LogoTile({super.key, this.size = 88});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: SnColors.white,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: SnColors.greenLight),
      ),
      child: Icon(
        Icons.shopping_basket_outlined,
        size: size * 0.55,
        color: SnColors.charcoal,
      ),
    );
  }
}
