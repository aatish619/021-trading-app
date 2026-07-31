import 'package:flutter/material.dart';

class PriceTickerText extends StatefulWidget {
  final String text;
  final bool isUp;
  final TextStyle? style;

  const PriceTickerText({
    super.key,
    required this.text,
    required this.isUp,
    this.style,
  });

  @override
  State<PriceTickerText> createState() => _PriceTickerTextState();
}

class _PriceTickerTextState extends State<PriceTickerText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _setupAnimation();
  }

  void _setupAnimation() {
    final targetColor = widget.isUp ? Colors.green : Colors.red;
    final defaultColor = Colors.transparent;

    _colorAnimation = ColorTween(
      begin: targetColor,
      end: defaultColor,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(covariant PriceTickerText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _setupAnimation();
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _colorAnimation,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color:
                _colorAnimation.value?.withValues(alpha: 0.15) ??
                Colors.transparent,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            widget.text,
            style:
                widget.style?.copyWith(
                  color: widget.isUp ? Colors.green : Colors.red,
                ) ??
                TextStyle(color: widget.isUp ? Colors.green : Colors.red),
          ),
        );
      },
    );
  }
}
