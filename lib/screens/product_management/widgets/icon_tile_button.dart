import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Rounded square button that shows only an icon.
class IconTileButton extends StatelessWidget {
  const IconTileButton({
    super.key,
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.size,
    required this.radius,
    this.iconOffset = Offset.zero,
    this.onPressed,
  });

  final String tooltip;
  final String icon;
  final Color color;
  final Size size;
  final double radius;

  /// Moves the icon off-centre, for artwork that is not centred in its file.
  final Offset iconOffset;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        child: SizedBox.fromSize(
          size: size,
          child: Material(
            color: color,
            borderRadius: BorderRadius.circular(radius),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Center(
                child: Transform.translate(
                  offset: iconOffset,
                  child: SvgPicture.asset(icon),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
