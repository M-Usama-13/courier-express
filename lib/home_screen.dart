import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fast_express/gradient_button.dart';
import 'package:fast_express/place_order.dart';
import 'package:fast_express/orders_list.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> imageList = [
    'assets/images/1.jpg',
    'assets/images/2.jpg',
    'assets/images/3.jpg',
  ];

  final List<String> textList = [
    "Fast & Secure Shipping",
    "Delivering with Care",
    "Your Trust, Our Priority",
  ];

  int currentImageIndex = 0;

  @override
  void initState() {
    super.initState();
    Timer.periodic(const Duration(seconds: 5), (timer) {
      setState(() {
        currentImageIndex = (currentImageIndex + 1) % imageList.length;
      });
    });
  }

  Widget getImageTransition(
      Widget child, Animation<double> animation, int index) {
    switch (index % 4) {
      case 0:
        return FadeTransition(opacity: animation, child: child);
      case 1:
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .animate(animation),
          child: child,
        );
      case 2:
        return ScaleTransition(scale: animation, child: child);
      case 3:
        return RotationTransition(turns: animation, child: child);
      default:
        return FadeTransition(opacity: animation, child: child);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Card(
          color: Colors.transparent,
          elevation: 10,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/background.jpg'),
                fit: BoxFit.cover,
              ),
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Left Image and Title Section
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        width: 80,
                        height: 80,
                      ),
                      const SizedBox(width: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "HICS Courier & Cargo",
                            style: TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            "Your Reliable Shipping Partner, Delivering With Speed And Care.",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Paragraph above buttons

                  // Main Content Section
                  Row(
                    children: [
                      // Buttons Section (Left Side)
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.4,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Text(
                              "HICS",
                              style: TextStyle(
                                fontSize: 70,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                              textAlign: TextAlign.center,
                            )
                                .animate()
                                .fade(duration: 3000.ms)
                                .slideY(begin: 1, end: 0),
                            const SizedBox(height: 20),
                            Text(
                              "Your Reliable Shipping Partner",
                              style: TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey,
                              ),
                              textAlign: TextAlign.center,
                            )
                                .animate()
                                .fade(duration: 2000.ms)
                                .slideY(begin: 1, end: 0),
                            const SizedBox(height: 20),
                            Text(
                              "Experience seamless shipping with HICS Courier & Cargo. Our commitment to reliability, speed, and security ensures that your packages arrive safely and on time, every time.",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                              textAlign: TextAlign.center,
                            )
                                .animate()
                                .fade(duration: 2000.ms)
                                .slideY(begin: 0, end: 0),
                            const SizedBox(height: 50),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButtonCustom(
                                  text: "Orders List",
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const SearchOrdersScreen(),
                                      ),
                                    );
                                  },
                                )
                                    .animate()
                                    .slideX(begin: -1, end: 0, duration: 800.ms)
                                    .fade()
                                    .scale(duration: 500.ms),
                                const SizedBox(
                                    width: 20), // Space between buttons
                                ElevatedButtonCustom(
                                  text: "Place Order",
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const OrdersAdjustment(),
                                      ),
                                    );
                                  },
                                )
                                    .animate()
                                    .slideX(begin: -1, end: 0, duration: 800.ms)
                                    .fade()
                                    .scale(duration: 500.ms),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Image Card (Right Side) with Overlay Text
                      Expanded(
                        child: Card(
                          color: Colors.grey,
                          elevation: 8,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(seconds: 1),
                                  transitionBuilder: (Widget child,
                                      Animation<double> animation) {
                                    return getImageTransition(
                                        child, animation, currentImageIndex);
                                  },
                                  child: Container(
                                    key: ValueKey<int>(currentImageIndex),
                                    height: 550,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(15),
                                      border: Border.all(
                                          color: Colors.white, width: 5),
                                      image: DecorationImage(
                                        image: AssetImage(
                                            imageList[currentImageIndex]),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 20,
                                  left: 20,
                                  right: 20,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8, horizontal: 12),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      textList[currentImageIndex],
                                      key: ValueKey<int>(currentImageIndex),
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        )
            .animate()
            .fade(duration: 1000.ms) // Fades in smoothly
            .scaleXY(begin: 0.5, end: 1, duration: 1000.ms),
      ),
    );
  }
}
