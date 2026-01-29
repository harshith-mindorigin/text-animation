import 'dart:math' show Random;

import 'package:flutter/material.dart';

class TextAnimation extends StatefulWidget {
  const TextAnimation({super.key});

  @override
  State<TextAnimation> createState() => _TextAnimationState();
}

class _TextAnimationState extends State<TextAnimation> {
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
              child: DigitStepper(
                value: _currentValue,
                textStyle: const TextStyle(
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
                _buildButton("+1", () => _updateValue(1), Colors.green),
                _buildButton("+10", () => _updateValue(10), Colors.blue),
                _buildButton("+100", () => _updateValue(100), Colors.indigo),
                _buildButton(
                  "+Rand",
                  () => _updateValue(Random().nextInt(9000) + 1000),
                  Colors.deepPurple,
                ),
              ],
            ),
            TextButton(
              onPressed: () => setState(() => _currentValue = 10),
              child: const Text(
                "Reset to 10",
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

class DigitStepper extends StatelessWidget {
  final num value;
  final TextStyle? textStyle;

  const DigitStepper({super.key, required this.value, this.textStyle});

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style
        .merge(textStyle)
        .merge(const TextStyle(fontFeatures: [FontFeature.tabularFigures()]));

    final prototypeDigit = TextPainter(
      text: TextSpan(text: '0', style: style),
      textDirection: TextDirection.ltr,
    )..layout();

    final Color color = style.color ?? Colors.black;

    List<int> digits = [];
    int v = value.abs().toInt();
    if (v == 0) digits = [0];
    while (v > 0) {
      digits.add(v);
      v = v ~/ 10;
    }
    digits = digits.reversed.toList();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: digits.asMap().entries.map((entry) {
        return SingleDigitFlip(
          value: entry.value.toDouble(),
          size: prototypeDigit.size,
          color: color,
          style: style,
        );
      }).toList(),
    );
  }
}

class SingleDigitFlip extends StatelessWidget {
  final double value;
  final Size size;
  final Color color;
  final TextStyle style;

  const SingleDigitFlip({
    super.key,
    required this.value,
    required this.size,
    required this.color,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween(end: value),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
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

  Widget _buildDigit(num digit, double offset) {
    return Positioned(
      bottom: offset,
      left: 0,
      right: 0,
      child: Text("$digit", textAlign: TextAlign.center, style: style),
    );
  }
}
