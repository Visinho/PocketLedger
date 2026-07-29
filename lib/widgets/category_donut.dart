import 'dart:math' as math;
import 'package:flutter/material.dart';

class CategoryDonut extends StatelessWidget {
  const CategoryDonut({super.key, required this.values, required this.centerLabel});
  final Map<String, double> values;
  final String centerLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      height: 180,
      child: CustomPaint(
        painter: _DonutPainter(values: values, colors: Theme.of(context).colorScheme),
        child: Center(child: Padding(
          padding: const EdgeInsets.all(42),
          child: Text(centerLabel, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
        )),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.values, required this.colors});
  final Map<String, double> values;
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final double total = values.values.fold(0, (sum, value) => sum + value);
    final Paint background = Paint()..color = colors.surfaceContainerHighest..style = PaintingStyle.stroke..strokeWidth = 22;
    canvas.drawArc(rect.deflate(18), 0, math.pi * 2, false, background);
    if (total <= 0) return;
    final List<Color> palette = <Color>[colors.primary, colors.tertiary, const Color(0xFFE35D6A), const Color(0xFF139A74), const Color(0xFFF0A43C), colors.secondary];
    double start = -math.pi / 2;
    int index = 0;
    for (final double value in values.values) {
      final double sweep = value / total * math.pi * 2;
      final Paint paint = Paint()..color = palette[index % palette.length]..style = PaintingStyle.stroke..strokeWidth = 22..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect.deflate(18), start, sweep, false, paint);
      start += sweep;
      index++;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => oldDelegate.values != values || oldDelegate.colors != colors;
}
