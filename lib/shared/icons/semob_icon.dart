import 'package:flutter/material.dart';

part 'semob_icon_data.dart';

/// Original SEMOB domain drawings; generic controls retain Material icons.
/// Inherits size, color, disabled opacity and optional scaling from IconTheme.
class SemobIcon extends StatelessWidget {
  const SemobIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  static final _mapping = <IconData, String>{
    Icons.space_dashboard_outlined: 'overview',
    Icons.dashboard_outlined: 'overview',
    Icons.grid_view_rounded: 'overview',
    Icons.monitor_heart_outlined: 'service-performance',
    Icons.speed_outlined: 'service-performance',
    Icons.speed_rounded: 'service-performance',
    Icons.alt_route: 'journey',
    Icons.route_outlined: 'journey',
    Icons.route: 'journey',
    Icons.signpost_outlined: 'line-network',
    Icons.directions_bus_outlined: 'fleet',
    Icons.directions_bus: 'fleet',
    Icons.groups_outlined: 'passengers',
    Icons.groups_2_outlined: 'passengers',
    Icons.account_balance_wallet_outlined: 'finance',
    Icons.account_balance_wallet: 'finance',
    Icons.auto_awesome_outlined: 'assistant',
    Icons.auto_awesome: 'assistant',
    Icons.warning_amber_rounded: 'anomalies',
    Icons.lightbulb_outline: 'insights',
    Icons.description_outlined: 'reports',
    Icons.layers_outlined: 'reports',
    Icons.mark_email_unread_outlined: 'access-requests',
  };

  static String? glyphName(IconData icon) => _mapping[icon];

  @override
  Widget build(BuildContext context) {
    final glyph = _mapping[icon];
    if (glyph == null) {
      return Icon(icon, size: size, color: color, semanticLabel: semanticLabel);
    }
    final theme = IconTheme.of(context);
    final baseSize = size ?? theme.size ?? 24;
    final scaledSize = theme.applyTextScaling == true
        ? MediaQuery.textScalerOf(context).scale(baseSize)
        : baseSize;
    final baseColor =
        color ?? theme.color ?? Theme.of(context).colorScheme.onSurface;
    final ink = baseColor.withValues(alpha: baseColor.a * (theme.opacity ?? 1));
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: scaledSize,
        child: CustomPaint(
          painter: _SemobIconPainter(
            glyph,
            ink,
            mirror:
                icon.matchTextDirection &&
                Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );
  }
}

class _SemobLayer {
  const _SemobLayer(this.path, {required this.filled, required this.secondary});
  final Path path;
  final bool filled, secondary;
}

class _SemobIconPainter extends CustomPainter {
  const _SemobIconPainter(this.glyph, this.color, {required this.mirror});
  final String glyph;
  final Color color;
  final bool mirror;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    if (mirror) {
      canvas.translate(24, 0);
      canvas.scale(-1, 1);
    }
    final paint = Paint()
      ..strokeWidth = _semobStrokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    for (final layer in _semobDrawings[glyph]!) {
      paint
        ..style = layer.filled ? PaintingStyle.fill : PaintingStyle.stroke
        ..color = layer.secondary
            ? color.withValues(alpha: color.a * _semobWashOpacity)
            : color;
      canvas.drawPath(layer.path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SemobIconPainter oldDelegate) =>
      glyph != oldDelegate.glyph ||
      color != oldDelegate.color ||
      mirror != oldDelegate.mirror;
}
