import 'package:flutter/material.dart';
import '../config/app_config.dart';

class BrandLogo extends StatelessWidget {
  final double size;
  final bool showGlow;

  const BrandLogo({
    super.key,
    this.size = 72,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: const Color(0xFFF4C44E).withValues(alpha: 0.35),
                  blurRadius: size * 0.25,
                  spreadRadius: 2,
                ),
              ]
            : null,
        border: Border.all(
          color: const Color(0xFFE5B23E),
          width: size > 48 ? 2.0 : 1.2,
        ),
      ),
      child: ClipOval(
        child: Image.asset(
          AppConfig.logoAssetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: const Color(0xFF0F172A),
            child: Icon(
              Icons.auto_awesome,
              color: const Color(0xFFF4C44E),
              size: size * 0.55,
            ),
          ),
        ),
      ),
    );
  }
}
