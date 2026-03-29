// Import Flutter Material Design package
import 'package:flutter/material.dart';

// Import dart:math for random number generation
import 'dart:math';

// Main function - App yahan se start hoti hai
void main() {
  runApp(const DiceApp()); // Root widget run hota hai
}

/// Root Widget (Stateless because yahan koi changing data nahi)
class DiceApp extends StatelessWidget {
  const DiceApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Debug banner remove karta hai
      title: 'Premium Dice App', // App ka title
      theme: ThemeData(
        fontFamily: 'Poppins', // Font family
        useMaterial3: true,
      ),
      home: const DiceHomePage(), // Home screen set kar di
    );
  }
}

/// Stateful Widget because dice number change hota rehta hai
class DiceHomePage extends StatefulWidget {
  const DiceHomePage({Key? key}) : super(key: key);

  @override
  State<DiceHomePage> createState() => _DiceHomePageState();
}

/// State class jahan actual logic likha jata hai
class _DiceHomePageState extends State<DiceHomePage>
    with TickerProviderStateMixin {
  // Variable jo current dice number store karega
  int diceNumber = 1;
  bool isRolling = false;

  // Animation controller
  late AnimationController _rotationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    // Animation setup
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _rotationAnimation = Tween<double>(begin: 0, end: 2 * pi).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  /// Dice number ke according color return karta hai
  Color _getColorForDice(int number) {
    const Map<int, Color> diceColors = {
      1: Color(0xFFFF6B6B), // Red
      2: Color(0xFF4ECDC4), // Teal
      3: Color(0xFFFFE66D), // Yellow
      4: Color(0xFF95E1D3), // Mint
      5: Color(0xFFC7CEEA), // Purple
      6: Color(0xFFFF8C94), // Coral
    };
    return diceColors[number] ?? Color(0xFF6C63FF);
  }

  /// Dice color se gradient background banata hai
  List<Color> _getGradientColors(int number) {
    final baseColor = _getColorForDice(number);
    return [baseColor, baseColor.withOpacity(0.7)];
  }

  /// Function jo dice roll karega
  void rollDice() {
    if (isRolling) return;

    // Generate new number immediately so background and number update at once
    final newNumber = Random().nextInt(6) + 1;
    setState(() {
      diceNumber = newNumber;
      isRolling = true;
    });

    // Start rotation animation (shows new image while rotating)
    _rotationController.forward(from: 0.0).then((_) {
      setState(() {
        isRolling = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Gradient background
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _getGradientColors(diceNumber),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Premium App Bar
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 30),
                child: Column(
                  children: [
                    const Text(
                      '🎲 Premium Dice',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap or Press Roll Button',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              // Main Content
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Dice Display with Rotation Animation
                      GestureDetector(
                        onTap: rollDice,
                        child: AnimatedBuilder(
                          animation: _rotationAnimation,
                          builder: (context, child) {
                            return Transform.rotate(
                              angle: _rotationAnimation.value,
                              child: Container(
                                width: 220,
                                height: 220,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(40),
                                  boxShadow: [
                                    BoxShadow(
                                      color: _getColorForDice(
                                        diceNumber,
                                      ).withOpacity(0.4),
                                      blurRadius: 30,
                                      offset: const Offset(0, 15),
                                      spreadRadius: 5,
                                    ),
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 20,
                                      offset: const Offset(0, 10),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(40),
                                  child: Image.asset(
                                    'assets/images/$diceNumber.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Premium Roll Button
                      Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: isRolling ? null : rollDice,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            disabledBackgroundColor: Colors.white.withOpacity(
                              0.6,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 50,
                              vertical: 18,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            isRolling ? '🔄 Rolling...' : '🎲 Roll Dice',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: _getColorForDice(diceNumber),
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Footer
              Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: Text(
                  'Swipe or Tap for Next Roll',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.6),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
