import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'hexagon_game_area.dart';
import 'gradient_shimmer_text.dart';

class RightPanel extends StatelessWidget {
  final int level;
  const RightPanel({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Image.asset(
            'assets/bg.png',
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 40,
          child: HexagonGameArea(level: level),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18),
            decoration: BoxDecoration(
              image: const DecorationImage(
                image: AssetImage('assets/text_bg.jpg'),
                fit: BoxFit.cover,
              ),
            ),
            child: Center(
              child: GradientShimmerText(
                text: 'CRUSH THE CANDIES TO TASTE THE CODE',
                style: GoogleFonts.pacifico(
                  fontSize: 36,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      blurRadius: 24,
                      color: Colors.pinkAccent.withOpacity(0.7),
                      offset: Offset(0, 0),
                    ),
                    Shadow(
                      blurRadius: 48,
                      color: Colors.blueAccent.withOpacity(0.5),
                      offset: Offset(0, 0),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
