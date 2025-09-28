import 'package:flutter/material.dart';

class ElevatedButtonCustom extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;

  const ElevatedButtonCustom({
    required this.text,
    required this.onPressed,
    super.key,
  });

  @override
  State<ElevatedButtonCustom> createState() => _ElevatedButtonCustomState();
}

class _ElevatedButtonCustomState extends State<ElevatedButtonCustom> {
  bool _isHovered = false; // Track hover state

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true), // Cursor enters
      onExit: (_) => setState(() => _isHovered = false), // Cursor exits
      child: SizedBox(
        width: 225,
        height: 50,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300), // Animation duration
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _isHovered
                  ? [
                      const Color.fromARGB(
                          168, 0, 0, 0), // Default gradient color
                      const Color.fromARGB(124, 0, 0, 0),
                    ]
                  : [
                      Colors.black,
                      Colors.black87,
                    ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _isHovered
                  ? Colors.grey
                  : Colors.black, // Border color change
              width: 3,
            ),
          ),
          child: ElevatedButton(
            onPressed: widget.onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  Colors.transparent, // Transparent to show gradient
              foregroundColor: Colors.white, // White text
              shadowColor: Colors.transparent, // Remove default shadow
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            child: Center(
              child: Text(
                widget.text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
