import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_page.dart';

class AnimatedSplashScreen extends StatefulWidget {
  const AnimatedSplashScreen({super.key});

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen> with SingleTickerProviderStateMixin {
  // Increased duration for a slower experience
  static const Duration _animationDuration = Duration(milliseconds: 5000); // 5 seconds for animations
  static const Duration _navigationDelay = Duration(seconds: 6); // Navigate after 6 seconds

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _lamboSlideAnimation;
  late Animation<double> _lamboScaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: _animationDuration, // Now 5 seconds
      vsync: this,
    );

    // Fade in: (0% to 10% of 5s)
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.1, curve: Curves.easeIn)),
    );

    // Subtle scale for overall content: (0% to 20% of 5s)
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.2, curve: Curves.easeOutBack)),
    );

    // Lambo sliding animation: (20% to 90% of 5s)
    _lamboSlideAnimation = Tween<Offset>(
      begin: const Offset(-1.5, 0.0),
      end: const Offset(1.5, 0.0),
    ).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.2, 0.9, curve: Curves.easeInOutSine)),
    );

    // Lambo subtle scale animation: (30% to 70% of 5s)
    _lamboScaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.1), weight: 0.5),
      TweenSequenceItem(tween: Tween<double>(begin: 1.1, end: 1.0), weight: 0.5),
    ]).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.3, 0.7, curve: Curves.easeInOut)),
    );


    _controller.forward();

    // The navigation delay is now 6 seconds
    Future.delayed(_navigationDelay, () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const HomePage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    const Color softGold = Color(0xFFE5B951); 

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF0D0D0D), const Color(0xFF1A1A1A), const Color(0xFF0D0D0D)]
                : [const Color(0xFFFDFBF7), const Color(0xFFF5F1E8), const Color(0xFFFDFBF7)],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Lambo Image Animation
                      SlideTransition(
                        position: _lamboSlideAnimation,
                        child: ScaleTransition( 
                          scale: _lamboScaleAnimation,
                          child: Image.asset(
                            'assets/images/lambo.png', // Ensure this asset is registered
                            width: MediaQuery.of(context).size.width * 0.7,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.car_rental, size: 120, color: softGold),
                          ),
                        ),
                      ),
                      const SizedBox(height: 40), 
                      Text(
                        'Car Lottery',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                          color: softGold,
                          letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Win Your Dream Car',
                        style: GoogleFonts.lato(
                          fontSize: 16,
                          fontWeight: FontWeight.w300,
                          color: isDark ? Colors.white70 : Colors.black54,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 60),
                      SizedBox(
                        width: 40,
                        height: 40,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            softGold.withOpacity(0.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}