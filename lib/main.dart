import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'widgets/flip_blur_text.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flip Blur Text Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const FlipBlurTextDemoPage(),
    );
  }
}

class FlipBlurTextDemoPage extends StatefulWidget {
  const FlipBlurTextDemoPage({super.key});

  @override
  State<FlipBlurTextDemoPage> createState() => _FlipBlurTextDemoPageState();
}

class _FlipBlurTextDemoPageState extends State<FlipBlurTextDemoPage> {
  final FlipBlurTextController _headlineController = FlipBlurTextController();
  final FlipBlurTextController _subtextController = FlipBlurTextController();

  // Calculate headline animation duration for subtext delay
  // Headline: "Flip-blur text animation" has 4 words
  // Duration = (3 * 0.3) + (max letters per word) * 0.05 + 0.2 + buffer
  // Approx 1.5 seconds for headline
  static const Duration _headlineDuration = Duration(milliseconds: 1500);

  void _playAnimations() {
    // Reset and play headline
    _headlineController.play();
    // Play subtext after headline finishes
    _subtextController.play();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            children: [
              const Spacer(),
              // Headline with FlipBlurText
              FlipBlurText(
                text: "Flip-blur text animation",
                controller: _headlineController,
                textStyle: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w900, // Inter Black
                  color: Colors.black,
                  height: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              // Animated subtext with delay
              FlipBlurText(
                text:
                    "This text animation is awesome! It was built by Debojyoti with Flutter",
                controller: _subtextController,
                startDelay: _headlineDuration,
                textStyle: GoogleFonts.inter(
                  fontSize: 18, // Increased size
                  fontWeight: FontWeight.w600, // SemiBold
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              // Center image
              Image.asset(
                'assets/images/code_icon.png',
                height: 300, // Increased size
                fit: BoxFit.contain,
              ),
              const Spacer(),
              // Play animation button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _playAnimations,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CD964),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Play animation',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
