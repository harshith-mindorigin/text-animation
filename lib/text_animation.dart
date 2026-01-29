import 'dart:math' show Random;

import 'package:flutter/material.dart';

/// A widget that displays an animated number with smooth digit transitions.
///
/// Similar to a [Text] widget but animates smoothly when the value changes.
/// Each digit rolls up or down independently to reach the new value.
///
/// Example usage:
/// ```dart
/// AnimatedDigits(
///   value: 1234,
///   style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
///   duration: Duration(milliseconds: 500),
/// )
/// ```
class AnimatedDigits extends StatelessWidget {
  /// The numeric value to display.
  final num value;

  /// The text style for the digits.
  ///
  /// If null, uses [DefaultTextStyle] from context.
  final TextStyle? style;

  /// Duration of the animation when value changes.
  ///
  /// Defaults to 500 milliseconds.
  final Duration duration;

  /// The animation curve.
  ///
  /// Defaults to [Curves.easeInOutCubic].
  final Curve curve;

  /// Text to display before the number (e.g., "$" for currency).
  final String? prefix;

  /// Text to display after the number (e.g., "%" for percentage).
  final String? suffix;

  /// Whether to show the negative sign for negative numbers.
  ///
  /// Defaults to true.
  final bool showNegativeSign;

  /// Minimum number of digits to display (pads with leading zeros).
  ///
  /// For example, if [minDigits] is 3 and [value] is 5, displays "005".
  final int? minDigits;

  /// Called when the animation completes.
  final VoidCallback? onAnimationComplete;

  const AnimatedDigits({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 500),
    this.curve = Curves.easeInOutCubic,
    this.prefix,
    this.suffix,
    this.showNegativeSign = true,
    this.minDigits,
    this.onAnimationComplete,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = DefaultTextStyle.of(context)
        .style
        .merge(style)
        .merge(const TextStyle(fontFeatures: [FontFeature.tabularFigures()]));

    final prototypeDigit = TextPainter(
      text: TextSpan(text: '0', style: effectiveStyle),
      textDirection: TextDirection.ltr,
    )..layout();

    final Color color = effectiveStyle.color ?? Colors.black;
    final bool isNegative = value < 0;

    List<int> digits = [];
    int v = value.abs().toInt();
    if (v == 0) {
      digits = [0];
    } else {
      while (v > 0) {
        digits.add(v);
        v = v ~/ 10;
      }
      digits = digits.reversed.toList();
    }

    // Apply minimum digits padding
    if (minDigits != null && digits.length < minDigits!) {
      final padding = List.filled(minDigits! - digits.length, 0);
      digits = [...padding, ...digits];
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (prefix != null)
          Text(prefix!, style: effectiveStyle),
        if (isNegative && showNegativeSign)
          Text('-', style: effectiveStyle),
        ...digits.asMap().entries.map((entry) {
          final isLast = entry.key == digits.length - 1;
          return _SingleDigitFlip(
            value: entry.value.toDouble(),
            size: prototypeDigit.size,
            color: color,
            style: effectiveStyle,
            duration: duration,
            curve: curve,
            onEnd: isLast ? onAnimationComplete : null,
          );
        }),
        if (suffix != null)
          Text(suffix!, style: effectiveStyle),
      ],
    );
  }
}

/// Internal widget that handles the flip animation for a single digit.
class _SingleDigitFlip extends StatelessWidget {
  final double value;
  final Size size;
  final Color color;
  final TextStyle style;
  final Duration duration;
  final Curve curve;
  final VoidCallback? onEnd;

  const _SingleDigitFlip({
    required this.value,
    required this.size,
    required this.color,
    required this.style,
    required this.duration,
    required this.curve,
    this.onEnd,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: duration,
      curve: curve,
      onEnd: onEnd,
      builder: (context, double val, child) {
        final whole = val ~/ 1;
        final decimal = val - whole;
        final h = size.height;

        return SizedBox(
          width: size.width,
          height: h,
          child: ClipRect(
            child: Stack(
              children: [
                _buildDigit(whole % 10, h * decimal),
                _buildDigit((whole + 1) % 10, h * decimal - h),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDigit(int digit, double offset) {
    return Positioned(
      bottom: offset,
      left: 0,
      right: 0,
      child: Text(
        '$digit',
        textAlign: TextAlign.center,
        style: style,
      ),
    );
  }
}

// ============================================================================
// Example / Demo Widget
// ============================================================================

/// Demo widget showcasing the [AnimatedDigits] widget.
///
/// This is provided as an example and can be removed in production.
class AnimatedDigitsDemo extends StatefulWidget {
  const AnimatedDigitsDemo({super.key});

  @override
  State<AnimatedDigitsDemo> createState() => _AnimatedDigitsDemoState();
}

class _AnimatedDigitsDemoState extends State<AnimatedDigitsDemo> {
  num _currentValue = 10;

  void _updateValue(num amount) {
    setState(() {
      _currentValue += amount;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 10),
                ],
              ),
              child: AnimatedDigits(
                value: _currentValue,
                style: const TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 60),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                _buildButton('+1', () => _updateValue(1), Colors.green),
                _buildButton('+10', () => _updateValue(10), Colors.blue),
                _buildButton('+100', () => _updateValue(100), Colors.indigo),
                _buildButton(
                  '+Rand',
                  () => _updateValue(Random().nextInt(9000) + 1000),
                  Colors.deepPurple,
                ),
              ],
            ),
            TextButton(
              onPressed: () => setState(() => _currentValue = 10),
              child: const Text(
                'Reset to 10',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(String label, VoidCallback onPress, Color color) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onPress,
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}
