import 'package:material_ui/material_ui.dart';

/// Single-line text that shrinks between [maxFontSize] and [minFontSize]
/// to fit its width and, if it is still too long, scrolls so that its end
/// stays visible (the last thing typed).
class FitText extends StatelessWidget {
  const FitText(
    this.text, {
    super.key,
    required this.style,
    required this.maxFontSize,
    required this.minFontSize,
  });

  final String text;
  final TextStyle style;
  final double maxFontSize;
  final double minFontSize;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(
            text: text,
            style: style.copyWith(fontSize: maxFontSize),
          ),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout();
        final ratio = constraints.maxWidth / painter.width;
        final size = ratio >= 1
            ? maxFontSize
            : (maxFontSize * ratio).clamp(minFontSize, maxFontSize);
        painter.dispose();
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true,
          child: Text(
            text,
            maxLines: 1,
            softWrap: false,
            style: style.copyWith(fontSize: size),
          ),
        );
      },
    );
  }
}
