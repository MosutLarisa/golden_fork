import 'package:flutter/material.dart';

class GoldenForkLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const GoldenForkLogo({
    super.key,
    this.size =
        150.0, // Logo mult mai mare din start (crescut de la 120 la 150)
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Container-ul principal - Efect premium de buton strălucitor
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [
                Color(0xFFFFE000), // Auriu deschis
                Color(0xFFFF9D00), // Portocaliu vibrant
                Color(0xFFE65100), // Roșiatic la bază
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.4),
              width: size * 0.025,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
              BoxShadow(
                color: const Color(0xFFFF9D00).withOpacity(0.5),
                blurRadius: size * 0.25,
                spreadRadius: size * 0.03,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.restaurant,
              size: size * 0.55,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),

        // Textul aplicației - Simplu, curat, fără bulină și discret
        if (showText) ...[
          SizedBox(height: size * 0.12), // Distanță armonioasă
          Text(
            "Golden Fork",
            style: TextStyle(
              fontSize:
                  size *
                  0.20, // Font mai mic proporțional, ca logo-ul să iasă în evidență
              fontWeight: FontWeight.w900,
              color: const Color(0xFF2D3436),
              letterSpacing: -0.5,
            ),
          ),
        ],
      ],
    );
  }
}
