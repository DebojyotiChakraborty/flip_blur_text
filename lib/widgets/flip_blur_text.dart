import 'dart:ui';
import 'package:flutter/material.dart';

/// Controller for [FlipBlurText] widget.
///
/// Use [play] to trigger the animation and [reset] to reset it.
class FlipBlurTextController extends ChangeNotifier {
  AnimationController? _animationController;

  /// Attaches the internal animation controller.
  void _attach(AnimationController controller) {
    _animationController = controller;
  }

  /// Plays the flip-blur animation from the beginning.
  void play() {
    _animationController?.forward(from: 0.0);
  }

  /// Resets the animation to initial state.
  void reset() {
    _animationController?.reset();
  }

  /// Whether the animation is currently running.
  bool get isAnimating => _animationController?.isAnimating ?? false;
}

/// A text widget that animates with per-word and per-letter blur, fade, and
/// vertical motion effects.
///
/// The animation is controlled via a [FlipBlurTextController].
///
/// Example:
/// ```dart
/// FlipBlurText(
///   text: "Flip-blur text animation",
///   controller: flipController,
/// )
/// ```
class FlipBlurText extends StatefulWidget {
  const FlipBlurText({
    super.key,
    required this.text,
    required this.controller,
    this.textStyle,
    this.textAlign = TextAlign.center,
    this.startDelay = Duration.zero,
  });

  /// The text to animate.
  final String text;

  /// Controller to trigger the animation.
  final FlipBlurTextController controller;

  /// Text style for the animated text.
  final TextStyle? textStyle;

  /// Text alignment.
  final TextAlign textAlign;

  /// Delay before the animation starts.
  final Duration startDelay;

  @override
  State<FlipBlurText> createState() => _FlipBlurTextState();
}

class _FlipBlurTextState extends State<FlipBlurText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<String> _words;
  late List<double> _wordStartTimes; // Cumulative start times for each word

  // Animation timing constants (in seconds)
  static const double _wordGap = 0.15; // Gap between words
  static const double _letterDelay =
      0.05; // Delay between letters within a word
  static const double _letterDuration =
      0.2; // Duration of each letter animation

  @override
  void initState() {
    super.initState();
    _words = widget.text.split(' ');
    _wordStartTimes = _calculateWordStartTimes();

    // Calculate total animation duration based on text
    final totalDuration = _calculateTotalDuration();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (totalDuration * 1000).round()),
    );

    widget.controller._attach(_controller);
  }

  /// Calculate cumulative start times for each word to prevent overlap.
  List<double> _calculateWordStartTimes() {
    final startDelaySeconds = widget.startDelay.inMilliseconds / 1000.0;
    List<double> startTimes = [];
    double cumulativeTime = startDelaySeconds;

    for (int i = 0; i < _words.length; i++) {
      startTimes.add(cumulativeTime);
      // Next word starts after this word's letter stagger completes
      // Word stagger span = (wordLength - 1) * letterDelay
      // Add a gap for the word transition
      final wordLetterSpan = (_words[i].length - 1) * _letterDelay;
      cumulativeTime += wordLetterSpan + _wordGap;
    }

    return startTimes;
  }

  double _calculateTotalDuration() {
    final startDelaySeconds = widget.startDelay.inMilliseconds / 1000.0;

    // Last word's last letter end time
    if (_words.isEmpty) return startDelaySeconds + 1.0;

    final lastWordIndex = _words.length - 1;
    final lastWord = _words[lastWordIndex];
    final lastWordStart = _wordStartTimes[lastWordIndex];
    final lastLetterStart =
        lastWordStart + (lastWord.length - 1) * _letterDelay;
    final lastLetterEnd = lastLetterStart + _letterDuration;

    // Ensure we cover the container spring duration (approx 1.0s after start)
    final containerEndTime = startDelaySeconds + 1.0;
    return (lastLetterEnd > containerEndTime
            ? lastLetterEnd
            : containerEndTime) +
        0.1;
  }

  @override
  void didUpdateWidget(FlipBlurText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      widget.controller._attach(_controller);
    }
    if (oldWidget.text != widget.text) {
      _words = widget.text.split(' ');
      _wordStartTimes = _calculateWordStartTimes();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalDuration = _calculateTotalDuration();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Container Animation Calculation
        final startDelaySeconds = widget.startDelay.inMilliseconds / 1000.0;
        final containerStart = (startDelaySeconds / totalDuration).clamp(
          0.0,
          1.0,
        );
        // Approximate spring duration ~ 1.0s
        final containerEnd = ((startDelaySeconds + 1.0) / totalDuration).clamp(
          0.0,
          1.0,
        );

        final containerCurve = CurvedAnimation(
          parent: _controller,
          curve: Interval(
            containerStart,
            containerEnd,
            curve: Curves.easeOutCubic, // Approximating spring(100, 10)
          ),
        );

        final containerOpacity = containerCurve.value;
        final containerOffset = 10.0 * (1.0 - containerCurve.value);

        return Transform.translate(
          offset: Offset(0, containerOffset),
          child: Opacity(
            opacity: containerOpacity,
            child: Wrap(
              alignment: widget.textAlign == TextAlign.center
                  ? WrapAlignment.center
                  : widget.textAlign == TextAlign.right
                  ? WrapAlignment.end
                  : WrapAlignment.start,
              children: [
                for (
                  int wordIndex = 0;
                  wordIndex < _words.length;
                  wordIndex++
                ) ...[
                  _buildWord(_words[wordIndex], wordIndex, totalDuration),
                  // Add space between words (except after last word)
                  if (wordIndex < _words.length - 1)
                    Text(
                      ' ',
                      style:
                          widget.textStyle ??
                          Theme.of(context).textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWord(String word, int wordIndex, double totalDuration) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int letterIndex = 0; letterIndex < word.length; letterIndex++)
          _buildLetter(
            word[letterIndex],
            wordIndex,
            letterIndex,
            totalDuration,
          ),
      ],
    );
  }

  Widget _buildLetter(
    String letter,
    int wordIndex,
    int letterIndex,
    double totalDuration,
  ) {
    // Calculate timing for this letter using cumulative word start times
    final wordStartTime = _wordStartTimes[wordIndex];
    final startTime = wordStartTime + (letterIndex * _letterDelay);
    final endTime = startTime + _letterDuration;

    // Normalize to 0-1 range for Interval
    final normalizedStart = (startTime / totalDuration).clamp(0.0, 1.0);
    final normalizedEnd = (endTime / totalDuration).clamp(0.0, 1.0);

    // Create curved animation for this letter
    final Animation<double> letterAnimation = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        normalizedStart,
        normalizedEnd,
        curve: Curves.easeOutCubic,
      ),
    );

    // Calculate animation values
    final progress = letterAnimation.value;
    final opacity = progress;
    final translateY = 10.0 * (1.0 - progress);
    final blurAmount = 8.0 * (1.0 - progress);

    final textStyle =
        widget.textStyle ??
        Theme.of(
          context,
        ).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold);

    return Transform.translate(
      offset: Offset(0, translateY),
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(
            sigmaX: blurAmount,
            sigmaY: blurAmount,
            tileMode: TileMode.decal,
          ),
          child: Text(letter, style: textStyle),
        ),
      ),
    );
  }
}
