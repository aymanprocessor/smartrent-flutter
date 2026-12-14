import 'package:flutter/material.dart';

/// Shows [child] on one line. If it is wider than the space available it
/// scrolls slowly to the end, pauses, jumps back and repeats; otherwise it
/// stays still. Works in LTR and RTL (scrolls toward the reading end).
class MarqueeText extends StatefulWidget {
  const MarqueeText({
    super.key,
    required this.child,
    this.pixelsPerSecond = 30,
    this.pause = const Duration(milliseconds: 1500),
  });

  /// A single-line widget (e.g. a Text with softWrap: false).
  final Widget child;
  final double pixelsPerSecond;
  final Duration pause;

  @override
  State<MarqueeText> createState() => _MarqueeTextState();
}

class _MarqueeTextState extends State<MarqueeText> {
  final _scroll = ScrollController();
  bool _running = false;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loop());
  }

  @override
  void didUpdateWidget(covariant MarqueeText oldWidget) {
    super.didUpdateWidget(oldWidget);
    // New text → restart from the beginning.
    if (_scroll.hasClients) _scroll.jumpTo(0);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loop());
  }

  Future<void> _loop() async {
    if (_running) return;
    _running = true;
    while (!_disposed && mounted && _scroll.hasClients) {
      final max = _scroll.position.maxScrollExtent;
      if (max <= 0) break; // fits → nothing to animate
      await Future.delayed(widget.pause);
      if (_disposed || !_scroll.hasClients) break;
      final ms = (max / widget.pixelsPerSecond * 1000).round();
      await _scroll.animateTo(
        max,
        duration: Duration(milliseconds: ms),
        curve: Curves.linear,
      );
      await Future.delayed(widget.pause);
      if (_disposed || !_scroll.hasClients) break;
      _scroll.jumpTo(0);
    }
    _running = false;
  }

  @override
  void dispose() {
    _disposed = true;
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: widget.child,
    );
  }
}
