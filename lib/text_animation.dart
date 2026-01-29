import 'dart:math' show Random;

import 'package:flutter/material.dart';

/// A widget that displays animated text with smooth character transitions.
///
/// Similar to a [Text] widget but animates smoothly when the value changes.
/// Each character slides up or down independently when it changes.
///
/// Example usage:
/// ```dart
/// AnimatedText(
///   value: 'Hello',
///   style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
///   duration: Duration(milliseconds: 500),
/// )
/// ```
///
/// For numeric values with rolling digit animation, use [AnimatedDigits].
class AnimatedText extends StatelessWidget {
  /// The text value to display.
  final String value;

  /// The text style for the characters.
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

  /// Additional spacing between characters.
  ///
  /// Can be negative to tighten spacing. Defaults to 0.
  final double letterSpacing;

  /// Called when the animation completes.
  final VoidCallback? onAnimationComplete;

  const AnimatedText({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 500),
    this.curve = Curves.easeInOutCubic,
    this.letterSpacing = 0,
    this.onAnimationComplete,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = DefaultTextStyle.of(context)
        .style
        .merge(style)
        .merge(const TextStyle(fontFeatures: [FontFeature.tabularFigures()]));

    final characters = value.characters.toList();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: characters.asMap().entries.map((entry) {
        final isLast = entry.key == characters.length - 1;
        return _AnimatedCharacter(
          character: entry.value,
          style: effectiveStyle,
          duration: duration,
          curve: curve,
          letterSpacing: letterSpacing,
          onEnd: isLast ? onAnimationComplete : null,
        );
      }).toList(),
    );
  }
}

/// A widget that displays an animated number with smooth rolling digit transitions.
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
        if (prefix != null) Text(prefix!, style: effectiveStyle),
        if (isNegative && showNegativeSign) Text('-', style: effectiveStyle),
        ...digits.asMap().entries.map((entry) {
          final isLast = entry.key == digits.length - 1;
          return _RollingDigit(
            value: entry.value.toDouble(),
            size: prototypeDigit.size,
            color: color,
            style: effectiveStyle,
            duration: duration,
            curve: curve,
            onEnd: isLast ? onAnimationComplete : null,
          );
        }),
        if (suffix != null) Text(suffix!, style: effectiveStyle),
      ],
    );
  }
}

/// Internal widget that handles slide animation for a single character.
class _AnimatedCharacter extends StatefulWidget {
  final String character;
  final TextStyle style;
  final Duration duration;
  final Curve curve;
  final double letterSpacing;
  final VoidCallback? onEnd;

  const _AnimatedCharacter({
    required this.character,
    required this.style,
    required this.duration,
    required this.curve,
    this.letterSpacing = 0,
    this.onEnd,
  });

  @override
  State<_AnimatedCharacter> createState() => _AnimatedCharacterState();
}

class _AnimatedCharacterState extends State<_AnimatedCharacter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  String _oldCharacter = '';
  String _newCharacter = '';

  @override
  void initState() {
    super.initState();
    _oldCharacter = widget.character;
    _newCharacter = widget.character;
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: widget.curve,
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onEnd?.call();
      }
    });
  }

  @override
  void didUpdateWidget(_AnimatedCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.character != widget.character) {
      _oldCharacter = oldWidget.character;
      _newCharacter = widget.character;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Measure the actual character width
    final painter = TextPainter(
      text: TextSpan(text: _newCharacter, style: widget.style),
      textDirection: TextDirection.ltr,
    )..layout();

    final height = painter.size.height;
    final width = painter.size.width + widget.letterSpacing;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return SizedBox(
          width: width,
          height: height,
          child: ClipRect(
            child: Stack(
              children: [
                // Old character sliding out (up)
                Positioned(
                  bottom: height * _animation.value,
                  left: 0,
                  right: 0,
                  child: Text(
                    _oldCharacter,
                    textAlign: TextAlign.center,
                    style: widget.style,
                  ),
                ),
                // New character sliding in (from below)
                Positioned(
                  bottom: height * _animation.value - height,
                  left: 0,
                  right: 0,
                  child: Text(
                    _newCharacter,
                    textAlign: TextAlign.center,
                    style: widget.style,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Internal widget that handles the rolling animation for a single digit.
class _RollingDigit extends StatelessWidget {
  final double value;
  final Size size;
  final Color color;
  final TextStyle style;
  final Duration duration;
  final Curve curve;
  final VoidCallback? onEnd;

  const _RollingDigit({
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

/// Demo widget showcasing [AnimatedText] and [AnimatedDigits] widgets.
///
/// This is provided as an example and can be removed in production.
class AnimatedDigitsDemo extends StatefulWidget {
  const AnimatedDigitsDemo({super.key});

  @override
  State<AnimatedDigitsDemo> createState() => _AnimatedDigitsDemoState();
}

class _AnimatedDigitsDemoState extends State<AnimatedDigitsDemo> {
  num _currentValue = 10;
  String _currentText = 'Hello';

  final List<String> _sampleTexts = ['Hello', 'World', 'Flutter', 'Dart', 'Code'];

  void _updateValue(num amount) {
    setState(() {
      _currentValue += amount;
    });
  }

  void _cycleText() {
    setState(() {
      final currentIndex = _sampleTexts.indexOf(_currentText);
      _currentText = _sampleTexts[(currentIndex + 1) % _sampleTexts.length];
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
            // AnimatedText demo
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 10),
                ],
              ),
              child: AnimatedText(
                value: _currentText,
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
              onPressed: _cycleText,
              child: const Text('Change Text'),
            ),
            const SizedBox(height: 40),
            // AnimatedDigits demo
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
            const SizedBox(height: 24),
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
