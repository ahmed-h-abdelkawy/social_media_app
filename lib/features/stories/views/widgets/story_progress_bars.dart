import 'package:flutter/material.dart';

class StoryProgressBars extends StatelessWidget {
  final int count;
  final int currentIndex;
  final Animation<double> progress;

  const StoryProgressBars({
    super.key,
    required this.count,
    required this.currentIndex,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: i == currentIndex
                  ? AnimatedBuilder(
                      animation: progress,
                      builder: (_, _) => _Segment(value: progress.value),
                    )
                  : _Segment(value: i < currentIndex ? 1 : 0),
            ),
          ),
      ],
    );
  }
}

class _Segment extends StatelessWidget {
  final double value;

  const _Segment({required this.value});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        height: 3,
        child: ColoredBox(
          color: Colors.white30,
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: value.clamp(0.0, 1.0),
            child: const ColoredBox(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
